-- F-2.16: "Insert fage" is now called "Duplicate and ripple" (options bar): it copies the fage
--   you're on and pushes later fages along to make room for the copy. The camera alone adds a fage where there is already a gap (the +).
-- F-2.16: switching Hold (bar or Fimeline) explains the number and -n / +n first ("Show this each
--   time"; Settings > HELP). "Move On After Capture" is now "Jump After Capture" (Fimeline: JUMP).
-- F-2.16: #3 Rename This Fage (Pose menu), and the capture-over-copies question is now a window
--   with a rename box. #5 Convert White Fages (Pose menu): white fages become fages or
--   breakdowns, all or only the selected ones. Renamed (Doug): Claim Hand-Keyed Fages, in the Fix
--   menu (was the Repair button) with Repair Broken Fages. (#8 onion skins drawn by Flipbook: tried and
--   removed, Doug 25 Nov: it breaks a directive. Moho's own onion skins can't be set by a script.)
-- F-2.16: window buttons like Windows, top-right: minimize (buttons and the whole timing bar
--   only; fages and the camera hidden) and maximize / restore down (one box / two boxes).
-- F-2.16: click a mark in the heading (bones, points, colours...) to go to its layer: bone marks
--   to the bone layer, the others to the layers that change at that fage. Click again for the
--   next one in its list. Hovering still shows the list.
-- F-2.16: Settings ends with TOOLTIPS (Show tooltips) and TUTORIAL MODE (explain buttons before
--   they run: one switch for every explanation box; switching it on brings back any box whose
--   "Show this each time" was unticked).
-- F-2.16: Settings > ADVANCED > Key Capture Method: Bones and artwork (recommended) / Bones only (was "pin what
--   moves" / "changed only"). "Capture everything" was retired. The choice is now remembered.
-- F-2.16: Fimeline interpolation button (empty key dot with a line through it), left of PAUSE:
--   opens a Moho window (Interpolation) with three drop-downs: every fage (Pose test), this fage
--   or selected, new fages. OK applies.
--   Tooltips on every Fimeline button, the tiles, riffles, the + and the timing bar; Settings >
--   HELP > Show tooltips turns them (and the options bar's) on and off.
-- F-2.16: options bar condensed (Doug, 25 Nov): narrower boxes and menus, short labels with
--   tooltips (Pause, Jump, X, Repair), dividers with space around them. Place as Reference is a
--   tick item in the Riffle menu; Duplicate and Ripple is in the Pose menu; Repair sits at the far
--   right beside Settings.
-- F-2.16: fixes and finish (Doug: "make your best judgment", 25 Nov):
--   - Scrubbing in the Fimeline now updates the selection on release (a fage stayed selected
--     while the + showed between fages).
--   - Pose Test remembers each key's own interpolation in <name>_chz_flipbook_posetest.txt beside the .moho,
--     so switching it off after reopening the file puts them back (it used to set Smooth).
--   - (POSE TEST chip on the Fimeline: tried and taken out again, Doug 25 Nov: too crowded.
--     Pose Test stays at the top of the Interpolation menu.)
--   - Stick figure setup shows in Settings only while Stick figures only is ticked.
--   - Pose Name box tooltip: type to name or rename the fage you're on (issue #3).
-- F-2.16: options bar redone (Doug, 25 Nov): sections split by lines, Title Case, tooltips.
--   Pose Name | Riffle Name, Place as Reference | Duplicate and Ripple, Repair Broken | Insert Pause
--   [n] | Hold [n] -n +n | P B | Jump After Capture [n] | Delete Fage < camera > |
--   Interpolation | Settings. Pose Test (was Rough) is now the top of the Interpolation menu:
--   "Pose test: all Step" / "Back to each fage's own interpolation". The Hold box no longer changes the fage you're
--   on as a side effect. The Fimeline's hold chips stay plain - / + (Doug: keep the Fimeline uncluttered).
-- F-2.16: Duplicate and ripple and Repair Broken (was "Repair broken") first say what they will do
--   (OK / Cancel), with a "Show this each time" box. Untick it to skip the box; Settings > HELP
--   turns it back on.
-- F-2.16: Settings > PAUSE: count the PAUSE pill in frames (default) or in seconds. In seconds,
--   the pill shows e.g. 0.25S, steps through 0.1 / 0.25 / 0.5 / 0.75 / 1 / 1.5 / 2, takes a typed
--   decimal on double-click, and the pause is worked out from the animation's frame rate.
-- F-2.16: a time ruler under the timing bar: a numbered tick every second, a short one every
--   6 frames (at 24 fps). While you drag a grip, a fage or a hold, the heading counts the frames:
--   "FRAME 70 (+4)" or "HOLD 6 = 0.25 S". With Pause in seconds: "FRAME 97 (+2 = +0.08 S)".
-- F-2.16: fage pictures now match the drawing too (issue #7). A picture used to be filed under
--   the bones' pose only, so fages that differed only in their drawing (points, mouth shapes,
--   colours, switches) all showed the same picture. Older pictures are retaken automatically.
-- F-2.16: the Fimeline and Moho's timeline move together.
--   - Moving the playhead anywhere (Moho's timeline, arrow keys, Moho's own key buttons) selects
--     the fage it lands on, so the Fimeline shows where you are. Between fages, a single
--     selection is dropped and a "+" marker shows where the camera will put a new fage.
--     A selection of several fages stays while you move between or within them.
--   - Pressing a fage's grip or hold tick in the timing bar now also moves the playhead to it.
-- F-2.15: renamed Moho Flipbook (tool name, tooltip and the Settings heading).
-- F-2.14: the Fimeline's P|B pill no longer shows the active half's rounded end through the
--   dimmed half. Each half is now drawn as its own shape (rounded on its outer side only).
-- F-2.13: no longer labelled "experimental" (it is the official Flipbook).
-- F-2.12: colour schemes are picked from a popup. Click the swatch button (title bar) to open a
--   panel with every scheme shown in its own colours (background, pose, breakdown, card); click one
--   to use it. Click outside or on the swatch again to close. Shift-click the swatch still steps to
--   the next scheme. The panel and the swatch's outline use fixed neutral colours, so they stay
--   readable on any scheme.
-- F-2.11: pressing a fage's grip or hold tick in the bar also selects that fage (Ctrl adds to the
--   selection), so its keys are selected in Moho's timeline too.
-- F-2.10: bar grips. Each fage's start line in the bar is coloured like its tile (pose colour /
--   breakdown colour); hold ticks stay white. Resting the pointer on a grip or hold tick makes it
--   bigger and says what dragging does ("DRAG = RIPPLE" / "DRAG = HOLD n").
-- F-2.9: selecting fages also selects their keys in Moho's timeline (the fage's keys and its
--   hold-end keys, on every bone and on the drawing inside the bone layer), so Moho's own key
--   commands and AI Retime Keys work on the fages you picked. Deselecting fages deselects them.
-- F-2.8: only the pin's round head (above the bar) grabs the playhead; the bar under it is free
--   again for the white grips and hold ticks (Doug: couldn't grab the grip at the playhead).
-- F-2.7: captures on big characters, second pass. F-2.6's reuse was undone by every redraw
--   during the name box, and the real cost was finding each vector layer's style and shape-order
--   channels by reading its whole channel list - redone for every saved pose on every capture.
--   Now: the channel list is reused for the whole click (name box included), and where each
--   layer's style / shape-order channels sit is remembered until the layer gains or loses
--   channels, shapes or points. The channels themselves are still fetched fresh every time.
-- F-2.6: faster captures on big characters. The list of every channel inside the bone layer
--   (each point, style, visibility...) took about 0.7 s to build on Doc Carnage and a capture
--   built it four times. Now it is built once per click/redraw and reused within it, and the
--   fage marks are worked out during the capture itself, so the playhead no longer stalls after.
-- F-2.5: the version number sits, greyed out, at the bottom of the Settings menu.
-- F-2.4: no more 1-second stall every 3 seconds. The marks that show what a fage changes
--   (points, layer order, style...) were worked out again every 3 s by scanning every channel
--   inside the bone layer - about a second on big characters (Doc Carnage). Now they are worked
--   out only after a Flipbook edit or when the fages themselves change, never while playing.
--   (Edits made only in Moho's own timeline update the marks at the next Flipbook action.)
--   Speed log also times the channel scan (Extras), the marks (FabFlags) and pose signatures.
-- F-2.4: the playhead's top marker is a map pin (round head, point on the bar) and easy to grab:
--   pressing anywhere on the pin or the line under it scrubs, even over a white hold tick or
--   fage edge (those can still be grabbed beside the pin).
-- F-2.3: SPEED LOG (measuring only; nothing behaves differently). The tool times its own work
--   (rereading keys, menus, drawing the Fimeline, drawing pictures, taking pictures) and, each time
--   playback stops, adds a short report to <Moho Pro>/_claude_flipbook_devkit/fable_timing.txt.
--   Nothing is written to disk while Moho is playing.
-- F-2.2: pictures respect layer masks (a masked layer shows only inside the group's mask; invisible
--   mask layers are not drawn). Pictures taken by F-2 / F-2.1 are thrown away and taken again.
-- F-2.1 (after Doug reported random crashes with F-2; cause not confirmed):
--   Pictures are filled one call per piece (no triangles, no per-piece smoothing switches): about
--   a tenth of the drawing calls. Artwork is no longer read inside DrawMe (now in UpdateWidgets).
--   Lower detail budget. Crash trace added (temp file + _claude_flipbook_devkit/fable_sessions.txt).
-- F-2 (Fable Flipbook, experimental):
--   FAGE PICTURES: a fage shows the character's own artwork, redrawn small in flat colour. The
--   picture is taken when you click the camera, or when the playhead rests on a fage that has
--   none. Kept beside the .moho as <name>_chz_flipbook_fagepics.txt. Settings > Fage pictures picks artwork
--   or stick figures, and can retake every picture.
--   STICK FIGURES: bones drawn where Moho really has them (from the same snapshot), shaped like
--   Moho bones; left-side bones red, right-side green; a head shape on head bones.
--   STICK FIGURE SETUP: select bones, then hide/show, give them an icon (head, rectangle, circle,
--   triangle, star) and size it, turn selected bones 15 degrees or the whole figure 90, flip the
--   figure, drag joints. Saved as <name>_chz_flipbook_wireframe.txt.
-- F-1 (Fable Flipbook, experimental; built on Godzilla GZ-2):
--   Lettering redrawn: curves from arcs, each letter its own width, digits one width.
--   Camera is the one big coloured button and says what it records (POSE / BREAKDOWN / RIFFLE);
--   < and > are narrower; delete is a small quiet button.
--   Tile states: selected = ring; the fage you're on = a gold bar under the tile.
--   Ghost: each fage shows the previous fage's pose faintly behind its own (Settings > Fage pictures).
-- GZ-2 (Godzilla, experimental):
--   Pretty's polish merged in. 14 colour schemes: click the swatch button in the title bar
--   (Shift-click = back); the choice is remembered. "Band" schemes draw each fage as a plain card
--   with a coloured strip (pose / breakdown) carrying number, hold and frame.
--   Separate title bar. HOLD is a [HOLD|n] pill like JUMP and PAUSE. Ruler runs to the right edge.
--   Figures: tapered limbs, left side lighter and behind, head sized to the figure, floor shadow.
--   Settings menu cut to Naming / Fage pictures / Advanced (lengths are set on the pills).
--   Tool options bar laid out like the Fimeline, with dividers; "Linked" is now "Reference".
-- **************************************************
-- AI Flipbook  (Moho 14 Tools-panel tool)                    v3.1
-- v10.0 (13 Nov 2026): BETA. Every Hack and Slash feature passed Doug's tests and is now in
--       Flipbook: interpolation per fab, Jump off by default, broken fabs + Repair, bone
--       properties (flip, parent, target, IK, dynamics) and drawing style (fill, line colour,
--       line width, curve exposure) held in fabs, poses and riffles, "Update the fab?" and
--       "Update riffle?" boxes, heading marks (what each fab changes) with a list of layers
--       that opens when the pointer rests on a mark (or click to keep it open), big "n SELECTED".
-- (from HACK AND SLASH HS-1:)
--   one interpolation per fab (Interp menu: this fab / selected, and what new fabs get;
--   drawing keys follow bone keys automatically); JUMP off by default; broken-fab marker +
--   Repair broken button; "Update riffle?" when making a riffle over a pasted copy;
--   bone properties (flip, parent, IK, dynamics) and drawing style (fill, line colour, line
--   width, curve exposure) held in fabs, poses and riffles, with a diamond mark for style.
-- v8.0: fast stepping (arrow keys / timeline buttons) no longer queues up: quick redraws
--       reuse the last redraw's work.
-- v7.9: faster < > stepping (less recomputing per redraw); Shift-click < > jumps to the
--       first / last fab.
-- v7.8: fab tiles shrink only slightly (max ~18%) to fit more, then scroll.
-- v7.7: fix Lua error in Moho's Transform Bone tool (line 166, 'bone' nil): clicks on strip
--       buttons no longer hand Moho's tool a drag/release it never got the press for.
-- v7.6: stick figures leave out only dials, *target* and *root* bones (by name).
-- v7.5: stick figures leave out any bone with "root" anywhere in its name.
-- v7.4: heading: FRAME n big; IN RIFFLE medium, not bold; hold as "0.17 S (4 FRAMES)" big,
--       only while on a fab's hold.
-- v7.4: TEST BUILD: the v7.1 frame-stepping (reading real bone positions after each click)
--       is switched off, to see if it is what starts playback by itself.
-- v7.3: with HOLD on, the hold shows beside FRAME at the same size: "0.17 S (4 FRAMES)".
-- v7.2: stick figures readable: thick limbs, round joints, head circle, each centred in its
--       tile at a shared size; zero-strength body bones (point binding) no longer dropped.
-- v7.1: pose drawings now show where Moho really puts each bone (IK, targets, smart
--       bones, scale, flips), read from Moho after each mouse release and kept per fab.
-- v7.0: red X button left of the < camera > cluster deletes the fab (or the selected fabs).
-- v6.9: shape order fixed for real: Flipbook now re-fetches the shape-order (and layer-order)
--       channel for every use; the kept object went stale (Doug's probe).
-- v6.8: points mark is now a large dot (the old dot-in-square looked like the eye).
-- v6.7: eye mark = a layer is shown or hidden at this fab.
-- v6.6: small marks on each fab for what else it changes: points (dot in a square),
--       layer order (three bars), shape order (two overlapping squares).
-- v6.5: layer-order and shape-order channels wrapped so key checks/deletes always work
--       (shape order is the vector layer's "Shape Order" string channel, per Doug's probe).
-- v6.4: fix "attempt to call a nil value (method 'HasKey')" (line 804): the shape-order
--       channel found by name had no key calls. Unusable channels are now skipped.
-- v6.3: riffles always record layer visibility / switch / order (Doug's test: a layer hidden
--       after the riffle was made stayed hidden in later pastes). Anything a riffle didn't
--       record goes back to its frame-0 state inside a pasted copy, like dropped poses.
-- v6.2: with HOLD on, the heading shows the hold in seconds (frames / frame rate);
--       dragging a hold shows seconds too.
-- v6.1: shape order on vector layers (Moho's animated shape order, switched on per layer)
--       is part of a fab too.
-- v6.0: layer order (Moho's animated layer ordering on the bone layer and groups inside it)
--       is part of a fab: captured, pinned, saved in poses and riffles like visibility.
-- v5.9: riffles keep the drawing too (layer visibility, points, switches): saved in a
--       same-named action on each inner layer, put back by both kinds of paste.
-- v5.8: double-click the PAUSE or JUMP number to type any value.
-- v5.7: each fab shows a stick-figure drawing of its pose (from the Proper Flipbook demo,
--       now retired). Control bones left out (zero strength, smart bones, targets, root).
--       Settings: Show poses in the fabs (on), Show control bones in the poses (off).
-- v5.6: [PAUSE|#] and [JUMP|#] drawn as single lozenges.
-- v5.5: [PAUSE] on the strip is an insert button (no toggle).
-- v5.4: Insert pause (options bar; PAUSE toggle on the strip adds one to each new capture;
--       [#] sets the length; Settings > Pause length). JUMP split into [JUMP] [#].
--       Auto-number inserts between Wave1 and Wave2 as Wave1.1, Wave1.2.
-- v5.3: Jump defaults to 1 frame.
-- v5.2: Pin what moves also pins saved poses: a newly moving part gets its resting shape
--       stored in every saved pose that didn't record it.
-- v5.1: dropping a saved pose resets drawing parts it didn't record to their frame-0 shape.
-- v5.0: DRAWING IN FABS (stage 1): a fab holds the full state inside the bone layer -
--       bones, points, layer visibility, switch drawings. Works with a vector layer
--       inside selected (canvas drags push points). Settings > Drawing in fabs (test):
--       Pin what moves / Capture everything / Changed only.
-- v4.16: copy tab turns cyan when its fab is selected.
-- v4.15: ripple box text: one line per button with its frames, then Ctrl+Z will undo.
-- v4.14: button renamed Ripple All Back and Forth.
-- v4.13: re-capturing a copy: Ripple forward (default) / Just this one / Ripple all.
-- v4.12: copy tab always white (no dark twin highlight).
-- v4.11: fabs sharing a name (copies of one pose) show a folded top-left corner; the
--        twins of the fab you're on show it solid.
-- v4.10: re-capturing a named fab keeps its name and offers to ripple the new pose to
--        every fab of that name (and re-saves the pose); no name box.
-- v4.9: a pose dropped from Pose v carries its name; Pose v > Update every 'X' to match
--       this fab: changes cascade to all fabs of that name (asks first).
-- v4.8: Settings: Don't name breakdowns (on), Auto-number Wave1 -> Wave2 (on).
-- v4.7: Insert fab reports any error and always reaches the name box.
-- v4.6: Insert fab (options bar): pushes later fabs along by the step and adds a new fab,
--       a copy of the one you are on, in the gap. Delete page renamed Delete fab.
-- v4.5: MORE markers get breathing room (clear of the strip edge and the first cartouche).
-- v4.4: toggles are separate, taller buttons: [-] [HOLD n] [+]  [S|B]  [JUMP n]; strip a bit taller.
-- v4.3: ask-for-name on by default; MORE markers bigger/brighter; riffle tab bigger, solid purple.
-- v4.2: work area = Ctrl-click playback segment if set, else Alt-click start/end.
-- v4.1: work area read from the animation start/end (Alt+LMB / Alt+RMB on the ruler).
-- v4.0: strip redesign: periodic-table tiles (number centred, name at the bottom, real
--       frame top-right; Large adds the hold H n), tiles show only fabs in Moho's play
--       range and size themselves, big [<] [camera] [>] cluster with toggles above,
--       FRAME heading centred and bold; < > stop at the play-range ends.
-- v3.18: strip tidied: a riffle's name gets its own row at the top of its cartouche,
--       the fab names sit under it inside; no badge on copies (the capsule says copy).
-- v3.17: making a riffle wraps its own fabs in the riffle's cartouche straight away.
-- v3.16: select 2+ fabs in a row and the camera turns PURPLE: clicking it (strip or
--       options bar) makes a riffle from them (asks for a name).
-- v3.15: Riffle v starts with "Make riffle from selected fabs..." (asks for a name in
--       a small box), as well as typing a name in the Riffle box + Enter.
-- v3.14: + Hold adds another default hold each click; - Hold takes one off (0 4 8 4 0).
-- v3.13: "+ Hold" (options bar button and strip chip): gives the selected fabs, or the
--       one you're on, the default hold length.
-- v3.12: the strip camera asks for a name too (when the setting is on).
-- v3.10: strip NAME chip removed. Settings > "Ask for a name on each capture": when
--       on, capturing from the options bar (S|B / camera) opens a small box to
--       name the new fab (blank = no name). The strip camera never asks.
-- v3.8: Hold and Jump toggles, on the options bar (checkboxes) and in the strip
--       (chips beside the S|B switch). Hold = new fabs get the default hold;
--       Jump = Snapshot moves ahead by the step afterwards.
-- v3.7: strip gets its own < (left of fab 1) and > (beside the camera) page buttons;
--       the S|B switch sits on top of the camera, drawn like the options-bar pill.
-- v3.6: a pasted riffle's badge + name sit on TOP of its cartouche.
-- v3.5: current frame marked by red arrows above AND below the bar.
-- v3.4: Snapshot / Breakdown text buttons removed (the S|B switch + camera do it);
--       they come back only if Moho can't load the switch images.
-- v3.3: S|B switch on the options bar (orange S / blue B image buttons side by side;
--       the pressed one is the mode). Snapshot / Breakdown text buttons just capture.
-- v3.2: Camera on the options bar is an icon (ScriptResources/chz_moho_flipbook/chz_camera.png);
--       Snapshot / Breakdown show pressed-in for the current mode.
-- v3.1: tiles centred on one line (small ones inset equally top and bottom).
--       "Key" button removed. Snapshot = capture a key pose, Breakdown = capture
--       a breakdown, Camera = capture in the current mode. In the strip, a small
--       orange S and blue B stacked beside the camera switch that mode.
-- v3.0 = the simplified version (S1.2) adopted as the main Flipbook, 7 Nov.
--        v2.19 kept as AI_flipbook_v2.19_backup.lua in the package folder.
-- S1.2: fab tiles coloured by kind (orange = snapshot key, blue = breakdown,
--       small white = plain key); selected fabs' keys GREEN / TURQUOISE in
--       Moho's timeline again (Doug asked for it).
-- S1.1: grab a pasted riffle by its badge/name and slide it, like a fab tile.
-- Same engine and file data as v2.19, with the agreed simplifications (7 Nov):
--   * colour: a few pairs, each backed by shape. Tiles: ORANGE wide = snapshot key,
--     BLUE narrow = breakdown, small WHITE = plain key; YELLOW border = the fab
--     you're on; CYAN outline = selected (its keys turn GREEN / TURQUOISE in Moho).
--   * status: just the frame, plus anything that needs attention.
--   * options bar: set-once items (step, hold method, hold length) moved into
--     one Settings menu; Rough is a single checkbox.
-- Animate in POSES, like flipping drawings, with HOLDS built in, and leave
-- the timeline organised for detail work.
--
--   Pose bones exactly as with Transform Bone.
--   A page = pose + HOLD (frames it stays perfectly still) + travel to the next.
--   Strip along the bottom of the canvas:
--     tiles  = pages (big + orange = key pose, small + blue = breakdown,
--              yellow = the page you're on, cyan outline = selected), name above
--     bar    = the whole scene; each page's block = solid HOLD + striped TRAVEL
--     red line = current frame
--   Click a tile = select it and go there.  Ctrl-click = add/remove.
--   Shift-click = select a range.
--   Drag a tile = move that pose (and any other selected pages) earlier/later,
--     between its neighbours - nothing else moves.
--   Drag the white tick inside a block = change that page's HOLD.
--   Drag a block's start (coloured handle) = stretch the beat before it:
--     that page and everything after slide (ripple).
--   Alt while dragging = 4-frame steps.  Click/drag elsewhere in the bar = scrub.
--   Camera = SNAPSHOT: complete pose (every bone; Key = orange, Breakdown = blue),
--     short-way angles, plus the default HOLD, then jumps ahead (Shift: stay).
--   Hold drop-down + frames: how new snapshots hold
--     Off       = no hold (the pose starts moving straight away)
--     Extra key = a plain (uncoloured) copy of the pose at the end of the hold
--     Built-in  = Moho's own hold setting on the pose's keys (fewer keys;
--                 not drawn in Moho's timeline, but shown in the Flipbook bar)
--   Changing a page's pose (or re-snapping it) keeps its Extra-key hold in step.
--   Key colours in Moho's timeline: ORANGE = snapshot (key pose), BLUE = breakdown,
--     GREEN / TURQUOISE = the same while the fab is selected, WHITE = everything else
--     (holds, in-betweens, unsaved tweaks). Red keys from older versions count as orange.
--   The bar zooms to Moho's play range (the green..red range) when one is set.
--   Status (page, frame, hold, range...) is drawn along the top of the strip.
--   Corner button (top right of the strip) = Compact / Large strip.
--   SAVED POSES: naming a fab also saves its pose in the file (as a Moho action
--     "pose: <name>"). Pose v lists saved poses (they survive deleting, moving or
--     editing fabs), then named fabs not saved yet; "Forget: <name>" removes one.
--   RIFFLES: select fabs, type a name in the Riffle box + Enter = Moho action
--     "riffle: <name>" holding every bone key from the first selected fab to the
--     end of the last one's hold (spacing, holds, interpolation kept). Use Moho's
--     Actions window to edit / rename / delete / Insert Copy it.
--   PASTE RIFFLE (Riffle v): pick a riffle = paste it at the current frame.
--     Linked OFF = a copy: the riffle's keys laid in as fabs, wrapped in a purple
--     CAPSULE (fanned-pages badge + name under the tiles; click the name = select
--     its fabs). A reference is a page of its own: click / Ctrl / Shift-click
--     to select it with fabs, drag its tile to move it, ripple and Delete page
--     work on it too. Linked ON = Moho's linked reference (same as Actions window > Insert Reference):
--     drawn as a purple STACK OF PAGES with a chain link, no fabs inside. Any key
--     inside a reference's span cuts it short - shown as a red slash + warning.
--     Either asks before covering existing fabs (they're replaced).
--   Delete page = removes every selected fab (or the one you're on).
--   Current frame = red arrows above and below the bar.
--   Either way the hold never counts as a page.
--
--   Options bar:  < >  Snapshot [Key|Breakdown] +step  hold [n]
--                 Name [____]  Pose v   Riffle [____]  Riffle v  [ ] Linked
--                 Delete page  Rough / Smooth
--   Pose v   = saved poses (pick = paste at this frame), then "Forget: <pose>".
--   Riffle v = riffles (pick = paste at this frame; Linked decides copy/reference).
-- Written by Claude (AI) for Douglas Craven, 2026
-- **************************************************

ScriptName = "CHZ_MohoFlipbook"
CHZ_MohoFlipbook = {}
local T = CHZ_MohoFlipbook

-- Files Flipbook keeps beside the .moho carry its own name (<name>_chz_flipbook_<what>.txt), so
-- they can't be mistaken for another script's. A file under the old beta name (<name>_<what>.txt)
-- is renamed once, so nothing already saved is lost.
local function sideFile(moho, what)
	local path = ""
	pcall(function() path = moho.document:Path() or "" end)
	if path == "" then return nil end
	local base = path:gsub("%.[^%.\\/]*$", "")
	local new, old = base .. "_chz_flipbook_" .. what .. ".txt", base .. "_" .. what .. ".txt"
	local function exists(p) local fh = io.open(p, "r"); if fh then fh:close(); return true end; return false end
	if not exists(new) and exists(old) then
		local ok = pcall(function() assert(os.rename(old, new)) end)
		if not ok then return old end
	end
	return new
end

-- F-2.3: speed log. PERF.add(name, seconds) collects timings into the current bucket
-- ("playing" or "stopped"); PERF.flush writes a report when playback stops.
local DEV = false   -- developer timing log and session notes (Claude's dev kit); off in releases
local PERF = { b = {}, n = {}, playing = false, frames = 0, t0 = nil, lastFlush = 0 }
function PERF.add(name, dt)
	local b = PERF.b[name]
	if b == nil then b = { n = 0, sum = 0, max = 0 }; PERF.b[name] = b end
	b.n = b.n + 1; b.sum = b.sum + dt
	if dt > b.max then b.max = dt end
end
function PERF.wrap(tbl, name, label)
	local f = tbl[name]
	if type(f) ~= "function" then return end
	tbl[name] = function(...)
		local t = os.clock()
		local r = table.pack(f(...))
		PERF.add(label or name, os.clock() - t)
		return table.unpack(r, 1, r.n)
	end
end
function PERF.flush(moho, why)
	if not DEV then return end
	if next(PERF.b) == nil then return end
	pcall(function()
		local dir = moho:UserAppDir()
		if dir == nil or dir == "" then return end
		local fh = io.open(dir .. "/_claude_flipbook_devkit/fable_timing.txt", "a")
		if fh == nil then return end
		local file = "?"
		pcall(function() file = (moho.document:Path() or "?"):gsub("^.*[\\/]", "") end)
		local span = PERF.t0 and (os.clock() - PERF.t0) or 0
		fh:write(string.format("%s  %s  %s  %s: %d redraws in %.1f s (%.1f per s)\n",
			os.date("%Y-%m-%d %H:%M:%S"), T:Version(), file, why, PERF.frames, span,
			span > 0 and PERF.frames / span or 0))
		local n = PERF.n
		fh:write(string.format("    file size: %d bone channels, %d keys, %d fages, %d picture pieces, %d picture points\n",
			n.channels or 0, n.keys or 0, n.pages or 0, n.pieces or 0, n.points or 0))
		local names = {}
		for k in pairs(PERF.b) do names[#names + 1] = k end
		table.sort(names, function(a, b) return PERF.b[a].sum > PERF.b[b].sum end)
		for _, k in ipairs(names) do
			local b = PERF.b[k]
			fh:write(string.format("    %-22s calls %6d   total %8.0f ms   avg %7.2f ms   max %7.1f ms\n",
				k, b.n, b.sum * 1000, b.sum * 1000 / b.n, b.max * 1000))
		end
		fh:close()
	end)
	PERF.b = {}; PERF.frames = 0; PERF.t0 = nil; PERF.lastFlush = os.clock()
end
-- called at the start of every DrawMe: counts redraws, flushes when playback stops
function PERF.tick(moho)
	local playing = false
	pcall(function() playing = moho:IsPlaying() end)
	if PERF.playing and not playing then PERF.flush(moho, "PLAYBACK") end
	if playing and not PERF.playing then
		if PERF.frames > 0 then PERF.flush(moho, "working (not playing)") end
	end
	if not playing and PERF.frames >= 200 then PERF.flush(moho, "working (not playing)") end
	PERF.playing = playing
	if PERF.t0 == nil then PERF.t0 = os.clock() end
	PERF.frames = PERF.frames + 1
end
T._perf = PERF

function T:Name()        return "CHZ Moho Flipbook" end
function T:Version()     return "1.0.0" end   -- release 1.0.0 (3 Dec 2026), made from F-2.16br   -- 3 Dec: riffle selection checked before the name box   -- 3 Dec: Delete All Poses / Delete All Riffles (menus only)   -- 28 Nov: clearer re-pick note for Full/Minimal   -- 28 Nov: space between interp and P B   -- 28 Nov: line after Settings; none between Pose and Riffle   -- 28 Nov: Fix menu -> Repair and Claim picture buttons   -- 28 Nov: 4 px between controls (2 too tight)   -- 28 Nov: tighter bar for 175%   -- 28 Nov: bar mirrors the Fimeline title bar; name boxes removed   -- 28 Nov: Riffle box needs 2+ adjacent fages   -- 28 Nov: naming in a gap captures a proper fage   -- 28 Nov: Full bar = marked-up bar; Minimal bar added   -- 28 Nov: compact bar laid out from Doug's mark-up   -- 28 Nov: compact options bar (fits 150% laptop screens)   -- 26 Nov: test build after F-2.16z   -- 26 Nov: Bug Hunt fixes; bigger +; three-dots Settings; Refresh Preview Images button
function T:UILabel()     return "Moho Flipbook" end
function T:Creator()     return "Cheesoid (Doug Craven using Anthropic Claude)" end
function T:Description() return "Pose bones; pages with holds on the canvas; snapshot/name/copy poses; drag to retime; Pose Test" end
function T:ColorizeIcon() return true end

-- F-2.16 (Doug, 25 Nov): the icon is always visible. With no bone layer the Fimeline shows a
-- message where the fages go, and the bar shows a status box saying the same (Settings > HELP >
-- 26 Nov: always shown). No popups. The tool never creates, moves or selects anything for you.
function T:IsRelevant(moho) return true end
function T:IsEnabled(moho) return true end
function T:HasBones(moho)
	local ok, r = pcall(function()
		local sk = moho:Skeleton() or moho:ParentSkeleton()
		return sk ~= nil and sk:CountBones() > 0
	end)
	if ok and r then return true end
	-- F-2.16 (Doug, 25 Nov): any bone layer with a bone in the file counts, even when the
	-- selected layer is outside it (Flipbook then works on that bone layer)
	return self:AnyBoneLayer(moho) ~= nil
end
-- the bone layer (with at least one bone) Flipbook works on when the selected layer isn't in one:
-- the one used last if it's still there, otherwise the first from the top of the layer list
function T:AnyBoneLayer(moho)
	local found, first = nil, nil
	local want = self.lastBoneUID
	local function walk(get, n)
		for i = n - 1, 0, -1 do
			if found then return end
			local l = get(i)
			if l then
				if l:LayerType() == MOHO.LT_BONE then
					local nb = 0
					pcall(function() nb = moho:LayerAsBone(l):Skeleton():CountBones() end)
					if nb > 0 then
						if first == nil then first = l end
						if want then
							local u = nil
							pcall(function() u = tostring(l:UUID()) end)
							if u == want then found = l; return end
						end
					end
				end
				local gl = nil
				pcall(function() if l:IsGroupType() then gl = moho:LayerAsGroup(l) end end)
				if gl then walk(function(j) return gl:Layer(j) end, gl:CountLayers()) end
			end
		end
	end
	pcall(function() walk(function(i) return moho.document:Layer(i) end, moho.document:CountLayers()) end)
	return found or first
end
T.NOBONES = "Needs a bone layer with at least 1 bone."
T.GEAR = "\226\139\174"   -- 26 Nov (Doug): vertical three dots (U+22EE) as UTF-8 bytes; the gear (U+2699) showed blank in Moho's font

-- ---------------- state ----------------
T.scheme      = 1         -- 26 Nov (Doug): starts on Default (was Paper & Ink)
T.step        = 1         -- Snapshot jumps ahead this many frames (default 1, v5.3)
T.holdDefault = 4         -- new pages hold this many frames
T.large       = false     -- strip size: false = Compact, true = Large (corner button)
T.mini        = false     -- F-2.16: minimized: only the button row and the timing bar
T.holdOn      = false     -- Hold drop-down: Off / Extra key / Built-in
T.holdMode    = "native"  -- "native" = Built-in hold (default here); "keys" = extra key at the hold end
T.snapType    = "key"
T.rough       = false
T.linked      = false
T.jump        = false     -- HS: Snapshot jump starts OFF
T.noBrkNames  = true      -- Settings: breakdowns aren't named (v4.8)
T.autoNum     = true      -- Settings: Wave1 -> suggest Wave2 (v4.8)
T.showPoses   = true      -- v5.7 Settings: stick-figure pose drawn in each fab
T.showCtrl    = false     -- v5.7 Settings: include control bones in those drawings
T.askName     = true      -- Settings: ask for a name on each capture (default on, v4.3)     -- Riffle v pastes a copy (false) or a linked reference (true)
T.savedInterp = {}
T.pauseLen    = 6         -- v5.4: pause length (frames)
-- 26 Nov (Doug): remembered between sessions (SavePrefs / LoadPrefs), on top of the ones saved by name
T.PREF_BOOLS = { "askName", "noBrkNames", "autoNum", "showPoses", "showCtrl", "holdOn", "jump", "large", "mini", "barMinimal" }
T.PREF_NUMS  = { "step", "holdDefault", "pauseLen" }
T.pauseUnits  = "frames"  -- F-2.16: the PAUSE pill counts in "frames" (default) or "seconds"
T.pauseSecs   = 0.25      -- F-2.16: pause length when counting in seconds
T.dupInfo     = true      -- F-2.16: Duplicate and ripple explains itself first ("Show this each time")
T.repInfo     = true      -- F-2.16: Repair Broken explains itself first
T.holdInfo    = true      -- F-2.16: the Hold switch explains itself first
T.linkInfo    = true      -- 27 Nov (Doug): As reference explains itself first (Tutorial Mode)
T.barMinimal  = false     -- 28 Nov (Doug): Settings > OPTIONS BAR: Full bar (default) / Minimal bar (Settings, Fix, Pose, Riffle, P B, camera, interp)
T.jumpInfo    = true      -- 26 Nov (Doug): the Jump switch explains itself first, like Hold
T.boneInfo    = true      -- 26 Nov (Doug): Make Bone Layer explains what to do next
T.claimInfo   = true      -- 26 Nov (Doug): Claim Hand-Keyed Fages explains itself first
T.showTips    = true      -- F-2.16: tooltips on the Fimeline and the options bar (Settings > TOOLTIPS)
T.tipLevel    = "all"     -- 26 Nov (Doug): "all", "hard" (only the not-obvious ones) or "off"; showTips = level ~= "off"
-- 26 Nov (Doug): Fimeline tooltips that are left out with "Show hard stuff only" (the obvious ones)
T.TIPS_EASY = { cam = true, prev = true, next = true, del = true, zero = true, modeS = true, modeB = true,
	size = true, playhead = true }   -- Pause, Hold and Jump numbers count as hard (Doug)
T.tutorial    = true      -- F-2.16: tutorial mode: buttons explain themselves before they run
T.TIPS = {   -- F-2.16: Fimeline tooltips say what each thing is / does (Doug: not how to use it)
	cam = "CAPTURE THE POSE",
	prev = "PREVIOUS FAGE",
	next = "NEXT FAGE",
	del = "DELETE THE FAGE",
	zero = "GO TO FRAME 0 AND BACK",
	modeS = "CAPTURE KEY POSES",
	modeB = "CAPTURE BREAKDOWNS",
	pauseChip = "INSERT A PAUSE",
	pauseNum = "PAUSE LENGTH",
	holdChip = "HOLD NEW FAGES",
	holdNum = "HOLD LENGTH",
	addHold = "LENGTHEN SELECTED HOLDS",
	subHold = "SHORTEN SELECTED HOLDS",
	jumpChip = "JUMP AFTER CAPTURE",
	jumpNum = "JUMP LENGTH",
	interp = "INTERPOLATION",
	size = "MAXIMIZE / RESTORE DOWN",
	mini = "MINIMIZE",
	scheme = "COLOUR SCHEME",
	playhead = "PLAYHEAD",
	plus = "NEW FAGE GOES HERE",
	refresh = "REFRESH PREVIEW IMAGES",
	rename = "RENAME THE FAGE",
	repair = "REPAIR BROKEN FAGES",
	claim = "CLAIM UNCLAIMED FAGES",
}
T.PAUSE_SECS  = { 0.1, 0.25, 0.5, 0.75, 1, 1.5, 2 }
T.pinMode     = "pin"     -- v5.0 (test): "pin" = Pin what moves, "all" = Capture everything, "changed" = Changed only
T.pages       = {}
T.sel         = {}        -- selected page frames: sel[frame] = true
T.anchor      = nil       -- frame of the last plain click (Shift-click range start)
T.hits        = nil
T.drag        = nil       -- nil | "scrub" | { mode = "move"|"ripple"|"hold", ... }

-- Moho key colours: 0 plain(white) 1 red 2 orange 3 yellow 4 green 5 blue 9 turquoise
local PLAIN = 0
local ORANGE, BLUE = 2, 5          -- snapshot (key pose), breakdown
local GREEN, TURQ = 4, 9           -- the same, while the fab is selected
local RED = ORANGE                 -- new key poses are orange
local function isKeyTag(t) return t == 1 or t == ORANGE or t == GREEN end   -- 1 = red, from older versions
local function isBrkTag(t) return t == BLUE or t == TURQ end
local EPS = 1e-5
local TWO_PI = math.pi * 2

T.MSG_PREV   = MOHO.MSG_BASE
T.MSG_NEXT   = MOHO.MSG_BASE + 1
T.MSG_SNAP   = MOHO.MSG_BASE + 2
T.MSG_STEP   = MOHO.MSG_BASE + 3
T.MSG_ROUGH  = MOHO.MSG_BASE + 4
T.MSG_SMOOTH = MOHO.MSG_BASE + 5
T.MSG_KEY    = MOHO.MSG_BASE + 6
T.MSG_BRK    = MOHO.MSG_BASE + 7
T.MSG_NAME   = MOHO.MSG_BASE + 8
T.MSG_DEL    = MOHO.MSG_BASE + 9
T.MSG_HOLD   = MOHO.MSG_BASE + 10
T.MSG_HKEYS  = MOHO.MSG_BASE + 11
T.MSG_HNAT   = MOHO.MSG_BASE + 12
T.MSG_HON    = MOHO.MSG_BASE + 13
T.MSG_HOFF   = MOHO.MSG_BASE + 14
T.MSG_RIFF   = MOHO.MSG_BASE + 15
T.MSG_LINK   = MOHO.MSG_BASE + 16
T.MSG_RPICK  = MOHO.MSG_BASE + 500   -- + index of riffle
T.MSG_RTOG   = MOHO.MSG_BASE + 17
T.MSG_MODES  = MOHO.MSG_BASE + 18
T.MSG_MODEB  = MOHO.MSG_BASE + 19
T.MSG_HTOG   = MOHO.MSG_BASE + 20
T.MSG_JTOG   = MOHO.MSG_BASE + 21
T.MSG_ADDH   = MOHO.MSG_BASE + 22
T.MSG_SUBH   = MOHO.MSG_BASE + 23
T.MSG_RNEW   = MOHO.MSG_BASE + 24
T.MSG_INS    = MOHO.MSG_BASE + 25   -- v4.6 Insert fab
T.MSG_PAUSE  = MOHO.MSG_BASE + 26   -- v5.4 Insert pause
T.MSG_PAUSEBOX = MOHO.MSG_BASE + 27 -- F-2.16 pause length box (options bar)
T.MSG_INTERPDLG = MOHO.MSG_BASE + 28 -- F-2.16 opens the Interpolation window
T.MSG_RENAME  = MOHO.MSG_BASE + 29   -- F-2.16 Rename This Fage (#3)
T.MSG_CONVERT = MOHO.MSG_BASE + 30   -- F-2.16 Claim Hand-Keyed Fages (#5)
T.MSG_DELPOSES = MOHO.MSG_BASE + 31   -- 3 Dec (Doug): Pose > Delete All Poses...
T.MSG_DELRIFFS = MOHO.MSG_BASE + 32   -- 3 Dec (Doug): Riffle > Delete All Riffles...
T.MSG_SETBASE = MOHO.MSG_BASE + 300  -- Settings menu: +1.. steps, +21.. hold lengths
T.MSG_POSE   = MOHO.MSG_BASE + 100   -- + index of named pose

-- ---------------- helpers ----------------
local function same(a, b)
	if type(a) == "number" and type(b) == "number" then return math.abs(a - b) < EPS end
	if type(a) ~= "table" or type(b) ~= "table" then return a == b end
	if a.r ~= nil then return a.r == b.r and a.g == b.g and a.b == b.b and a.a == b.a end
	if a.x == nil or b.x == nil then return false end
	return math.abs(a.x - b.x) < EPS and math.abs(a.y - b.y) < EPS
end
local function copyv(v)
	local t = type(v)
	if t == "number" or t == "boolean" or t == "string" or v == nil then return v end
	-- HS: colours (fill / line colour channels)
	local isCol = false
	pcall(function() isCol = (v.r ~= nil and v.g ~= nil) end)
	if isCol then
		-- v9.8 / HS-13: remember which kind of colour Moho handed us. A ColorVector holds 0..1
		-- fractions; writing those back as a 0..255 colour turned white into near-black,
		-- near-transparent (Doug's white/pink ball faded to transparent).
		local cv = false
		pcall(function() cv = (v.AsColorStruct ~= nil) end)
		return { r = v.r, g = v.g, b = v.b, a = v.a, cv = cv }
	end
	return { x = v.x, y = v.y }
end
local function channels(b) return { b.fAnimAngle, b.fAnimPos, b.fAnimScale } end

local function keyFrames(ch)
	local fr = {}
	for k = 0, ch:CountKeys() - 1 do table.insert(fr, ch:GetKeyWhen(k)) end
	table.sort(fr)
	return fr
end

local function getTag(ch, f)
	local t = 0
	pcall(function() local it = MOHO.InterpSetting:new_local(); ch:GetKeyInterp(f, it); t = it.tags or 0 end)
	return t
end
local function setTag(ch, f, tag)
	pcall(function() local it = MOHO.InterpSetting:new_local(); ch:GetKeyInterp(f, it); it.tags = tag; ch:SetKeyInterp(f, it) end)
end

-- Moho's own "hold frames" on a key (nil if this Moho doesn't expose it to scripts)
local function getHold(ch, f)
	local h = nil
	pcall(function() local it = MOHO.InterpSetting:new_local(); ch:GetKeyInterp(f, it); h = it.hold end)
	return h
end
local function setHold(ch, f, h)
	local ok = false
	pcall(function()
		local it = MOHO.InterpSetting:new_local()
		ch:GetKeyInterp(f, it)
		if it.hold ~= nil then it.hold = h; ch:SetKeyInterp(f, it); ok = true end
	end)
	return ok
end

-- change a key's interpolation, keeping its colour; returns the old mode
local function setMode(ch, f, mode)
	local it = MOHO.InterpSetting:new_local()
	ch:GetKeyInterp(f, it)
	local old = it.interpMode
	if old ~= nil then
		it.interpMode = mode
		ch:SetKeyInterp(f, it)
	else
		local tag = it.tags
		ch:SetKeyInterp(f, mode, 0.1, 0.5)
		if tag then setTag(ch, f, tag) end
	end
	return old
end

-- the angle equivalent to a that is closest to ref (never swing the long way)
local function shortWay(a, ref)
	while a - ref > math.pi do a = a - TWO_PI end
	while a - ref < -math.pi do a = a + TWO_PI end
	return a
end
-- value of the key before frame f (nil if none)
local function prevKeyValue(ch, f)
	local best
	for _, k in ipairs(keyFrames(ch)) do if k < f then best = k end end
	if best == nil then return nil end
	return ch:GetValue(best)
end

-- ---------------- markers (pose names) ----------------
-- Scene markers if Moho exposes them to scripts, otherwise the bone layer's markers.
function T:Markers(moho)
	local m = nil
	pcall(function() m = moho.document.fTimelineMarkers end)
	if m ~= nil then self.markerWhere = "scene" return m end
	pcall(function() m = moho.layer.fTimelineMarkers end)
	self.markerWhere = "bone layer"
	return m
end
local function clean(s) s = tostring(s or ""); return (s:gsub("[\r\n]+$", ""):gsub("^%s+", ""):gsub("%s+$", "")) end
function T:ReadNames(moho)
	local names = {}
	local m = self:Markers(moho)
	if m then
		pcall(function()
			for k = 0, m:CountKeys() - 1 do
				local f = m:GetKeyWhen(k)
				local s = clean(m:GetValueByID(k))
				if f >= 0 and s ~= "" then names[f] = s end
			end
		end)
	end
	self.names = names
	return names
end
-- Frames whose markers the Flipbook created, kept in the bone layer's tags
-- ("aifb=19.40.75") so cleanup never touches your own markers.
local REG = "aifb="      -- frames of pose names the Flipbook made
local HREG = "aifbh="    -- frames of Extra-key hold keys the Flipbook made
local function readReg(moho, prefix)
	local tags = ""
	pcall(function() tags = moho.layer:UserTags() or "" end)
	local set = {}
	for raw in tags:gmatch("[^,]+") do
		local t = raw:match("^%s*(.-)%s*$")
		if t:sub(1, #prefix) == prefix then
			for n in t:sub(#prefix + 1):gmatch("%d+") do set[tonumber(n)] = true end
		end
	end
	return set
end
local function saveReg(moho, prefix, set)
	local fr = {}
	for f in pairs(set) do table.insert(fr, f) end
	table.sort(fr)
	pcall(function()
		local tags = moho.layer:UserTags() or ""
		local keep = {}
		for raw in tags:gmatch("[^,]+") do
			local t = raw:match("^%s*(.-)%s*$")
			if t ~= "" and t:sub(1, #prefix) ~= prefix then table.insert(keep, t) end
		end
		if #fr > 0 then table.insert(keep, prefix .. table.concat(fr, ".")) end
		moho.layer:SetUserTags(table.concat(keep, ", "))
	end)
end
function T:OwnFrames(moho) return readReg(moho, REG) end
function T:HoldFrames(moho) return readReg(moho, HREG) end
function T:SaveHoldFrames(moho, set) saveReg(moho, HREG, set) end

function T:SaveOwnFrames(moho, set) saveReg(moho, REG, set) end

function T:SetName(moho, f, name)
	local m = self:Markers(moho)
	if m == nil then return end
	name = clean(name)
	local own = self:OwnFrames(moho)
	pcall(function()
		if name == "" then m:DeleteKey(f); own[f] = nil
		else m:SetValue(f, name); own[f] = true end
	end)
	self:SaveOwnFrames(moho, own)
end

-- remove Flipbook names that no longer sit on a page (page deleted in the timeline)
function T:CleanNames(moho)
	local own = self:OwnFrames(moho)
	if next(own) == nil then return end
	local isPage = {}
	for _, p in ipairs(self.pages) do isPage[p.frame] = true end
	local m = self:Markers(moho)
	local changed = false
	for f in pairs(own) do
		if not isPage[f] then
			if m then pcall(function() m:DeleteKey(f) end) end
			own[f] = nil
			changed = true
		end
	end
	if changed then self:SaveOwnFrames(moho, own); self:ReadNames(moho) end
end

-- pasted riffle copies, kept in the bone layer's tags: "aifbr=77~22~Wave|120~10~Nod"
local RREG = "aifbr="
function T:CopyRiffles(moho)
	local tags, list = "", {}
	pcall(function() tags = moho.layer:UserTags() or "" end)
	for raw in tags:gmatch("[^,]+") do
		local t = raw:match("^%s*(.-)%s*$")
		if t:sub(1, #RREG) == RREG then
			for e in t:sub(#RREG + 1):gmatch("[^|]+") do
				local f, n, name = e:match("^(%-?%d+)~(%d+)~(.*)$")
				if f then table.insert(list, { frame = tonumber(f), len = tonumber(n), name = name }) end
			end
		end
	end
	table.sort(list, function(a, b) return a.frame < b.frame end)
	return list
end
function T:SaveCopyRiffles(moho, list)
	local parts = {}
	for _, r in ipairs(list) do
		table.insert(parts, string.format("%d~%d~%s", r.frame, r.len, (r.name:gsub("[,|~]", ""))))
	end
	pcall(function()
		local tags = moho.layer:UserTags() or ""
		local keep = {}
		for raw in tags:gmatch("[^,]+") do
			local t = raw:match("^%s*(.-)%s*$")
			if t ~= "" and t:sub(1, #RREG) ~= RREG then table.insert(keep, t) end
		end
		if #parts > 0 then table.insert(keep, RREG .. table.concat(parts, "|")) end
		moho.layer:SetUserTags(table.concat(keep, ", "))
	end)
end

-- 3 Dec (Doug): Delete All Poses / Delete All Riffles only take names off the menus. The Moho
-- actions behind them stay (placed fages and riffle references keep working). Hidden names are
-- kept in the bone layer's tags: "aifbhp=Wave|Nod" (poses), "aifbhr=Dance" (riffles).
-- Saving a pose or making a riffle with a hidden name shows it again.
local HIDE = { p = "aifbhp=", r = "aifbhr=" }
local function hideEnc(n) return (n:gsub("[%%,|]", function(c) return string.format("%%%02X", c:byte()) end)) end
local function hideDec(n) return (n:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end
function T:HiddenNames(moho, kind)
	local set, tags = {}, ""
	pcall(function() tags = moho.layer:UserTags() or "" end)
	for raw in tags:gmatch("[^,]+") do
		local t = raw:match("^%s*(.-)%s*$")
		if t:sub(1, #HIDE[kind]) == HIDE[kind] then
			for e in t:sub(#HIDE[kind] + 1):gmatch("[^|]+") do set[hideDec(e)] = true end
		end
	end
	return set
end
function T:SetHiddenNames(moho, kind, set)
	local parts = {}
	for n in pairs(set) do table.insert(parts, hideEnc(n)) end
	table.sort(parts)
	pcall(function()
		local tags = moho.layer:UserTags() or ""
		local keep = {}
		for raw in tags:gmatch("[^,]+") do
			local t = raw:match("^%s*(.-)%s*$")
			if t ~= "" and t:sub(1, #HIDE[kind]) ~= HIDE[kind] then table.insert(keep, t) end
		end
		if #parts > 0 then table.insert(keep, HIDE[kind] .. table.concat(parts, "|")) end
		moho.layer:SetUserTags(table.concat(keep, ", "))
	end)
end
function T:Unhide(moho, kind, name)
	local set = self:HiddenNames(moho, kind)
	if set[name] then set[name] = nil; self:SetHiddenNames(moho, kind, set) end
end
-- names shown on the menu: saved names that aren't hidden
function T:ShownNames(moho, kind, list)
	local hid, out = self:HiddenNames(moho, kind), {}
	for _, n in ipairs(list) do if not hid[n] then table.insert(out, n) end end
	return out
end

local POSE_MODE = (MOHO.INTERP_POSE ~= nil) and MOHO.INTERP_POSE or 6   -- Moho's "reference to an action" key

-- ---------------- reading pages ----------------
-- every key frame of every bone channel: keys[f] = list of { ch, changed, tag }
local function allBoneChannels(skel)
	local list = {}
	for i = 0, skel:CountBones() - 1 do
		for c, ch in ipairs(channels(skel:Bone(i))) do table.insert(list, { ch = ch, bone = i, c = c }) end
	end
	return list
end

function T:ReadPages(moho)
	local skel = moho:Skeleton()
	local chans = skel and allBoneChannels(skel) or {}
	PERF.n.channels = #chans; PERF.n.keys = 0
	-- which frames are pages: a channel CHANGES there, or the key is coloured red/blue
	local isPage, star, brk, anyKey = {}, {}, {}, {}
	local keyCount = {}   -- HS: bone channels keyed at each frame (for broken fabs)
	local animTotal = 0   -- HS: channels with any key after frame 0 (bones never animated don't count)
	local refAt = {}           -- reference keys: refAt[f] = action name
	local holdReg = self:HoldFrames(moho)
	for _, it in ipairs(chans) do
		pcall(function()
			local frames = keyFrames(it.ch)
			PERF.n.keys = PERF.n.keys + #frames
			if #frames > 1 or (#frames == 1 and frames[1] > 0) then animTotal = animTotal + 1 end
			local prev = nil
			for _, f in ipairs(frames) do
				local v = copyv(it.ch:GetValue(f))
				local ip = MOHO.InterpSetting:new_local()
				pcall(function() it.ch:GetKeyInterp(f, ip) end)
				if f > 0 and ip.interpMode == POSE_MODE then
					if refAt[f] == nil then
						refAt[f] = "?"
						pcall(function() refAt[f] = it.ch:ActionName(math.floor((ip.val1 or 0) + 0.5)) or "?" end)
					elseif refAt[f] == "?" then
						pcall(function() refAt[f] = it.ch:ActionName(math.floor((ip.val1 or 0) + 0.5)) or "?" end)
					end
				elseif f > 0 then
					anyKey[f] = true
					keyCount[f] = (keyCount[f] or 0) + 1
					local tag = getTag(it.ch, f)
					if isKeyTag(tag) then isPage[f] = true; star[f] = true
					elseif isBrkTag(tag) then isPage[f] = true; brk[f] = true
					elseif prev ~= nil and not same(v, prev) then isPage[f] = true end
				end
				prev = v
			end
		end)
	end
	for f in pairs(holdReg) do if not star[f] and not brk[f] then isPage[f] = nil end end
	for f in pairs(refAt) do if not star[f] and not brk[f] then isPage[f] = nil end end
	local names = self:ReadNames(moho)
	local pages = {}
	for f in pairs(isPage) do
		table.insert(pages, { frame = f, star = star[f] or false, breakdown = (not star[f]) and (brk[f] or false), name = names[f],
			broken = (star[f] or brk[f]) and (keyCount[f] or 0) > 0 and (keyCount[f] or 0) < animTotal })   -- HS
	end
	for f, nm in pairs(refAt) do
		if not isPage[f] then
			table.insert(pages, { frame = f, star = false, breakdown = false, ref = true, riffle = nm, len = self:RiffleLength(moho, nm) })
		end
	end
	table.sort(pages, function(a, b) return a.frame < b.frame end)
	local last = 240
	pcall(function() last = moho.document:EndFrame() end)
	-- span = frames until the next page; hold = last keyed frame inside the span
	-- where every key is a plain copy of the page's pose
	for i, p in ipairs(pages) do
		local nextF = pages[i + 1] and pages[i + 1].frame or (last + 1)
		p.span = math.max(1, nextF - p.frame)
		p.hold = 0
		p.native = 0
		p.holdFrame = nil
		p.stale = false
		if not p.ref then
		for _, it in ipairs(chans) do
			local ok, h = pcall(function() if it.ch:HasKey(p.frame) then return getHold(it.ch, p.frame) end end)
			if ok and h and h > p.native then p.native = h end
		end
		-- a hold key the Flipbook made (registered) wins, even if it no longer matches
		for f = p.frame + 1, nextF - 1 do
			if holdReg[f] and anyKey[f] then
				p.hold = f - p.frame; p.holdFrame = f
				for _, it in ipairs(chans) do
					pcall(function()
						if it.ch:HasKey(f) and not same(copyv(it.ch:GetValue(f)), copyv(it.ch:GetValue(p.frame))) then p.stale = true end
					end)
					if p.stale then break end
				end
				break
			end
		end
		for f = nextF - 1, p.frame + 1, -1 do
			if p.holdFrame then break end
			if anyKey[f] then
				local allSame = true
				for _, it in ipairs(chans) do
					local ok = pcall(function()
						if it.ch:HasKey(f) and not same(copyv(it.ch:GetValue(f)), copyv(it.ch:GetValue(p.frame))) then allSame = false end
					end)
					if not allSame then break end
				end
				if allSame then p.hold = f - p.frame; p.holdFrame = f; break end
			end
		end
		if p.native > p.hold then p.hold = math.min(p.native, p.span - 1) end
		end
	end
	self.pages = pages
	self.endFrame = math.max(last, pages[#pages] and pages[#pages].frame or 1)
	-- references (linked riffles / actions) and pasted copies
	local refs = {}
	for _, p in ipairs(pages) do
		if p.ref then
			local stop = p.frame + math.max(1, p.len) - 1
			for _, pg in ipairs(pages) do
				if pg.frame > p.frame and pg.frame <= stop then p.cut = pg.frame; break end
			end
			table.insert(refs, { frame = p.frame, name = p.riffle, len = p.len, cut = p.cut, page = p })
		end
	end
	self.refs = refs
	local copies, keep, changed = self:CopyRiffles(moho), {}, false
	local isP = {}
	for _, pg in ipairs(pages) do isP[pg.frame] = true end
	for _, c in ipairs(copies) do
		if isP[c.frame] then table.insert(keep, c) else changed = true end   -- its first fab is gone
	end
	if changed and not self.drag then self:SaveCopyRiffles(moho, keep) end
	self.copies = keep
	-- forget selections of pages that no longer exist
	local valid = {}
	for _, p in ipairs(pages) do valid[p.frame] = true end
	for f in pairs(self.sel) do if not valid[f] then self.sel[f] = nil end end
	return pages
end

function T:CurrentIndex(frame)
	local idx, exact = 0, false
	for i, p in ipairs(self.pages) do
		if p.frame <= frame then idx = i; exact = (p.frame == frame) end
	end
	return idx, exact
end
function T:IndexOfFrame(f)
	for i, p in ipairs(self.pages) do if p.frame == f then return i end end
	return nil
end

-- ---------------- writing ----------------
local function toVec(v)
	if type(v) == "table" and v.r ~= nil then
		local frac = v.cv
		if frac == nil then frac = (v.r <= 1 and v.g <= 1 and v.b <= 1 and (v.a or 1) <= 1) end
		if frac then
			local c = LM.ColorVector:new_local(); c:Set(v.r, v.g, v.b, v.a or 1); return c
		end
		local c = LM.rgb_color:new_local(); c.r, c.g, c.b, c.a = v.r, v.g, v.b, v.a or 255; return c
	end
	if type(v) == "table" then local vv = LM.Vector2:new_local(); vv:Set(v.x, v.y); return vv end
	return v
end


-- ======================================================================
-- v5.0 DRAWING IN FABS: a fab is the full state of everything inside the bone layer
-- (bones + points on vector layers + layer visibility + switch drawings)
-- ======================================================================

local function xActOff(layer)
	if not pcall(function() layer:ActivateAction(nil) end) then pcall(function() layer:ActivateAction("") end) end
end

-- the Flipbook always works on the bone layer, even with a layer inside it selected:
-- 'moho' is swapped for a stand-in whose .layer / :Skeleton() are the bone layer's
function T:Wrap(moho)
	self.realMoho = moho
	local ok, sk = pcall(function() return moho:Skeleton() end)
	if ok and sk ~= nil and sk:CountBones() > 0 then
		pcall(function() self.lastBoneUID = tostring(moho.layer:UUID()) end)
		return moho
	end
	local bl = nil
	pcall(function()
		local l = moho.layer
		while l do
			if l:LayerType() == MOHO.LT_BONE and moho:LayerAsBone(l):Skeleton():CountBones() > 0 then bl = l; return end
			l = l:Parent()
		end
	end)
	-- F-2.16 (Doug, 25 Nov): selected layer outside every bone layer: use the file's bone layer
	if bl == nil then bl = self:AnyBoneLayer(moho) end
	if bl == nil then return moho end
	local bskel = nil
	pcall(function() bskel = moho:LayerAsBone(bl):Skeleton() end)
	if bskel == nil then return moho end
	pcall(function() self.lastBoneUID = tostring(bl:UUID()) end)
	local P = {}
	setmetatable(P, { __index = function(_, k)
		if k == "layer" then return bl end
		if k == "Skeleton" then return function() return bskel end end
		if k == "CountBones" then return function() return bskel:CountBones() end end
		local v = moho[k]
		if type(v) == "function" then
			return function(self2, ...) if self2 == P then return v(moho, ...) end; return v(self2, ...) end
		end
		return v
	end })
	return P
end

-- the canvas tool to pass mouse work to: points on a vector layer, bones otherwise
function T:CanvasTool()
	local vec = false
	pcall(function() vec = (self.realMoho.layer:LayerType() == MOHO.LT_VECTOR) end)
	if vec and LM_TransformPoints then return LM_TransformPoints, true end
	return LM_TransformBone, false
end

-- v6.5/v6.9: string channels (layer order, shape order). Doug's probe showed the channel
-- object Moho hands out goes stale once the script moves on (every call then fails), while a
-- freshly fetched one answers everything. So this keeps a way to FETCH the channel, not the
-- channel, and fetches it again for every call.
--   getRaw()  -> the channel as Moho gives it (key calls)
--   getTyped() -> the same channel as text (values); optional
local function strChan(getRaw, getTyped)
	local function fresh(typed)
		local c = nil
		if typed and getTyped then pcall(function() c = getTyped() end) end
		if c == nil then pcall(function() c = getRaw() end) end
		return c
	end
	local valueCalls = { GetValue = true, SetValue = true, GetValueByID = true, SetValueByID = true }
	local function call(k, ...)
		local c = fresh(valueCalls[k])
		if c == nil then error("channel gone") end
		return c[k](c, ...)
	end
	local P = {}
	function P:HasKey(f)
		local ok, r = pcall(call, "HasKey", f)
		if ok then return r end
		local n = call("CountKeys")
		for id = 0, n - 1 do if call("GetKeyWhen", id) == f then return true end end
		return false
	end
	function P:DeleteKey(f)
		local ok = pcall(call, "DeleteKey", f)
		if ok then return end
		local n = call("CountKeys")
		for id = 0, n - 1 do if call("GetKeyWhen", id) == f then call("DeleteKeyByID", id); return end end
	end
	return setmetatable(P, { __index = function(_, k)
		return function(_, ...) return call(k, ...) end
	end })
end

-- v9.6 / HS-11: bone property channels (flip, parent, target, IK, dynamics). Two problems with
-- using the channel object directly: it goes stale like the string channels, and DeleteKey(frame)
-- on these on/off channels did not remove the key at that frame (Doug's flipmitten file: the
-- "before" values read for neighbouring fabs still included the new flip, so the flip got pinned
-- onto later fabs). So: fetch fresh for every call, and find/delete keys by their frame ourselves.
local function boneProp(moho, l, bi, pn)
	local function fresh() return moho:LayerAsBone(l):Skeleton():Bone(bi)[pn] end
	local P = {}
	function P:HasKey(f)
		local c = fresh()
		for id = 0, c:CountKeys() - 1 do if c:GetKeyWhen(id) == f then return true end end
		return false
	end
	function P:DeleteKey(f)
		local c = fresh()
		for id = c:CountKeys() - 1, 0, -1 do
			if c:GetKeyWhen(id) == f then
				if c.DeleteKeyByID then c:DeleteKeyByID(id) else c:DeleteKey(f) end
				return
			end
		end
	end
	return setmetatable(P, { __index = function(_, k)
		return function(_, ...) local c = fresh(); return c[k](c, ...) end
	end })
end

-- v6.1: a vector layer's animated shape order (Moho 11+: Mesh:AnimatedShapeOrder()).
-- The scripting docs don't name its channel, so look for it by name in the layer's channel list.
T.shapeOrderWarned = {}
-- F-2.7: where a vector layer's shape-order and style channels sit in its channel list.
-- Reading the list (GetChannelInfo on every channel) is slow on big characters, so the
-- positions are remembered per layer until its channel / shape / point counts change.
T.chanSpots = {}
local function chanSpots(moho, l)
	local uid, key = "?", ""
	pcall(function() uid = tostring(l:UUID()) end)
	pcall(function()
		local m = moho:LayerAsVector(l):Mesh()
		key = l:CountChannels() .. ":" .. m:CountShapes() .. ":" .. m:CountPoints()
	end)
	local c = T.chanSpots[uid]
	if c and c.key == key then return c end
	c = { key = key, so = nil, style = {} }
	pcall(function()
		local want = { ["fill color"] = "fill", ["line color"] = "line", ["line width"] = "lw", ["curve exposure"] = "exp" }
		local info = MOHO.MohoLayerChannel:new_local()
		for i = 0, l:CountChannels() - 1 do
			l:GetChannelInfo(i, info)
			local nm = ""
			pcall(function() nm = info.name:Buffer() end)
			if nm == "" then pcall(function() nm = tostring(info.name) end) end
			nm = string.lower(nm)
			if c.so == nil and nm:find("shape") and nm:find("order") and info.subChannelCount > 0 then c.so = i end
			local kd = want[nm]
			if kd and not info.selectionBased and info.subChannelCount > 0 then
				table.insert(c.style, { i = i, n = info.subChannelCount, kd = kd })
			end
		end
	end)
	T.chanSpots[uid] = c
	return c
end
local function shapeOrderChannel(moho, l)
	local on = false
	pcall(function() on = moho:LayerAsVector(l):Mesh():AnimatedShapeOrder() end)
	if not on then return nil end
	local found = nil
	pcall(function()
		local spot = chanSpots(moho, l).so
		if spot ~= nil then
			do
				local idx = spot
				local c = strChan(function() return l:Channel(idx, 0, moho.document) end,
				                  function() return moho:ChannelAsAnimString(l:Channel(idx, 0, moho.document)) end)
				-- v6.4: only a channel with the usual key calls is any use (Doug's crash: HasKey missing)
				local usable = false
				pcall(function() usable = (c ~= nil and c.HasKey ~= nil and c.SetValue ~= nil and c.DeleteKey ~= nil) end)
				if usable then found = c end
			end
		end
	end)
	if found == nil then
		local nm = "?"
		pcall(function() nm = l:Name() end)
		if not T.shapeOrderWarned[nm] then
			T.shapeOrderWarned[nm] = true
			-- printed (opens Moho's Lua console) rather than an alert box, which could pop up mid-redraw
			print("Moho Flipbook: can't reach the shape order on layer '" .. nm .. "'. Animated shape order is on, but no script-readable shape-order channel was found. Fages still hold everything else.")
		end
	end
	return found
end

-- channels of one layer that a fab can hold (stable ids for saved poses)
local function layerUID(l)
	local id = nil
	pcall(function() id = l:UUID() end)
	if id == nil then pcall(function() id = l:Name() end) end
	return tostring(id)
end
function T:LayerChans(moho, l, inSwitch, orderOnly)
	local out = {}
	local uid = layerUID(l)
	local lt = -1
	pcall(function() lt = l:LayerType() end)
	-- v6.0: animated layer order of a group / bone layer (only once it's switched on)
	if lt == MOHO.LT_GROUP or lt == MOHO.LT_BONE then
		pcall(function()
			local g = moho:LayerAsGroup(l)
			if g:IsLayerOrderingEnabled() then
				local ordCh = strChan(function() return moho:LayerAsGroup(l):GetLayerOrdering() end, nil)
				table.insert(out, { ch = ordCh, snap = true, kind = "ord", id = uid .. ":o", layer = l, inSwitch = inSwitch })
			end
		end)
	end
	if orderOnly then
		-- HS: the bone layer itself also carries the bones' other animated properties
		-- (flip, parent switch, IK target/lock/global angle, dynamics), pinned like drawing
		if lt == MOHO.LT_BONE then
			pcall(function()
				local skel = moho:LayerAsBone(l):Skeleton()
				local props = { "fFlipH", "fFlipV", "fAnimParent", "fTargetBone", "fIKLock", "fIKGlobalAngle", "fBoneDynamics" }
				for bi = 0, skel:CountBones() - 1 do
					local b = skel:Bone(bi)
					for _, pn in ipairs(props) do
						local ch = nil
						pcall(function() if b[pn] ~= nil then ch = boneProp(moho, l, bi, pn) end end)
						if ch ~= nil then
							table.insert(out, { ch = ch, snap = true, kind = "bone", id = uid .. ":b" .. bi .. ":" .. pn, layer = l, inSwitch = inSwitch })
						end
					end
				end
			end)
		end
		return out, lt
	end
	if not inSwitch then
		pcall(function() if l.fVisibility then table.insert(out, { ch = l.fVisibility, snap = true, kind = "vis", id = uid .. ":v", layer = l, inSwitch = inSwitch }) end end)
	end
	if lt == MOHO.LT_VECTOR then
		local so = shapeOrderChannel(moho, l)
		if so then table.insert(out, { ch = so, snap = true, kind = "sord", id = uid .. ":so", layer = l, inSwitch = inSwitch }) end
		-- HS: drawing style: fill colour, line colour, line width, curve exposure (per shape /
		-- point / curve). Fetched fresh each use, like shape order.
		pcall(function()
			for _, sp in ipairs(chanSpots(moho, l).style) do
				do
					local i, kd = sp.i, sp.kd
					for j = 0, sp.n - 1 do
						local ci, cj = i, j
						local isColour = (kd == "fill" or kd == "line")
						local ch = strChan(function() return l:Channel(ci, cj, moho.document) end,
							function()
								local raw = l:Channel(ci, cj, moho.document)
								if isColour then return moho:ChannelAsAnimColor(raw) end
								return moho:ChannelAsAnimVal(raw)
							end)
						table.insert(out, { ch = ch, snap = true, kind = kd, id = uid .. ":" .. kd .. j, layer = l, inSwitch = inSwitch })
					end
				end
			end
		end)
		pcall(function()
			local mesh = moho:LayerAsVector(l):Mesh()
			for pi = 0, mesh:CountPoints() - 1 do
				table.insert(out, { ch = mesh:Point(pi).fAnimPos, snap = false, kind = "pt", id = uid .. ":p" .. pi, layer = l, inSwitch = inSwitch })
			end
		end)
	elseif lt == MOHO.LT_SWITCH then
		pcall(function() table.insert(out, { ch = moho:LayerAsSwitch(l):SwitchValues(), snap = true, kind = "sw", id = uid .. ":s", layer = l, inSwitch = inSwitch }) end)
	end
	return out, lt
end

-- every layer inside the bone layer: { layer, inSwitch }; v6.0: the bone layer itself comes
-- first (isBone), for its own layer order only
function T:InnerLayers(moho)
	local list = { { layer = moho.layer, inSwitch = false, isBone = true } }
	local function walk(parent, inSwitch)
		local g = nil
		pcall(function() g = moho:LayerAsGroup(parent) end)
		if g == nil then return end
		for i = 0, g:CountLayers() - 1 do
			local l = g:Layer(i)
			table.insert(list, { layer = l, inSwitch = inSwitch })
			local lt = -1
			pcall(function() lt = l:LayerType() end)
			if lt == MOHO.LT_SWITCH then walk(l, true)
			elseif lt == MOHO.LT_GROUP or lt == MOHO.LT_BONE then walk(l, inSwitch) end
		end
	end
	walk(moho.layer, false)
	return list
end

-- every channel inside the bone layer that a fab can hold
function T:Extras(moho)
	-- F-2.6: reuse within one Moho call (cleared on every entry into the tool, see bottom)
	local exKey = layerUID(moho.layer)
	if self._exCache and self._exKey == exKey then return self._exCache end
	local list = {}
	for _, it in ipairs(self:InnerLayers(moho)) do
		local chans = self:LayerChans(moho, it.layer, it.inSwitch, it.isBone)
		for _, e in ipairs(chans) do
			-- v6.4: keep only channels that answer the key calls Flipbook uses
			local ok = false
			pcall(function() ok = (e.ch ~= nil and e.ch.HasKey ~= nil and e.ch.DeleteKey ~= nil and e.ch.CountKeys ~= nil) end)
			if ok then table.insert(list, e) end
		end
	end
	self._exCache = list; self._exKey = exKey
	return list
end

local function animated(ch)
	local n = 0
	pcall(function() n = ch:CountKeys() end)
	if n < 1 then return false end
	if n > 1 then return true end
	local only = 0
	pcall(function() only = ch:GetKeyWhen(0) end)
	return only > 0
end

-- frames a fab occupies: every page start, plus the end of any hold made with a repeat key
function T:FabFrames(moho)
	self:ReadPages(moho)
	local fr = {}
	for _, p in ipairs(self.pages) do
		if not p.ref then
			fr[p.frame] = true
			if p.holdFrame then fr[p.holdFrame] = true end
		end
	end
	return fr
end

-- value the channel would show at each frame in 'want' if the key at f weren't there
local function oldCurve(ch, f, want)
	local out = {}
	local it = MOHO.InterpSetting:new_local()
	ch:GetKeyInterp(f, it)
	local keep = { mode = it.interpMode, v1 = it.val1, v2 = it.val2, tags = it.tags, hold = it.hold }
	local v = copyv(ch:GetValue(f))
	ch:DeleteKey(f)
	for _, g in ipairs(want) do out[g] = copyv(ch:GetValue(g)) end
	ch:SetValue(f, toVec(v))
	local it2 = MOHO.InterpSetting:new_local()
	ch:GetKeyInterp(f, it2)
	if keep.mode ~= nil then it2.interpMode = keep.mode end
	if keep.v1 ~= nil then it2.val1 = keep.v1 end
	if keep.v2 ~= nil then it2.val2 = keep.v2 end
	if keep.hold ~= nil then it2.hold = keep.hold end
	it2.tags = keep.tags or 0
	ch:SetKeyInterp(f, it2)
	return out
end

-- which channels this capture mode looks after
function T:PinList(moho, f)
	local out = {}
	if self.pinMode == "changed" then return out end
	for _, e in ipairs(self:Extras(moho)) do
		local ch = e.ch
		local take = false
		if self.pinMode == "all" then
			take = not (e.inSwitch and e.kind == "pt") or animated(ch)
		else
			take = animated(ch)
			if not take and f then pcall(function() take = ch:HasKey(f) end) end
		end
		if take then table.insert(out, e) end
	end
	return out
end

-- make fab f a self-contained page: every looked-after channel gets a key at f (holding what
-- you see) and at every other fab (holding what that fab showed before this change)
function T:PinExtras(moho, f)
	if self.pinMode == "changed" or f == nil or f < 1 then return 0 end
	local fabs = self:FabFrames(moho)
	fabs[f] = true
	local n = 0
	for _, e in ipairs(self:PinList(moho, f)) do
		local ch = e.ch
		pcall(function()
			local want = {}
			for g in pairs(fabs) do if g ~= f and not ch:HasKey(g) then table.insert(want, g) end end
			if ch:HasKey(f) then
				if #want > 0 then
					local old = oldCurve(ch, f, want)
					for _, g in ipairs(want) do ch:SetValue(g, toVec(old[g])); n = n + 1 end
				end
			else
				local vals = {}
				for _, g in ipairs(want) do vals[g] = copyv(ch:GetValue(g)) end
				ch:SetValue(f, toVec(copyv(ch:GetValue(f)))); n = n + 1
				for _, g in ipairs(want) do ch:SetValue(g, toVec(vals[g])); n = n + 1 end
			end
		end)
	end
	if n > 0 then pcall(function() self:PinSavedPoses(moho) end) end
	return n
end

-- v5.2: saved poses are pinned too: any moving part of the drawing that a saved pose
-- didn't record gets its resting shape (frame 0) stored in that pose
function T:PinSavedPoses(moho)
	if self.pinMode == "changed" then return end
	local names = self:SavedPoseNames(moho)
	if #names == 0 then return end
	for _, it in ipairs(self:InnerLayers(moho)) do
		local l = it.layer
		local rest = {}
		local any = false
		for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
			if animated(e.ch) then rest[e.id] = copyv(e.ch:GetValue(0)); any = true end
		end
		if any then
			for _, nm in ipairs(names) do
				pcall(function() l:ActivateAction("pose: " .. nm) end)
				pcall(function()
					for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
						if rest[e.id] ~= nil and not e.ch:HasKey(1) then e.ch:SetValue(1, toVec(rest[e.id])) end
					end
				end)
				xActOff(l)
			end
		end
	end
end

-- copy the drawing state of fab 'src' onto fab 'dst' (insert, ripple, hold copies)
function T:CopyExtras(moho, src, dst)
	if src == dst then return end
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function()
			local ch = e.ch
			if ch:HasKey(src) or (self.pinMode ~= "changed" and animated(ch)) then
				ch:SetValue(dst, toVec(copyv(ch:GetValue(src))))
			end
		end)
	end
end

-- read / write the drawing state as plain values (for saved poses)
function T:ReadExtras(moho, f)
	local vals = {}
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function() if animated(e.ch) or e.ch:HasKey(f) then vals[e.id] = copyv(e.ch:GetValue(f)) end end)
	end
	return vals
end
function T:WriteExtras(moho, f, vals)
	if not vals then return end
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function() if vals[e.id] ~= nil then e.ch:SetValue(f, toVec(vals[e.id])) end end)
	end
end

-- saved poses keep the drawing state in a same-named action on each inner layer
function T:SaveExtrasPose(moho, name, vals)
	for _, it in ipairs(self:InnerLayers(moho)) do
		local l = it.layer
		local mine = {}
		local any = false
		for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do if vals[e.id] ~= nil then any = true end end
		if any then
			pcall(function() l:ActivateAction("pose: " .. name) end)
			pcall(function()
				for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
					if vals[e.id] ~= nil then e.ch:SetValue(1, toVec(vals[e.id])) end
				end
			end)
			xActOff(l)
		end
	end
end
function T:LoadExtrasPose(moho, name)
	local vals = {}
	for _, it in ipairs(self:InnerLayers(moho)) do
		local l = it.layer
		local has = false
		pcall(function()
			for i = 0, l:CountActions() - 1 do if l:ActionName(i) == "pose: " .. name then has = true end end
		end)
		if has then
			pcall(function() l:ActivateAction("pose: " .. name) end)
			pcall(function()
				for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
					if e.ch:HasKey(1) then vals[e.id] = copyv(e.ch:GetValue(1)) end
				end
			end)
			xActOff(l)
		end
	end
	return vals
end

-- shift / delete extras keys along with the bones
function T:ShiftExtras(moho, test, delta, shiftFn)
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function() if e.ch:CountKeys() > 0 then shiftFn(e.ch, test, delta) end end)
	end
end
function T:DeleteExtrasAt(moho, f)
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function() if f > 0 and e.ch:HasKey(f) then e.ch:DeleteKey(f) end end)
	end
end

-- write a complete pose at frame f; src = frame to copy from (nil = pose on screen)
function T:WritePose(moho, f, src, tag, given)
	local skel = moho:Skeleton()
	if skel == nil then return end
	local saved = given
	if saved == nil then
		saved = {}
		for i = 0, skel:CountBones() - 1 do
			saved[i] = {}
			for c, ch in ipairs(channels(skel:Bone(i))) do saved[i][c] = copyv(ch:GetValue(src or f)) end
		end
	end
	for i = 0, skel:CountBones() - 1 do
		for c, ch in ipairs(channels(skel:Bone(i))) do
			pcall(function()
				local v = saved[i] and saved[i][c]
				if v == nil then return end
				if c == 1 then local ref = prevKeyValue(ch, f); if ref ~= nil then v = shortWay(v, ref) end end
				ch:SetValue(f, toVec(v))
				setTag(ch, f, tag)
				if self.rough then setMode(ch, f, MOHO.INTERP_STEP) end
			end)
		end
	end
end

-- remove plain hold copies strictly inside (from, to); returns nothing
function T:ClearHoldKeys(moho, pageFrame, to)
	local skel = moho:Skeleton()
	for i = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(i))) do
			pcall(function()
				local ref = copyv(ch:GetValue(pageFrame))
				for _, f in ipairs(keyFrames(ch)) do
					if f > pageFrame and f < to and getTag(ch, f) == PLAIN and same(copyv(ch:GetValue(f)), ref) then
						ch:DeleteKey(f)
					end
				end
			end)
		end
	end
end

-- set page i's hold to h frames (0 = no hold); keeps it inside the page's span
function T:SetHold(moho, i, h)
	local p = self.pages[i]
	if p == nil then return end
	h = math.max(0, math.min(h, p.span - 1))
	local nextF = p.frame + p.span
	self:ClearHoldKeys(moho, p.frame, nextF)
	-- remove the old registered hold key (even if stale) and unregister it
	if p.holdFrame then
		local reg = self:HoldFrames(moho)
		if reg[p.holdFrame] then
			local sk = moho:Skeleton()
			for b = 0, sk:CountBones() - 1 do
				for _, ch in ipairs(channels(sk:Bone(b))) do
					pcall(function() if ch:HasKey(p.holdFrame) and getTag(ch, p.holdFrame) == PLAIN then ch:DeleteKey(p.holdFrame) end end)
				end
			end
			reg[p.holdFrame] = nil; self:SaveHoldFrames(moho, reg)
		end
	end
	local skel0 = moho:Skeleton()
	if self.holdMode == "native" then
		local worked = false
		for b = 0, skel0:CountBones() - 1 do
			for _, ch in ipairs(channels(skel0:Bone(b))) do
				pcall(function() if ch:HasKey(p.frame) and setHold(ch, p.frame, h) then worked = true end end)
			end
		end
		for _, e in ipairs(self:Extras(moho)) do       -- v5.0: drawing keys hold too
			pcall(function() if e.ch:HasKey(p.frame) then setHold(e.ch, p.frame, h) end end)
		end
		if worked or h == 0 then return end
		-- this Moho doesn't let scripts set hold frames: fall back to a repeat key
		self.holdMode = "keys"
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Hold frames aren't available to scripts in this Moho.", "Using a repeat key for holds instead.", nil, "OK", nil, nil)
	else
		for b = 0, skel0:CountBones() - 1 do
			for _, ch in ipairs(channels(skel0:Bone(b))) do
				pcall(function() if ch:HasKey(p.frame) then setHold(ch, p.frame, 0) end end)
			end
		end
	end
	if h > 0 then
		local skel = moho:Skeleton()
		local reg = self:HoldFrames(moho); reg[p.frame + h] = true; self:SaveHoldFrames(moho, reg)
		for b = 0, skel:CountBones() - 1 do
			for _, ch in ipairs(channels(skel:Bone(b))) do
				pcall(function()
					ch:SetValue(p.frame + h, toVec(copyv(ch:GetValue(p.frame))))
					setTag(ch, p.frame + h, PLAIN)
					if self.rough then setMode(ch, p.frame + h, MOHO.INTERP_STEP) end
				end)
			end
		end
	end
end

-- rewrite an Extra-key hold so it matches the page's CURRENT pose
function T:RefreshHoldCopy(moho, f, h)
	if h <= 0 then return end
	local reg = self:HoldFrames(moho); reg[f + h] = true; self:SaveHoldFrames(moho, reg)
	local skel = moho:Skeleton()
	for b = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(b))) do
			pcall(function()
				ch:SetValue(f + h, toVec(copyv(ch:GetValue(f))))
				setTag(ch, f + h, PLAIN)
				if self.rough then setMode(ch, f + h, MOHO.INTERP_STEP) end
			end)
		end
	end
	self:CopyExtras(moho, f, f + h)   -- v5.0: the drawing holds too
end

function T:AddDefaultHold(moho, f)
	if not self.holdOn or self.holdDefault <= 0 then return end
	self:ReadPages(moho)
	local i = self:IndexOfFrame(f)
	if i then self:SetHold(moho, i, self.holdDefault) end
end

function T:Snapshot(moho, stay)
	local f = moho.frame
	if f < 1 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Go to frame 1 or later to take a snapshot.", "Frame 0 is the rig's rest pose.", nil, "OK", nil, nil)
		return
	end
	-- re-snapping an existing page keeps its hold, updated to the new pose
	self:ReadPages(moho)
	local i0 = self:IndexOfFrame(f)
	local old = i0 and self.pages[i0] or nil
	if old and old.ref then old = nil end
	-- v9.7 / HS-12: only a real fab (keys Flipbook coloured as key or breakdown) counts as
	-- "existing". Posing on a new frame makes Moho key the bones itself; that is not a fab yet.
	if old and not (old.star or old.breakdown) then old = nil end
	-- HS-5: the camera on an existing fab asks first, and says what it did
	local what = nil
	-- HS-6: a named fab with copies skips this box: the ripple box (Just this one / Ripple...)
	-- comes up instead, so there is only one question
	local hasCopies = false
	if old and old.name then
		for _, p in ipairs(self.pages) do if p.name == old.name and p.frame ~= f and not p.ref then hasCopies = true end end
	end
	if old and not hasCopies then
		what = old.name and ("'" .. old.name .. "'") or ("at frame " .. string.format("%d", f))
		local r = LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Update the fage " .. what .. " to the pose you see now?",
			"Its old pose will be replaced (Ctrl+Z undoes it).", nil, "Update", "Cancel", nil)
		if r ~= 0 then return false end
	end
	-- F-2: the picture is what is on screen right now, taken before anything is keyed or moved
	local shot = nil
	pcall(function() shot = self:GrabShot(moho) end)
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:WritePose(moho, f, nil, self.snapType == "breakdown" and BLUE or RED)
	self:PinExtras(moho, f)          -- v5.0: the drawing state belongs to this fab
	pcall(function() self:StoreShot(moho, f, shot); self:SavePics(moho) end)
	if old and old.hold > 0 then
		if old.native == 0 then self:RefreshHoldCopy(moho, f, old.hold) end
	else
		self:AddDefaultHold(moho, f)
	end
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	moho.document:SetDirty()
	if what then
		self.note = "FAGE " .. what:upper() .. " UPDATED"; self.noteFrame = moho.frame
	elseif not stay and self.jump ~= false then moho:SetCurFrame(f + math.max(1, self.step)) end
	self:ReadPages(moho)
	moho:UpdateUI()
	return true
end

-- ===== saved poses (survive deleting / moving / editing fabs) =====
local PFX = "pose: "
local function actOn(layer, name) pcall(function() layer:ActivateAction(name) end) end
local function actOff(layer)
	if not pcall(function() layer:ActivateAction(nil) end) then pcall(function() layer:ActivateAction("") end) end
end

function T:SavedPoseNames(moho)
	local list = {}
	pcall(function()
		local bl = moho.layer
		for i = 0, bl:CountActions() - 1 do
			local n = bl:ActionName(i)
			if n and n:sub(1, #PFX) == PFX then table.insert(list, n:sub(#PFX + 1)) end
		end
	end)
	table.sort(list, function(a, b) return a:lower() < b:lower() end)
	return list
end

function T:HasSavedPose(moho, name)
	for _, n in ipairs(self:SavedPoseNames(moho)) do if n == name then return true end end
	return false
end

-- store the pose at mainline frame f as action "pose: name" (key at action frame 1)
function T:SavePose(moho, name, f)
	local skel = moho:Skeleton()
	if skel == nil or name == "" then return false end
	local vals = {}
	for i = 0, skel:CountBones() - 1 do
		vals[i] = {}
		for c, ch in ipairs(channels(skel:Bone(i))) do vals[i][c] = copyv(ch:GetValue(f)) end
	end
	local cur = moho.frame
	local bl = moho.layer
	local xv = {}
	pcall(function() xv = self:ReadExtras(moho, f) end)   -- v5.0
	local ok = pcall(function()
		actOn(bl, PFX .. name)
		for i = 0, skel:CountBones() - 1 do
			for c, ch in ipairs(channels(skel:Bone(i))) do ch:SetValue(1, toVec(vals[i][c])) end
		end
	end)
	actOff(bl)
	pcall(function() self:SaveExtrasPose(moho, name, xv) end)
	pcall(function() moho:SetCurFrame(cur) end)
	if ok then pcall(function() self:Unhide(moho, "p", name) end) end   -- 3 Dec: saved again = shown again
	return ok
end

-- read a saved pose: vals[bone][channel]
function T:LoadPose(moho, name)
	local skel = moho:Skeleton()
	local vals = {}
	local cur = moho.frame
	local bl = moho.layer
	local ok = pcall(function()
		actOn(bl, PFX .. name)
		for i = 0, skel:CountBones() - 1 do
			vals[i] = {}
			for c, ch in ipairs(channels(skel:Bone(i))) do
				if ch:CountKeys() > 0 then vals[i][c] = copyv(ch:GetValue(1)) end
			end
		end
	end)
	actOff(bl)
	pcall(function() vals.extras = self:LoadExtrasPose(moho, name) end)   -- v5.0
	pcall(function() moho:SetCurFrame(cur) end)
	return ok and vals or nil
end

function T:ForgetPose(moho, name)
	local bl = moho.layer
	for _, it in ipairs(self:InnerLayers(moho)) do if not it.isBone then pcall(function() it.layer:DeleteAction(PFX .. name) end) end end
	local ok = pcall(function() bl:DeleteAction(PFX .. name) end)
	if not ok then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Couldn't remove the saved pose from a script.",
			"Delete the action '" .. PFX .. name .. "' in Moho's Actions window instead.", nil, "OK", nil, nil)
	end
end

-- ===== riffles: a run of fabs saved as a Moho action =====
local RFX = "riffle: "
function T:HasAction(moho, name)
	local found = false
	pcall(function()
		local bl = moho.layer
		for i = 0, bl:CountActions() - 1 do if bl:ActionName(i) == name then found = true end end
	end)
	return found
end

-- the selected fages for a riffle, sorted; nil (after a message) unless there are two or more
-- next to each other. 28 Nov (Doug): one fage made a riffle of one. 3 Dec (Doug): checked before
-- the name box opens, so you aren't asked for a name first.
function T:RiffleFrames(moho)
	self:ReadPages(moho)
	local frames = {}
	for f in pairs(self.sel) do table.insert(frames, f) end
	if #frames == 0 then
		local idx, exact = self:CurrentIndex(moho.frame)
		if exact then frames = { self.pages[idx].frame } end
	end
	table.sort(frames)
	local together = #frames >= 2
	if together then
		local prev = nil
		for _, f in ipairs(frames) do
			local i = self:IndexOfFrame(f)
			if not i or (prev and i ~= prev + 1) then together = false; break end
			prev = i
		end
	end
	if not together then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "A riffle needs two or more fages next to each other.",
			"Select them (click the first, Shift-click the last), then make the riffle again.", nil, "OK", nil, nil)
		return nil
	end
	return frames
end

-- copy every bone key from the first selected fab to the end of the last
-- selected fab's hold into action "riffle: name" (first fab -> action frame 1)
function T:MakeRiffle(moho, name)
	name = clean(name)
	if name == "" then return end
	local frames = self:RiffleFrames(moho)
	if not frames then return false end
	local first = frames[1]
	local lastP = self.pages[self:IndexOfFrame(frames[#frames])]
	local last = frames[#frames] + ((lastP and lastP.hold) or 0)
	local full = RFX .. name
	self.lenCache[name] = nil
	if self:HasAction(moho, full) and not self.skipReplaceAsk then
		if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "A riffle called '" .. name .. "' already exists.",
			"Replace it with the selected fages?", nil, "Replace", "Keep old", nil) ~= 0 then return false end
	end
	local skel = moho:Skeleton()
	-- read the mainline keys
	local data = {}
	for i = 0, skel:CountBones() - 1 do
		data[i] = {}
		for c, ch in ipairs(channels(skel:Bone(i))) do
			local keys = {}
			pcall(function()
				if not ch:HasKey(first) then
					table.insert(keys, { f = first, v = copyv(ch:GetValue(first)) })
				end
				for _, f in ipairs(keyFrames(ch)) do
					if f >= first and f <= last then
						local it = MOHO.InterpSetting:new_local()
						local okI = pcall(function() ch:GetKeyInterp(f, it) end)
						table.insert(keys, { f = f, v = copyv(ch:GetValue(f)), it = okI and it or nil })
					end
				end
			end)
			data[i][c] = keys
		end
	end
	local cur = moho.frame
	local bl = moho.layer
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	if self:HasAction(moho, full) then pcall(function() bl:DeleteAction(full) end) end
	local ok, err = pcall(function()
		actOn(bl, full)
		for i = 0, skel:CountBones() - 1 do
			for c, ch in ipairs(channels(skel:Bone(i))) do
				for _, k in ipairs(data[i][c]) do
					local af = k.f - first + 1
					pcall(function()
						ch:SetValue(af, toVec(k.v))
						if k.it then
							local t = k.it.tags
							if t == GREEN then k.it.tags = ORANGE elseif t == TURQ then k.it.tags = BLUE end
							ch:SetKeyInterp(af, k.it)
						end
					end)
				end
			end
		end
	end)
	actOff(bl)
	if ok then pcall(function() self:SaveRiffleExtras(moho, full, first, last) end) end   -- v5.9
	pcall(function() moho:SetCurFrame(cur) end)
	moho.document:SetDirty()
	if ok then
		-- the source fabs ARE this riffle now: wrap them in its cartouche (v3.17)
		pcall(function()
			self.lenCache[full] = nil
			local len = self:RiffleLength(moho, full)
			if len < 1 then len = last - first + 1 end
			local stop = first + len - 1
			local keep = {}
			for _, r in ipairs(self:CopyRiffles(moho)) do
				local rStop = r.frame + r.len - 1
				if rStop < first or r.frame > stop then table.insert(keep, r) end
			end
			table.insert(keep, { frame = first, len = len, name = name })
			table.sort(keep, function(a, b) return a.frame < b.frame end)
			self:SaveCopyRiffles(moho, keep)
		end)
		self.note = "RIFFLE '" .. name:upper() .. "' SAVED: " .. #frames .. " FAGE" .. (#frames > 1 and "S" or "") ..
			", " .. string.format("%d", last - first + 1) .. " FRAMES  (ACTIONS WINDOW)"
		self.noteFrame = cur
		pcall(function() self:Unhide(moho, "r", name) end)   -- 3 Dec: made again = shown again
	else
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Couldn't make the riffle.", tostring(err), nil, "OK", nil, nil)
	end
	return ok
end

-- frames a riffle/action plays for (its last key; cached). Read without
-- switching actions: channel:ActionByName -> moho:ChannelAsAnim*
T.lenCache = {}
function T:RiffleLength(moho, name)
	if name == nil or name == "?" then return 1 end
	if self.lenCache[name] then return self.lenCache[name] end
	local best = 0
	local skel = moho:Skeleton()
	pcall(function()
		for i = 0, skel:CountBones() - 1 do
			local b = skel:Bone(i)
			for c, ch in ipairs(channels(b)) do
				pcall(function()
					local a = ch:ActionByName(name)
					if a == nil then return end
					local ac = (c == 2) and moho:ChannelAsAnimVec2(a) or moho:ChannelAsAnimVal(a)
					if ac == nil then ac = a end
					local n = ac:CountKeys()
					if n > 0 then
						local w = ac:GetKeyWhen(n - 1)
						pcall(function() local it = MOHO.InterpSetting:new_local(); ac:GetKeyInterp(w, it); w = w + (it.hold or 0) end)
						if w > best then best = w end
					end
				end)
			end
		end
	end)
	best = math.max(1, math.floor(best + 0.5))
	self.lenCache[name] = best
	return best
end

function T:RiffleNames(moho)
	local list = {}
	pcall(function()
		local bl = moho.layer
		for i = 0, bl:CountActions() - 1 do
			local n = bl:ActionName(i)
			if n and n:sub(1, #RFX) == RFX then table.insert(list, n:sub(#RFX + 1)) end
		end
	end)
	table.sort(list, function(a, b) return a:lower() < b:lower() end)
	return list
end

-- every key of the riffle: data[bone][channel] = { {af, v, it}, ... }, plus its length
function T:ReadRiffle(moho, name)
	local skel = moho:Skeleton()
	local data, len = {}, 1
	local cur = moho.frame
	local bl = moho.layer
	local ok = pcall(function()
		actOn(bl, RFX .. name)
		for i = 0, skel:CountBones() - 1 do
			data[i] = {}
			for c, ch in ipairs(channels(skel:Bone(i))) do
				local keys = { { af = 1, v = copyv(ch:GetValue(1)) } }
				for _, f in ipairs(keyFrames(ch)) do
					if f >= 1 then
						local it = MOHO.InterpSetting:new_local()
						local okI = pcall(function() ch:GetKeyInterp(f, it) end)
						local k = { af = f, v = copyv(ch:GetValue(f)), it = okI and it or nil }
						if f == 1 then keys[1] = k else table.insert(keys, k) end
						local e = f + ((okI and it.hold) or 0)
						if e > len then len = e end
					end
				end
				data[i][c] = keys
			end
		end
	end)
	actOff(bl)
	pcall(function() moho:SetCurFrame(cur) end)
	if ok then self.lenCache[name] = len end
	return ok and data or nil, len
end

-- remove every bone key in [a, b] (and Flipbook hold registrations there)
function T:ClearRange(moho, a, b)
	local skel = moho:Skeleton()
	for i = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(i))) do
			pcall(function()
				for _, f in ipairs(keyFrames(ch)) do if f >= a and f <= b then ch:DeleteKey(f) end end
			end)
		end
	end
	local reg, changed = self:HoldFrames(moho), false
	for f in pairs(reg) do if f >= a and f <= b then reg[f] = nil; changed = true end end
	if changed then self:SaveHoldFrames(moho, reg) end
	local copies, keep = self:CopyRiffles(moho), {}
	for _, c in ipairs(copies) do if c.frame < a or c.frame > b then table.insert(keep, c) end end
	self:SaveCopyRiffles(moho, keep)
end

-- ask before covering fabs / references in [a, b]; true = go ahead
function T:OkToCover(moho, a, b, what)
	self:ReadPages(moho)
	local hit = {}
	for _, p in ipairs(self.pages) do if p.frame >= a and p.frame <= b then table.insert(hit, string.format("%d", p.frame)) end end
	if #hit == 0 then return true end
	return LM.GUI.Alert(LM.GUI.ALERT_QUESTION,
		what .. " covers frames " .. string.format("%d", a) .. "-" .. string.format("%d", b) .. ", where there " .. (#hit == 1 and "is a fage" or "are fages") .. " (frame " .. table.concat(hit, ", ") .. ").",
		"Replace them? (Undo brings them back.)", nil, "Replace", "Cancel", nil) == 0
end

-- ===== v5.9 riffles carry the drawing too (visibility, points, switches) =====
-- each inner layer gets its own "riffle: name" action holding its keys
local function keyList(ch)
	local out = {}
	pcall(function() for id = 0, ch:CountKeys() - 1 do out[#out + 1] = ch:GetKeyWhen(id) end end)
	return out
end
local function readInterp(ch, f)
	local it = MOHO.InterpSetting:new_local()
	if pcall(function() ch:GetKeyInterp(f, it) end) then return it end
	return nil
end
function T:SaveRiffleExtras(moho, full, first, last)
	local n = 0
	for _, it in ipairs(self:InnerLayers(moho)) do
		local l = it.layer
		local data, any = {}, false
		for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
			local keys = {}
			pcall(function()
				local inRange = false
				for _, f in ipairs(keyList(e.ch)) do if f >= first and f <= last then inRange = true end end
				-- v6.3: layer visibility, switch, layer order and shape order are always recorded
				-- (cheap, and the state they have now is the state the riffle must keep);
				-- points only when they move
				local always = (e.kind == "vis" or e.kind == "sw" or e.kind == "ord" or e.kind == "sord")
				if not inRange and not animated(e.ch) and not always then return end
				if not e.ch:HasKey(first) then keys[#keys + 1] = { f = first, v = copyv(e.ch:GetValue(first)) } end
				for _, f in ipairs(keyList(e.ch)) do
					if f >= first and f <= last then keys[#keys + 1] = { f = f, v = copyv(e.ch:GetValue(f)), it = readInterp(e.ch, f) } end
				end
			end)
			if #keys > 0 then data[e.id] = keys; any = true end
		end
		if not it.isBone then pcall(function() l:DeleteAction(full) end) end   -- the bones' own riffle lives there
		if any then
			pcall(function() l:ActivateAction(full) end)
			pcall(function()
				for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
					for _, k in ipairs(data[e.id] or {}) do
						local af = k.f - first + 1
						pcall(function()
							e.ch:SetValue(af, toVec(k.v))
							if k.it then e.ch:SetKeyInterp(af, k.it) end
						end)
						n = n + 1
					end
				end
			end)
			xActOff(l)
		end
	end
	return n
end

-- ex[id] = { {af, v, it}, ... }; also returns the last frame used
function T:ReadRiffleExtras(moho, full)
	local ex, len = {}, 0
	for _, it in ipairs(self:InnerLayers(moho)) do
		local l = it.layer
		local has = false
		pcall(function() for i = 0, l:CountActions() - 1 do if l:ActionName(i) == full then has = true end end end)
		if has then
			pcall(function() l:ActivateAction(full) end)
			pcall(function()
				for _, e in ipairs(self:LayerChans(moho, l, it.inSwitch, it.isBone)) do
					local keys = {}
					for _, f in ipairs(keyList(e.ch)) do
						if f >= 1 then
							local ip = readInterp(e.ch, f)
							keys[#keys + 1] = { af = f, v = copyv(e.ch:GetValue(f)), it = ip }
							local stop = f + ((ip and ip.hold) or 0)
							if stop > len then len = stop end
						end
					end
					if #keys > 0 then ex[e.id] = keys end
				end
			end)
			xActOff(l)
		end
	end
	return ex, len
end

function T:PasteRiffleExtras(moho, ex, f, stop, onlyGiven)
	ex = ex or {}
	for _, e in ipairs(self:Extras(moho)) do
		local keys = ex[e.id]
		-- v6.3: a part the riffle didn't record (it wasn't animated when the riffle was made)
		-- gets its frame-0 state for the length of the copy, instead of whatever is there now
		if not keys and not onlyGiven and animated(e.ch) then
			pcall(function() keys = { { af = 1, v = copyv(e.ch:GetValue(0)) } } end)
		end
		if keys then
			pcall(function()
				for _, g in ipairs(keyList(e.ch)) do if g >= f and g <= stop then e.ch:DeleteKey(g) end end
				-- keep the drawing as it was just after the pasted run
				if not e.ch:HasKey(stop + 1) and animated(e.ch) then e.ch:SetValue(stop + 1, toVec(copyv(e.ch:GetValue(stop + 1)))) end
				for _, k in ipairs(keys) do
					local mf = f + k.af - 1
					e.ch:SetValue(mf, toVec(k.v))
					if k.it then e.ch:SetKeyInterp(mf, k.it) end
				end
			end)
		end
	end
end

-- linked paste: a reference key on every inner channel that has the riffle's action
function T:RefRiffleExtras(moho, full, f, stop)
	local made, worked = 0, 0
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function()
			local ch = e.ch
			local idx = nil
			for a = 0, ch:CountActions() - 1 do if ch:ActionName(a) == full then idx = a end end
			if idx == nil then
				-- v6.3: not in the riffle: hold its frame-0 state for the copy's length
				if animated(ch) then self:PasteRiffleExtras(moho, { [e.id] = { { af = 1, v = copyv(ch:GetValue(0)) } } }, f, stop, true) end
				return
			end
			for _, g in ipairs(keyList(ch)) do if g >= f and g <= stop then ch:DeleteKey(g) end end
			ch:SetValue(f, ch:GetValue(f))
			local it = MOHO.InterpSetting:new_local()
			ch:GetKeyInterp(f, it)
			it.interpMode = POSE_MODE; it.val1 = idx; it.val2 = -1; it.tags = 0
			ch:SetKeyInterp(f, it)
			made = made + 1
			local chk = MOHO.InterpSetting:new_local()
			ch:GetKeyInterp(f, chk)
			if chk.interpMode == POSE_MODE then worked = worked + 1 end
		end)
	end
	return made, worked
end

function T:PasteRiffleCopy(moho, name)
	local f = moho.frame
	if f < 1 then return end
	local data, len = self:ReadRiffle(moho, name)
	if data == nil then return end
	local ex, exLen = self:ReadRiffleExtras(moho, RFX .. name)   -- v5.9
	if exLen > len then len = exLen end
	local stop = f + len - 1
	if not self:OkToCover(moho, f, stop, "Pasting '" .. name .. "'") then return end
	local skel = moho:Skeleton()
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:ClearRange(moho, f, stop)
	for i = 0, skel:CountBones() - 1 do
		for c, ch in ipairs(channels(skel:Bone(i))) do
			for _, k in ipairs(data[i] and data[i][c] or {}) do
				local mf = f + k.af - 1
				pcall(function()
					local v = k.v
					if c == 1 and k.af == 1 then local ref = prevKeyValue(ch, mf); if ref ~= nil then v = shortWay(v, ref) end end
					ch:SetValue(mf, toVec(v))
					if k.it then ch:SetKeyInterp(mf, k.it) end
				end)
			end
		end
	end
	self:PasteRiffleExtras(moho, ex, f, stop)
	pcall(function()   -- HS: drawing keys follow the bone keys on every pasted fab
		self:ReadPages(moho)
		for _, pg in ipairs(self.pages) do
			if pg.frame >= f and pg.frame <= stop then self:ApplyInterpTo(moho, pg.frame) end
		end
	end)
	local copies = self:CopyRiffles(moho)
	table.insert(copies, { frame = f, len = len, name = name })
	self:SaveCopyRiffles(moho, copies)
	moho.document:SetDirty()
	moho:SetCurFrame(f)
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	moho:UpdateUI()
end

function T:PasteRiffleRef(moho, name)
	local f = moho.frame
	if f < 1 then return end
	local full = RFX .. name
	local _, len = self:ReadRiffle(moho, name)
	local stop = f + len - 1
	if not self:OkToCover(moho, f, stop, "Pasting '" .. name .. "' (linked)") then return end
	local skel = moho:Skeleton()
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:ClearRange(moho, f, stop)
	local made, worked = 0, 0
	for i = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(i))) do
			pcall(function()
				local idx = nil
				for a = 0, ch:CountActions() - 1 do if ch:ActionName(a) == full then idx = a end end
				if idx == nil then return end
				ch:SetValue(f, ch:GetValue(f))
				local it = MOHO.InterpSetting:new_local()
				ch:GetKeyInterp(f, it)
				it.interpMode = POSE_MODE; it.val1 = idx; it.val2 = -1; it.tags = 0
				ch:SetKeyInterp(f, it)
				made = made + 1
				local chk = MOHO.InterpSetting:new_local()
				ch:GetKeyInterp(f, chk)
				if chk.interpMode == POSE_MODE then worked = worked + 1 end
			end)
		end
	end
	pcall(function() self:RefRiffleExtras(moho, full, f, stop) end)   -- v5.9
	moho.document:SetDirty()
	moho:SetCurFrame(f)
	self:ReadPages(moho)
	moho:UpdateUI()
	if made == 0 or worked == 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Moho didn't accept the reference from a script.",
			"Undo, then use the Actions window: Mainline active, select '" .. full .. "', Insert Reference.", nil, "OK", nil, nil)
	end
end

function T:PlaceSavedPose(moho, name)
	local f = moho.frame
	if f < 1 then return end
	local vals = self:LoadPose(moho, name)
	if vals == nil then return end
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:WritePose(moho, f, nil, RED, vals)
	pcall(function() self:WriteExtras(moho, f, vals.extras) end)   -- v5.0
	-- v5.1: anything the saved pose didn't record (it hadn't moved yet when the pose was
	-- saved) goes back to its resting shape at frame 0, so nothing leaks in from neighbours
	for _, e in ipairs(self:Extras(moho)) do
		pcall(function()
			if (vals.extras == nil or vals.extras[e.id] == nil) and animated(e.ch) then
				e.ch:SetValue(f, toVec(copyv(e.ch:GetValue(0))))
			end
		end)
	end
	self:PinExtras(moho, f)
	self:AddDefaultHold(moho, f)
	self:SetName(moho, f, name)          -- v4.9: the copy carries the pose's name
	pcall(function() self:ApplyInterpTo(moho, f) end)   -- HS
	moho.document:SetDirty()
	moho:SetCurFrame(f)
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	moho:UpdateUI()
end

-- v4.9: make every other fab with this fab's name match it (and re-save the pose)
function T:UpdateEverywhere(moho, name, f, fromCapture)
	self:ReadPages(moho)
	f = f or moho.frame
	local i0 = self:IndexOfFrame(f)
	if not i0 or self.pages[i0].name ~= name then return end
	local others = {}
	for _, p in ipairs(self.pages) do
		if p.name == name and p.frame ~= f and not p.ref then table.insert(others, p) end
	end
	if #others == 0 then
		-- the only fab of that name: just keep the saved pose in step with it
		if fromCapture then self:SavePose(moho, name, f) end
		return
	end
	-- v4.13: from the camera: Ripple forward (default) / Just this one / Ripple all
	local later, earlier = {}, {}
	for _, p in ipairs(others) do if p.frame > f then table.insert(later, p) else table.insert(earlier, p) end end
	local function frames(t) local l = {}; for _, p in ipairs(t) do table.insert(l, string.format("%d", p.frame)) end; return table.concat(l, ", ") end
	if fromCapture then
		local btns, acts = {}, {}
		if #later > 0 then table.insert(btns, "Ripple forward (" .. #later .. ")"); table.insert(acts, later) end
		table.insert(btns, "Just this one"); table.insert(acts, false)
		if #earlier > 0 then table.insert(btns, "Ripple All Back and Forth (" .. #others .. ")"); table.insert(acts, others) end
		-- v4.15: one line per button, naming the frames it changes
		local lines = {}
		local function withHere(t)
			local l = { string.format("%d", f) }
			for _, p in ipairs(t) do table.insert(l, string.format("%d", p.frame)) end
			table.sort(l, function(a, b) return tonumber(a) < tonumber(b) end)
			return table.concat(l, ", ")
		end
		if #later > 0 then table.insert(lines, "Ripple forward (frames " .. withHere(later) .. ")") end
		if #earlier > 0 then table.insert(lines, "Ripple All Back and Forth (frames " .. withHere(others) .. ")") end
		table.insert(lines, "Ctrl+Z will undo.")
		local info = table.concat(lines, "\n")
		-- F-2.16 (#3): a window instead of a three-button alert, with a rename box
		local r = self:AskCopies(name, btns, lines)
		if not r then return end
		local newName = clean(r.name or "")
		if newName ~= "" and newName ~= name then
			pcall(function() moho.document:PrepUndo(moho.layer) end)
			self:NameFab(moho, f, newName)
			self.note = "RENAMED " .. newName:upper() .. " (COPIES UNCHANGED)"; self.noteFrame = f
			moho:UpdateUI()
			return
		end
		local chosen = acts[r.pick or 1]
		if not chosen then return end
		others = chosen
	else
		if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Update " .. #others .. " other '" .. name .. "' fage(s) to match this one?",
			"Frames " .. frames(others) .. ". Timing, holds and S/B colour stay; only the pose changes. Ctrl+Z undoes it.",
			nil, "Update", "Cancel", nil) ~= 0 then return end
	end
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	for _, p in ipairs(others) do
		self:WritePose(moho, p.frame, f, p.breakdown and BLUE or RED)
		self:CopyExtras(moho, f, p.frame)      -- v5.0
		if p.hold > 0 and p.native == 0 then pcall(function() self:RefreshHoldCopy(moho, p.frame, p.hold) end) end
	end
	self:SavePose(moho, name, f)
	moho.document:SetDirty()
	pcall(function() moho:SetCurFrame(f) end)
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	self.note = string.format("%d '%s' FAGE(S) UPDATED", #others, name:upper())
	self.noteFrame = f
	moho:UpdateUI()
end

function T:CopyPoseHere(moho, srcFrame)
	local f = moho.frame
	if f < 1 or srcFrame == f then return end
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:WritePose(moho, f, srcFrame, RED)
	self:CopyExtras(moho, srcFrame, f)     -- v5.0
	self:PinExtras(moho, f)
	self:AddDefaultHold(moho, f)
	pcall(function()                      -- v4.9: carry the source fab's name
		local nm = (self:ReadNames(moho) or {})[srcFrame]
		if nm then self:SetName(moho, f, nm) end
	end)
	moho.document:SetDirty()
	moho:SetCurFrame(f)
	self:ReadPages(moho)
	moho:UpdateUI()
end

-- F-2.16: Pose Test remembers each key's own interpolation in a small file next to the .moho
-- (<name>_chz_flipbook_posetest.txt), and marks the bone layer while it is on, so "Back to each fage's own
-- interpolation" still works after Moho is closed and the file reopened. Keys are named by
-- bone name, channel and frame. Without the file, keys go back to Smooth (as before).
local PTREG = "aifbpt="
function T:PoseTestPath(moho) return sideFile(moho, "posetest") end
-- 27 Nov (Doug: Pose Test Petril again; the file wasn't saved when Pose Test went on, so the
-- memory file was never written, or was left under the old name after Save As). The originals now
-- also live INSIDE the .moho, in the bone layer's script data (Moho's own storage, Moho 11+), so
-- they travel with the file through Save, Save As and copies. The side file stays as a backup.
local PT_DATA = "CHZ_FlipbookPoseTest"
local function memoLines(txt, into)
	for line in (txt or ""):gmatch("[^\n]+") do
		local id, mode = line:match("^([^#\t][^\t]*)\t(%-?%d+)")
		if id and mode and into[id] == nil then into[id] = tonumber(mode) end
	end
end
function T:ReadPoseTestData(moho)
	pcall(function()
		local sd = moho.layer:ScriptData()
		if sd:HasKey(PT_DATA) then memoLines(sd:GetString(PT_DATA), self.savedInterp) end
	end)
end
function T:ClearPoseTestData(moho)
	pcall(function() moho.layer:ScriptData():Set(PT_DATA, "") end)
	pcall(function() moho.layer:ScriptData():Remove(PT_DATA) end)
end
function T:SavePoseTestMemo(moho)
	-- 27 Nov: check it really went in; Pose Test warns (once) if Moho refused it
	local okD, errD = pcall(function()
		local parts = {}
		for id, mode in pairs(self.savedInterp) do parts[#parts + 1] = id .. "\t" .. tostring(mode) end
		local txt = table.concat(parts, "\n")
		local sd = moho.layer:ScriptData()
		sd:Set(PT_DATA, txt)
		if sd:GetString(PT_DATA) ~= txt then error("the saved text didn't read back") end
	end)
	self.ptDataErr = (not okD) and tostring(errD):gsub("^.*[\\/]", ""):sub(1, 160) or nil
	local fn = self:PoseTestPath(moho)
	if not fn then return end
	pcall(function()
		local fh = io.open(fn, "w")
		if not fh then return end
		fh:write("# Flipbook Pose Test: each key's own interpolation, put back when Pose Test is switched off.\n")
		for id, mode in pairs(self.savedInterp) do fh:write(id, "\t", tostring(mode), "\n") end
		fh:close()
	end)
end
function T:LoadPoseTestMemo(moho)
	local on = readReg(moho, PTREG)[1] == true
	local key, uid = "", ""
	pcall(function() uid = layerUID(moho.layer); key = (moho.document:Path() or "") .. "|" .. uid end)
	if self.ptKey == key then return end
	-- 26 Nov (Doug: Gorilla): the remembered originals belong to ONE file and bone layer. Keys are
	-- named by bone, so leftovers from another file with the same bone names (B1, B2...) could be put
	-- back by mistake. Start clean for a new file or layer; keep them only when the same layer was
	-- just saved under a new name (Save As), so they follow it to the new path.
	local fn = self:PoseTestPath(moho)
	local sameLayerNewPath = (self.ptUID == uid) and (fn == nil or not (function()
		local fh = io.open(fn, "r"); if fh then fh:close(); return true end; return false end)())
	if not sameLayerNewPath then self.savedInterp = {} end
	self.ptKey = key
	self.ptUID = uid
	self.rough = on
	if not on then return end
	self:ReadPoseTestData(moho)   -- 27 Nov: the copy inside the file first
	if not fn then return end
	pcall(function()
		local fh = io.open(fn, "r")
		if not fh then return end
		for line in fh:lines() do
			local id, mode = line:match("^([^#\t][^\t]*)\t(%-?%d+)")
			if id and mode and self.savedInterp[id] == nil then self.savedInterp[id] = tonumber(mode) end
		end
		fh:close()
	end)
end
function T:SetRough(moho, on)
	local skel = moho:Skeleton()
	if skel == nil then return end
	pcall(function() self:LoadPoseTestMemo(moho) end)
	if not on then
		self:ReadPoseTestData(moho)   -- 27 Nov: the copy inside the file
		-- 26 Nov (Doug: Gorilla test, every key came back wrong): always read the memory file again
		-- before switching off, whatever was cached, so a reopened file gets its originals back
		pcall(function()
			local fn = self:PoseTestPath(moho)
			local fh = fn and io.open(fn, "r")
			if fh then
				for line in fh:lines() do
					local id, mode = line:match("^([^#\t][^\t]*)\t(%-?%d+)")
					if id and mode and self.savedInterp[id] == nil then self.savedInterp[id] = tonumber(mode) end
				end
				fh:close()
			end
		end)
	end
	local missing = 0
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	for i = 0, skel:CountBones() - 1 do
		local bname = tostring(i)
		pcall(function() bname = skel:Bone(i):Name() end)
		for c, ch in ipairs(channels(skel:Bone(i))) do
			for _, f in ipairs(keyFrames(ch)) do
				if f > 0 then
					local id = bname .. ":" .. c .. ":" .. f
					pcall(function()
						if on then
							local old = setMode(ch, f, MOHO.INTERP_STEP)
							-- F-2.16 fix: remember every original, Step included (Step keys came back as Smooth)
							if self.savedInterp[id] == nil and old ~= nil then self.savedInterp[id] = old end
						else
							-- 26 Nov (Doug): never guess. With no record of a key's original, leave it as
							-- it is (was: set it to Smooth, which wiped every key's interpolation)
							if self.savedInterp[id] ~= nil then setMode(ch, f, self.savedInterp[id])
							else missing = missing + 1 end
							self.savedInterp[id] = nil
						end
					end)
				end
			end
		end
	end
	self.rough = on
	if not on then self.savedInterp = {} end   -- 26 Nov: nothing left over for the next file
	pcall(function()
		saveReg(moho, PTREG, on and { [1] = true } or {})
		if on then self:SavePoseTestMemo(moho)
		else
			local fn = self:PoseTestPath(moho)
			if fn then os.remove(fn) end
			self:ClearPoseTestData(moho)
		end
	end)
	moho.document:SetDirty()
	moho:SetCurFrame(moho.frame)
	moho:UpdateUI()
	if on and self.ptDataErr then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Pose Test is on, but Flipbook couldn't store the original interpolation inside the file.",
			"Save the file now so the backup file is written beside it. (Details: " .. self.ptDataErr .. ")",
			nil, "OK", nil, nil)
	end
	if not on and missing > 0 then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Pose Test is off, but Flipbook couldn't find the original interpolation of "
			.. missing .. (missing == 1 and " key." or " keys."),
			"Those keys were left as they are (Step). Edit > Undo puts back Pose Test; or set their interpolation by hand.",
			nil, "OK", nil, nil)
	end
end

-- move every key whose frame passes test(f) by delta (all at once: no clobbering)
local function shiftWhere(ch, test, delta)
	local moving = {}
	for _, f in ipairs(keyFrames(ch)) do
		if test(f) then
			local it = MOHO.InterpSetting:new_local()
			ch:GetKeyInterp(f, it)
			table.insert(moving, { f = f, v = copyv(ch:GetValue(f)), mode = it.interpMode, tag = it.tags, v1 = it.val1, v2 = it.val2, hold = it.hold })
		end
	end
	if #moving == 0 then return end
	for _, k in ipairs(moving) do ch:DeleteKey(k.f) end
	for _, k in ipairs(moving) do
		ch:SetValue(k.f + delta, toVec(k.v))
		local it = MOHO.InterpSetting:new_local()
		ch:GetKeyInterp(k.f + delta, it)
		if k.mode ~= nil then it.interpMode = k.mode end
		if k.v1 ~= nil then it.val1 = k.v1 end
		if k.v2 ~= nil then it.val2 = k.v2 end
		if k.hold ~= nil then it.hold = k.hold end
		it.tags = k.tag or 0
		ch:SetKeyInterp(k.f + delta, it)
	end
end

-- shift bone keys AND Flipbook pose names on frames passing test(f)
function T:ShiftFrames(moho, test, delta)
	if delta == 0 then return end
	local skel = moho:Skeleton()
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	for i = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(i))) do pcall(shiftWhere, ch, test, delta) end
	end
	self:ShiftExtras(moho, test, delta, shiftWhere)   -- v5.0: the drawing moves with its fab
	local m = self:Markers(moho)
	if m then
		local isPage = {}
		for _, pg in ipairs(self.pages) do isPage[pg.frame] = true end
		local moved = {}
		for f, s in pairs(self.names or {}) do if test(f) and isPage[f] then moved[f] = s end end
		for f in pairs(moved) do pcall(function() m:DeleteKey(f) end) end
		for f, s in pairs(moved) do pcall(function() m:SetValue(f + delta, s) end) end
		local own, newOwn = self:OwnFrames(moho), {}
		for f in pairs(own) do newOwn[(moved[f] and (f + delta)) or f] = true end
		self:SaveOwnFrames(moho, newOwn)
	end
	-- registered hold keys move with their pages
	local hreg, newH = self:HoldFrames(moho), {}
	for f in pairs(hreg) do newH[test(f) and (f + delta) or f] = true end
	self:SaveHoldFrames(moho, newH)
	-- pasted copies follow their first fab
	local cps = self:CopyRiffles(moho)
	if #cps > 0 then
		for _, c in ipairs(cps) do if test(c.frame) then c.frame = c.frame + delta end end
		self:SaveCopyRiffles(moho, cps)
	end
	-- selection follows the moved pages
	local newSel = {}
	for f in pairs(self.sel) do newSel[test(f) and (f + delta) or f] = true end
	self.sel = newSel
	moho.document:SetDirty()
end

-- ripple: page i and everything after it slide by delta
function T:Ripple(moho, i, delta)
	local p = self.pages[i]
	if p == nil then return end
	self:ShiftFrames(moho, function(f) return f >= p.frame end, delta)
	moho:SetCurFrame(p.frame + delta)
	self:ReadPages(moho)
	moho:UpdateUI()
end

-- move the selected pages (each with its hold) by delta; nothing else moves
function T:MoveSelected(moho, delta)
	local ranges = {}
	for _, p in ipairs(self.pages) do
		if self.sel[p.frame] then table.insert(ranges, { p.frame, p.frame + p.hold }) end
	end
	local function inSel(f) for _, r in ipairs(ranges) do if f >= r[1] and f <= r[2] then return true end end return false end
	self:ShiftFrames(moho, inSel, delta)
	moho:SetCurFrame(moho.frame + 0)
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	moho:UpdateUI()
end

-- how far the selection may move without touching unselected pages
-- frames a page occupies after its start: its hold, or a reference's length
local function extent(p) if p.ref then return math.max(0, (p.len or 1) - 1) end return p.hold end
T.extent = extent
function T:MoveLimits()
	local lo, hi = -math.huge, math.huge
	for i, p in ipairs(self.pages) do
		if self.sel[p.frame] then
			local prev = self.pages[i - 1]
			if prev == nil then lo = math.max(lo, 1 - p.frame)
			elseif not self.sel[prev.frame] then lo = math.max(lo, (prev.frame + extent(prev) + 1) - p.frame) end
			local nxt = self.pages[i + 1]
			if nxt and not self.sel[nxt.frame] then hi = math.min(hi, (nxt.frame - 1) - (p.frame + extent(p))) end
		end
	end
	return lo, hi
end

-- v4.6 Insert fab: after the fab you're on, push every later fab along by the step
-- and put a new fab in the gap, starting as a copy of the fab you're on (to redraw).
-- v5.4 Insert pause: the fab you're on stays still for 'pauseLen' more frames; everything
-- after it (bones and the drawing inside the bone layer) moves along to make the time
-- F-2.16: seconds shown short: 0.25, 0.5, 1, 1.5
local function secsText(v)
	local str = string.format("%.2f", v or 0):gsub("0+$", ""):gsub("%.$", "")
	return str
end
-- F-2.16: the pause length in frames. Counting in seconds, it is worked out from the
-- animation's frame rate each time (at least 1 frame).
function T:PauseFrames(moho)
	if self.pauseUnits == "seconds" then
		local fps = 24
		pcall(function() fps = moho.document:Fps() end)
		if not fps or fps <= 0 then fps = 24 end
		return math.max(1, math.floor((self.pauseSecs or 0.25) * fps + 0.5))
	end
	return math.max(1, self.pauseLen or 6)
end
function T:InsertPause(moho, len)
	self:ReadPages(moho)
	if #self.pages == 0 then return end
	local idx = self:CurrentIndex(moho.frame)
	if idx < 1 then idx = 1 end
	local p = self.pages[idx]
	if p.ref then return end
	local P = math.max(1, len or self:PauseFrames(moho))
	local f, h = p.frame, p.hold or 0
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:ShiftFrames(moho, function(g) return g > f end, P)
	self:ReadPages(moho)
	local i = self:IndexOfFrame(f)
	if i then self:SetHold(moho, i, h + P) end
	moho.document:SetDirty()
	pcall(function() moho:SetCurFrame(f) end)
	self:ReadPages(moho)
	if self.pauseUnits == "seconds" and not len then
		self.note = "PAUSE OF " .. secsText(self.pauseSecs) .. " S (" .. string.format("%d", P) .. (P == 1 and " FRAME" or " FRAMES") .. ") ADDED"
	else
		self.note = "PAUSE OF " .. string.format("%d", P) .. " ADDED"
	end
	self.noteFrame = f
	moho:UpdateUI()
end

function T:InsertFab(moho)
	self:ReadPages(moho)
	if #self.pages == 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "No fages yet.", "Pose your art, then click the camera.", nil, "OK", nil, nil)
		return
	end
	local idx = self:CurrentIndex(moho.frame)
	if idx < 1 then idx = 1 end
	local base = self.pages[idx]
	if base.ref then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Go to a fage, not a reference.", "Duplicate and Insert copies the fage you're on and moves later fages along to make room.", nil, "OK", nil, nil)
		return
	end
	local S = math.max(1, self.step or 1)
	local nxt = self.pages[idx + 1]
	local N
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	if nxt then
		N = nxt.frame
		self:ShiftFrames(moho, function(f) return f >= N end, S)
		self:ReadPages(moho)
	else
		N = base.frame + math.max(S, base.hold + 1)
	end
	local ok, err = pcall(function()
		self:WritePose(moho, N, base.frame, self.snapType == "breakdown" and BLUE or RED)
		self:CopyExtras(moho, base.frame, N)   -- v5.0
		self:PinExtras(moho, N)
		self:AddDefaultHold(moho, N)
		self.sel = {}
		moho.document:SetDirty()
		moho:SetCurFrame(N)
		self:ReadPages(moho)
		self:ApplySelColours(moho)
	end)
	if not ok then
		-- v4.7: say what went wrong instead of stopping silently
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Duplicate and Insert hit a problem after making room.", tostring(err), nil, "OK", nil, nil)
	end
	pcall(function() moho:SetCurFrame(N) end)
	if self.askName then
		self:AskNameFor(moho, N)
		pcall(function() moho:SetCurFrame(N) end)
	end
	moho:UpdateUI()
end

function T:DeletePage(moho)
	self:ReadPages(moho)
	local list = {}
	for f in pairs(self.sel) do table.insert(list, f) end
	local idx, exact = self:CurrentIndex(moho.frame)
	if exact and not self.sel[moho.frame] then list = { moho.frame } end
	if #list == 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Go to a fage first.", "Click its tile, then the red X.", nil, "OK", nil, nil)
		return
	end
	local cur = moho.frame
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	for _, f in ipairs(list) do
		local i = self:IndexOfFrame(f)
		if i then self:DeleteOne(moho, self.pages[i]) end
	end
	self.sel = {}
	moho.document:SetDirty()
	moho:SetCurFrame(cur)
	self:ReadPages(moho)
	moho:UpdateUI()
end

function T:DeleteOne(moho, p)
	local f = p.frame
	local skel = moho:Skeleton()
	if p.ref then
		for i = 0, skel:CountBones() - 1 do
			for _, ch in ipairs(channels(skel:Bone(i))) do pcall(function() if ch:HasKey(f) then ch:DeleteKey(f) end end) end
		end
		return
	end
	self:ClearHoldKeys(moho, f, f + p.span)
	if p.holdFrame then
		local reg = self:HoldFrames(moho)
		if reg[p.holdFrame] then
			for i = 0, skel:CountBones() - 1 do
				for _, ch in ipairs(channels(skel:Bone(i))) do
					pcall(function() if ch:HasKey(p.holdFrame) and getTag(ch, p.holdFrame) == PLAIN then ch:DeleteKey(p.holdFrame) end end)
				end
			end
			reg[p.holdFrame] = nil; self:SaveHoldFrames(moho, reg)
			self:DeleteExtrasAt(moho, p.holdFrame)
		end
	end
	for i = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(i))) do
			pcall(function() if ch:HasKey(f) then ch:DeleteKey(f) end end)
		end
	end
	self:DeleteExtrasAt(moho, f)       -- v5.0
	local m = self:Markers(moho)
	if m then pcall(function() m:DeleteKey(f) end) end
	local own = self:OwnFrames(moho); own[f] = nil; self:SaveOwnFrames(moho, own)
end

function T:ApplySelColours(moho)
	local skel = moho:Skeleton()
	if skel == nil then return end
	for _, p in ipairs(self.pages) do
		if p.star or p.breakdown then
			local want
			if self.sel[p.frame] then want = p.star and GREEN or TURQ
			else want = p.star and ORANGE or BLUE end
			for b = 0, skel:CountBones() - 1 do
				for _, ch in ipairs(channels(skel:Bone(b))) do
					pcall(function()
						if ch:HasKey(p.frame) then
							local t = getTag(ch, p.frame)
							if (isKeyTag(t) or isBrkTag(t)) and t ~= want then setTag(ch, p.frame, want) end
						end
					end)
				end
			end
		end
	end
	if not self.quietSel then moho.document:SetDirty() end   -- F-2.16: scrubbing alone doesn't mark the file changed
	pcall(function() self:SelectMohoKeys(moho) end)   -- F-2.9
end

-- F-2.9: mirror the Fimeline selection into Moho's own key selection. Calls as in AI Key Tools
-- (SetKeySelectedByID, with SetKeySelected(frame) as fallback). Frame 0 is never selected.
local function keySel(ch, id, when)
	local ok, v = pcall(function() return ch:IsKeySelectedByID(id) end)
	if ok then return v end
	ok, v = pcall(function() return ch:IsKeySelected(when) end)
	return ok and v
end
local function setKeySel(ch, id, when, on)
	if not pcall(function() ch:SetKeySelectedByID(id, on) end) then
		pcall(function() ch:SetKeySelected(when, on) end)
	end
end
function T:SelectMohoKeys(moho)
	local want = {}
	for _, p in ipairs(self.pages or {}) do
		if self.sel[p.frame] and not p.ref then
			want[p.frame] = true
			if p.holdFrame then want[p.holdFrame] = true end
		end
	end
	local function sync(ch)
		pcall(function()
			local n = ch:CountKeys()
			if n < 1 then return end
			for id = 0, n - 1 do
				local when = ch:GetKeyWhen(id)
				local on = (when > 0 and want[when]) and true or false
				if keySel(ch, id, when) ~= on then setKeySel(ch, id, when, on) end
			end
		end)
	end
	local skel = moho:Skeleton()
	if skel then
		for b = 0, skel:CountBones() - 1 do
			for _, ch in ipairs(channels(skel:Bone(b))) do sync(ch) end
		end
	end
	for _, e in ipairs(self:Extras(moho)) do sync(e.ch) end
end

-- v4.2: the work area = Moho's playback segment if one is set (Ctrl+LMB / Ctrl+RMB on
-- the time ruler; doesn't touch what renders), otherwise the animation's start..end
-- (Alt+LMB / Alt+RMB, the shaded band).
function T:WorkRange(moho)
	local a, b = nil, nil
	pcall(function()
		local x, y = MOHO.MohoGlobals.PlayStart, MOHO.MohoGlobals.PlayEnd
		if x and y and x > 0 and y > x then a, b = x, y end
	end)
	if not a then
		pcall(function() a = moho.document:StartFrame(); b = moho.document:EndFrame() end)
	end
	if a and b and b > a then return math.max(1, a), b end
	return nil, nil
end

function T:GoPage(moho, delta)
	self:ReadPages(moho)
	if #self.pages == 0 then return end
	local idx, exact = self:CurrentIndex(moho.frame)
	local target
	if delta > 0 then target = idx + 1 else target = exact and idx - 1 or idx end
	if delta >= 100000 then target = #self.pages elseif delta <= -100000 then target = 1 end   -- v7.9 ends
	-- v4.0: with a play range set, stop at its ends
	local lo, hi = 1, #self.pages
	pcall(function()
		local a, b = self:WorkRange(moho)
		if a then
			local l2, h2 = nil, nil
			for i, p in ipairs(self.pages) do
				if p.frame >= a and p.frame <= b then l2 = l2 or i; h2 = i end
			end
			if l2 then lo, hi = l2, h2 end
		end
	end)
	if delta < 0 and target < lo and moho.frame <= self.pages[lo].frame then return end
	if delta > 0 and target > hi and moho.frame >= self.pages[hi].frame then return end
	target = math.max(lo, math.min(hi, target))
	moho:SetCurFrame(self.pages[target].frame)
	moho:UpdateUI()
end

-- ---------------- drawing (screen pixels) ----------------
local function V(x, y) local v = LM.Vector2:new_local(); v:Set(x, y); return v end
local function fillRect(g, x1, y1, x2, y2)
	g:BeginShape()
	g:AddLine(V(x1, y1), V(x2, y1)); g:AddLine(V(x2, y1), V(x2, y2))
	g:AddLine(V(x2, y2), V(x1, y2)); g:AddLine(V(x1, y2), V(x1, y1))
	g:EndShape()
end
local function frameRect(g, x1, y1, x2, y2)
	g:DrawLine(x1, y1, x2, y1); g:DrawLine(x2, y1, x2, y2)
	g:DrawLine(x2, y2, x1, y2); g:DrawLine(x1, y2, x1, y1)
end

-- HS-8: the "what this fab changes" marks, drawn at size unit u (tiles use k, the heading more)
-- b = bone layer, v = points (vector), o = layer order, s = shape order, p = style, h = visibility
local function drawMark(g, kind, ix, iy, u)
	if kind == "b" then
		-- a Moho-style bone lying flat: round head on the left, long point to the right
		g:FillCirclePixelRadius(V(ix - 3.2 * u, iy), 1.5 * u)
		g:DrawLine(ix - 2.4 * u, iy - 1.8 * u, ix + 3.8 * u, iy)
		g:DrawLine(ix + 3.8 * u, iy, ix - 2.4 * u, iy + 1.8 * u)
	elseif kind == "v" then
		g:FillCirclePixelRadius(V(ix, iy), 3.2 * u)
	elseif kind == "o" then
		for b = -1, 1 do g:DrawLine(ix - 3 * u, iy + b * 2.4 * u, ix + 3 * u, iy + b * 2.4 * u) end
	elseif kind == "s" then
		local a, s5 = 2 * u, 3 * u
		frameRect(g, ix - s5, iy - s5, ix + s5 - a, iy + s5 - a)
		frameRect(g, ix - s5 + a, iy - s5 + a, ix + s5, iy + s5)
	elseif kind == "p" then
		local q = 3.4 * u
		g:DrawLine(ix, iy - q, ix + q, iy); g:DrawLine(ix + q, iy, ix, iy + q)
		g:DrawLine(ix, iy + q, ix - q, iy); g:DrawLine(ix - q, iy, ix, iy - q)
	elseif kind == "f" then
		-- HS-10: a small bone with a curved arrow over it = flip / parent / IK change
		g:FillCirclePixelRadius(V(ix - 2.6 * u, iy + 1.2 * u), 1.1 * u)
		g:DrawLine(ix - 2 * u, iy, ix + 3 * u, iy + 1.2 * u)
		g:DrawLine(ix + 3 * u, iy + 1.2 * u, ix - 2 * u, iy + 2.4 * u)
		local px, py = ix - 3 * u, iy - 1.5 * u
		for t = 1, 6 do
			local a = math.pi + math.pi * t / 6
			local x, y = ix + 3 * u * math.cos(a), iy - 1.5 * u + 1.8 * u * math.sin(a)
			g:DrawLine(px, py, x, y); px, py = x, y
		end
		g:DrawLine(px, py, px - 1.2 * u, py - 0.6 * u); g:DrawLine(px, py, px - 0.3 * u, py - 1.3 * u)
	elseif kind == "h" then
		local w, hh = 3.6 * u, 2.2 * u
		for side = -1, 1, 2 do
			local px, py = ix - w, iy
			for t = 1, 8 do
				local x = ix - w + (2 * w) * t / 8
				local y = iy + side * hh * math.sin(math.pi * t / 8)
				g:DrawLine(px, py, x, y); px, py = x, y
			end
		end
		g:FillCirclePixelRadius(V(ix, iy), 1.2 * u)
	end
end
local MARK_ORDER = { "f", "v", "o", "s", "p", "h" }
local function diamond(g, cx, cy, r)
	g:BeginShape()
	g:AddLine(V(cx, cy - r), V(cx + r, cy)); g:AddLine(V(cx + r, cy), V(cx, cy + r))
	g:AddLine(V(cx, cy + r), V(cx - r, cy)); g:AddLine(V(cx - r, cy), V(cx, cy - r))
	g:EndShape()
end

-- rounded rectangle outline / fill (r = corner radius)
local function roundPts(x1, y1, x2, y2, r)
	r = math.max(0, math.min(r, (x2 - x1) / 2, (y2 - y1) / 2))
	local pts = {}
	local corners = { { x2 - r, y1 + r, -90 }, { x2 - r, y2 - r, 0 }, { x1 + r, y2 - r, 90 }, { x1 + r, y1 + r, 180 } }
	for _, c in ipairs(corners) do
		for s = 0, 6 do
			local a = math.rad(c[3] + s * 15)
			table.insert(pts, { c[1] + r * math.cos(a), c[2] + r * math.sin(a) })
		end
	end
	return pts
end
local function roundRect(g, x1, y1, x2, y2, r)
	local p = roundPts(x1, y1, x2, y2, r)
	for i = 1, #p do local q = p[i % #p + 1]; g:DrawLine(p[i][1], p[i][2], q[1], q[2]) end
end
local function roundFill(g, x1, y1, x2, y2, r)
	local p = roundPts(x1, y1, x2, y2, r)
	g:BeginShape()
	for i = 1, #p do local q = p[i % #p + 1]; g:AddLine(V(p[i][1], p[i][2]), V(q[1], q[2])) end
	g:EndShape()
end
-- F-2.14: half a pill: rounded on the left (roundLeft) or the right only, square on the other side,
-- so two halves meet without overlapping (matters when one half is see-through)
local function halfFill(g, x1, y1, x2, y2, r, roundLeft)
	r = math.max(0, math.min(r, x2 - x1, (y2 - y1) / 2))
	local p = {}
	if roundLeft then
		p[#p + 1] = { x2, y1 }; p[#p + 1] = { x2, y2 }
		for s = 0, 12 do local a = math.rad(90 + s * 15); p[#p + 1] = { x1 + r + r * math.cos(a), y2 - r + r * math.sin(a) } end
		p[#p + 1] = { x1 + r, y1 }
	else
		p[#p + 1] = { x1, y2 }; p[#p + 1] = { x1, y1 }
		for s = 0, 12 do local a = math.rad(-90 + s * 15); p[#p + 1] = { x2 - r + r * math.cos(a), y1 + r + r * math.sin(a) } end
		p[#p + 1] = { x2 - r, y2 }
	end
	g:BeginShape()
	for i = 1, #p do local q = p[i % #p + 1]; g:AddLine(V(p[i][1], p[i][2]), V(q[1], q[2])) end
	g:EndShape()
end
local PURPLE = { 176, 128, 232 }
local HAZARD_YELLOW = { 250, 204, 20 }   -- 26 Nov (Doug): unclaimed fages, the same in every scheme (hazard tape)
-- GZ-2: colour schemes. Each one sets every colour the Fimeline uses.
-- style "band" = neutral card with a coloured strip along the top (pose / breakdown);
-- style "fill" = the whole tile coloured (the original look).
local function mix(a, b, f) return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f } end
local function lum(c) return 0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3] end
local WHITE, BLACK = { 255, 255, 255 }, { 0, 0, 0 }
local function scheme(t)
	local light = lum(t.panel) > 140
	local fg = light and { 34, 34, 38 } or { 240, 241, 244 }
	local s = {
		name = t.name, style = t.style or "band", light = light,
		panel = { t.panel[1], t.panel[2], t.panel[3], t.alpha or 238 },
		panelEdge = t.panelEdge or mix(t.panel, light and BLACK or WHITE, 0.16),
		shadow = light and { 0, 0, 0, 28 } or { 0, 0, 0, 64 },
		btn = t.btn or mix(t.panel, light and BLACK or WHITE, light and 0.10 or 0.13),
		btnIcon = fg,
		del = t.del or { 196, 70, 62 }, delOff = mix(t.panel, light and BLACK or WHITE, 0.07),
		pose = t.pose, brk = t.brk, plain = t.plain or mix(t.panel, light and BLACK or WHITE, 0.35),
		card = t.card or WHITE, ink = t.ink or { 30, 30, 35 },
		sel = t.sel, cur = t.cur,
		track = t.track or mix(t.panel, light and BLACK or WHITE, light and 0.08 or 0.09),
		hold = t.hold or mix(t.panel, light and BLACK or WHITE, 0.55),
		text = fg, textDim = mix(fg, t.panel, 0.38), textMute = mix(fg, t.panel, 0.5),
		chipOn = light and mix(fg, t.panel, 0.08) or { 228, 230, 236 },
		chipTxtOn = light and { 250, 250, 250 } or { 30, 30, 35 },
		purple = t.purple or { 176, 128, 232 },
		popup = light and { 250, 250, 248, 248 } or { 20, 20, 26, 245 },
	}
	s.btnEdge = mix(t.panel, BLACK, light and 0.22 or 0.35)
	s.title = t.title or mix(t.panel, light and BLACK or BLACK, light and 0.07 or 0.32)
	s.title[4] = t.alpha or 240
	s.titleLine = mix(t.panel, light and BLACK or WHITE, light and 0.2 or 0.12)
	s.cardEdge = t.cardEdge or mix(s.card, lum(s.card) > 128 and BLACK or WHITE, 0.2)
	s.chipOff = mix(t.panel, light and BLACK or WHITE, light and 0.07 or 0.08)
	s.chipTxtOff = s.textDim
	s.chipNum = mix(s.chipOn, t.panel, 0.25)
	s.poseEdge, s.brkEdge, s.plainEdge = mix(t.pose, BLACK, 0.18), mix(t.brk, BLACK, 0.18), mix(s.plain, BLACK, 0.18)
	s.bandInk = function(c) return lum(c) > 150 and { 26, 24, 22 } or { 255, 255, 255 } end
	s.grip = light and { 40, 40, 44 } or { 255, 255, 255 }
	s.gripMark = light and { 250, 250, 250 } or { 40, 40, 45 }
	s.tick = light and { 30, 30, 34 } or { 255, 255, 255 }
	s.handle = mix(fg, t.panel, 0.18)
	s.refBack = mix(t.panel, s.purple, 0.25)
	s.refFill = mix(t.panel, s.purple, 0.45)
	return s
end
local SCHEMES = {
	scheme { name = "Default", panel = { 0, 0, 0 }, card = { 255, 255, 255 }, ink = { 0, 0, 0 }, alpha = 250,   -- 26 Nov (Doug): was "High Contrast"; first in the list and the starting scheme
		pose = { 255, 140, 0 }, brk = { 0, 110, 255 }, plain = { 150, 150, 150 }, sel = { 0, 230, 255 }, cur = { 255, 236, 0 } },
	scheme { name = "Classic", style = "fill", panel = { 34, 36, 42 }, pose = { 236, 154, 60 }, brk = { 90, 140, 224 },
		plain = { 228, 228, 232 }, card = { 228, 228, 232 }, sel = { 84, 208, 250 }, cur = { 255, 210, 92 } },
	scheme { name = "Paper & Ink", panel = { 40, 37, 33 }, card = { 244, 238, 224 }, ink = { 32, 28, 24 },
		pose = { 226, 122, 48 }, brk = { 64, 112, 184 }, plain = { 150, 140, 124 }, sel = { 48, 184, 214 }, cur = { 242, 190, 64 } },
	scheme { name = "Graphite", panel = { 30, 31, 34 }, card = { 54, 56, 62 }, ink = { 226, 228, 234 },
		pose = { 240, 146, 52 }, brk = { 86, 140, 230 }, plain = { 104, 108, 118 }, sel = { 92, 206, 250 }, cur = { 255, 206, 84 } },
	scheme { name = "Moho Grey", panel = { 58, 58, 58 }, card = { 86, 86, 86 }, ink = { 236, 236, 236 },
		pose = { 232, 140, 50 }, brk = { 80, 140, 220 }, plain = { 128, 128, 128 }, sel = { 96, 210, 250 }, cur = { 255, 210, 90 } },
	scheme { name = "Slate & Coral", panel = { 27, 38, 49 }, card = { 233, 238, 242 }, ink = { 27, 38, 49 },
		pose = { 240, 113, 103 }, brk = { 42, 157, 143 }, plain = { 120, 140, 158 }, sel = { 76, 201, 240 }, cur = { 255, 209, 102 } },
	scheme { name = "Blueprint", panel = { 20, 40, 72 }, card = { 30, 60, 104 }, ink = { 222, 236, 255 },
		pose = { 255, 168, 60 }, brk = { 120, 196, 255 }, plain = { 84, 116, 160 }, sel = { 140, 240, 255 }, cur = { 255, 220, 100 } },
	scheme { name = "Rubber Hose", panel = { 22, 22, 22 }, card = { 250, 247, 238 }, ink = { 16, 16, 16 },
		pose = { 212, 42, 42 }, brk = { 96, 96, 96 }, plain = { 170, 168, 162 }, sel = { 60, 180, 230 }, cur = { 250, 200, 40 } },
	scheme { name = "Sepia Storyboard", panel = { 56, 42, 30 }, card = { 236, 222, 196 }, ink = { 60, 42, 28 },
		pose = { 194, 94, 44 }, brk = { 84, 116, 104 }, plain = { 150, 128, 100 }, sel = { 96, 196, 206 }, cur = { 242, 192, 80 } },
	scheme { name = "Pine & Pumpkin", panel = { 26, 40, 34 }, card = { 228, 234, 222 }, ink = { 26, 40, 34 },
		pose = { 228, 132, 44 }, brk = { 62, 128, 112 }, plain = { 120, 140, 128 }, sel = { 100, 214, 230 }, cur = { 250, 214, 90 } },
	scheme { name = "Ember", panel = { 36, 26, 24 }, card = { 60, 44, 40 }, ink = { 252, 232, 216 },
		pose = { 255, 138, 60 }, brk = { 124, 162, 232 }, plain = { 116, 92, 86 }, sel = { 120, 220, 240 }, cur = { 255, 216, 100 } },
	scheme { name = "Midnight Neon", panel = { 18, 16, 30 }, card = { 36, 32, 60 }, ink = { 232, 228, 255 },
		pose = { 255, 110, 196 }, brk = { 80, 216, 255 }, plain = { 92, 86, 130 }, sel = { 170, 255, 120 }, cur = { 255, 232, 90 }, purple = { 200, 140, 255 } },
	scheme { name = "Daylight", panel = { 236, 233, 227 }, card = { 255, 255, 255 }, ink = { 36, 34, 32 },
		pose = { 232, 128, 40 }, brk = { 58, 110, 180 }, plain = { 168, 162, 152 }, sel = { 0, 150, 200 }, cur = { 226, 166, 0 }, purple = { 140, 90, 200 } },
	scheme { name = "Mint Paper", panel = { 222, 234, 228 }, card = { 255, 255, 251 }, ink = { 40, 52, 48 },
		pose = { 240, 136, 88 }, brk = { 96, 146, 208 }, plain = { 150, 170, 162 }, sel = { 0, 160, 170 }, cur = { 222, 160, 10 }, purple = { 140, 96, 200 } },
}
T.SCHEMES = SCHEMES
local C = {}
local function useScheme(i)
	local s = SCHEMES[i] or SCHEMES[1]
	for kk, v in pairs(s) do C[kk] = v end
	PURPLE[1], PURPLE[2], PURPLE[3] = s.purple[1], s.purple[2], s.purple[3]
end
useScheme(1)
local function col(g, c, a) g:SetColor(c[1], c[2], c[3], a or c[4] or 255) end
-- fanned pages badge (the riffle symbol)
local function fanned(g, x, y, s)
	for _, o in ipairs({ { 0, 4 }, { 4, 2 }, { 8, 0 } }) do
		g:SetColor(60, 40, 78, 255)
		roundFill(g, x + o[1] * s, y + o[2] * s, x + (o[1] + 9) * s, y + (o[2] + 12) * s, 1.5 * s)
		g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255)
		roundRect(g, x + o[1] * s, y + o[2] * s, x + (o[1] + 9) * s, y + (o[2] + 12) * s, 1.5 * s)
	end
end
local function chain(g, x, y, s)
	g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255)
	roundRect(g, x, y, x + 10 * s, y + 6 * s, 3 * s)
	roundRect(g, x + 6 * s, y, x + 16 * s, y + 6 * s, 3 * s)
end

-- F-1: stroke font redrawn. Cap height 6 (y 0 = top, 6 = baseline), curves built from arcs,
-- every letter its own width (I is narrow, M and W are wide), digits all one width so
-- numbers don't jiggle. Each glyph = { w = width, strokes... }; a stroke is x,y,x,y,...
local FONT, FONT_GAP, FONT_SPACE = {}, 1.55, 2.4
do
	-- arc from angle a0 to a1 (degrees; 0 = right, 90 = down), returned as x,y pairs
	local function arc(cx, cy, rx, ry, a0, a1)
		local n = math.max(3, math.floor(math.abs(a1 - a0) / 18 + 0.5))
		local t = {}
		for i = 0, n do
			local a = math.rad(a0 + (a1 - a0) * i / n)
			t[#t + 1] = cx + rx * math.cos(a); t[#t + 1] = cy + ry * math.sin(a)
		end
		return t
	end
	local function join(...)          -- glue point lists into one stroke
		local out = {}
		for _, part in ipairs({ ... }) do for _, v in ipairs(part) do out[#out + 1] = v end end
		return out
	end
	local function G(ch, w, ...) FONT[ch] = { w = w, ... } end
	G("A", 4.2, { 0, 6, 2.1, 0, 4.2, 6 }, { 0.8, 4, 3.4, 4 })
	G("B", 3.7, { 0, 0, 0, 6 }, join({ 0, 0, 2.1, 0 }, arc(2.1, 1.5, 1.4, 1.5, -90, 90), { 0, 3 }),
		join({ 2.1, 3 }, arc(2.2, 4.5, 1.5, 1.5, -90, 90), { 0, 6 }))
	G("C", 3.9, arc(2.3, 3, 2.3, 3, -48, -312))
	G("D", 4.0, join({ 0, 6, 0, 0, 1.6, 0 }, arc(1.6, 3, 2.4, 3, -90, 90), { 0, 6 }))
	G("E", 3.3, { 3.3, 0, 0, 0, 0, 6, 3.3, 6 }, { 0, 3, 2.6, 3 })
	G("F", 3.2, { 3.2, 0, 0, 0, 0, 6 }, { 0, 3, 2.5, 3 })
	G("G", 4.2, join(arc(2.3, 3, 2.3, 3, -48, -330), { 4.3, 3.3, 2.6, 3.3 }))
	G("H", 4.0, { 0, 0, 0, 6 }, { 4, 0, 4, 6 }, { 0, 3, 4, 3 })
	G("I", 0.9, { 0.45, 0, 0.45, 6 })
	G("J", 2.9, join({ 2.9, 0, 2.9, 4.4 }, arc(1.45, 4.4, 1.45, 1.6, 0, 170)))
	G("K", 3.8, { 0, 0, 0, 6 }, { 3.7, 0, 0, 3.7 }, { 1.35, 2.4, 3.8, 6 })
	G("L", 3.1, { 0, 0, 0, 6, 3.1, 6 })
	G("M", 5.0, { 0, 6, 0, 0, 2.5, 4.2, 5, 0, 5, 6 })
	G("N", 4.1, { 0, 6, 0, 0, 4.1, 6, 4.1, 0 })
	G("O", 4.6, arc(2.3, 3, 2.3, 3, 0, 360))
	G("P", 3.6, join({ 0, 6, 0, 0, 2.1, 0 }, arc(2.1, 1.7, 1.5, 1.7, -90, 90), { 0, 3.4 }))
	G("Q", 4.6, arc(2.3, 3, 2.3, 3, 0, 360), { 2.9, 4.5, 4.7, 6.4 })
	G("R", 3.8, join({ 0, 6, 0, 0, 2.1, 0 }, arc(2.1, 1.7, 1.5, 1.7, -90, 90), { 0, 3.4 }), { 2.0, 3.4, 3.8, 6 })
	G("S", 3.6, join(arc(1.8, 1.55, 1.65, 1.55, -25, -270), arc(1.8, 4.5, 1.8, 1.5, -90, 155)))
	G("T", 4.0, { 0, 0, 4, 0 }, { 2, 0, 2, 6 })
	G("U", 4.1, join({ 0, 0, 0, 3.95 }, arc(2.05, 3.95, 2.05, 2.05, 180, 0), { 4.1, 0 }))
	G("V", 4.2, { 0, 0, 2.1, 6, 4.2, 0 })
	G("W", 6.0, { 0, 0, 1.45, 6, 3, 1.4, 4.55, 6, 6, 0 })
	G("X", 4.0, { 0, 0, 4, 6 }, { 4, 0, 0, 6 })
	G("Y", 4.0, { 0, 0, 2, 3.1, 4, 0 }, { 2, 3.1, 2, 6 })
	G("Z", 3.8, { 0, 0, 3.8, 0, 0, 6, 3.8, 6 })
	local DW = 3.7                    -- every digit is this wide
	G("0", DW, arc(DW / 2, 3, DW / 2, 3, 0, 360))
	G("1", DW, { 0.9, 1.4, 2.2, 0, 2.2, 6 })
	G("2", DW, join(arc(1.85, 1.7, 1.75, 1.7, -165, 42), { 0.1, 6, DW, 6 }))
	G("3", DW, join(arc(1.75, 1.5, 1.6, 1.5, -150, 90)), join(arc(1.75, 4.5, 1.85, 1.5, -90, 150)))
	G("4", DW, { 2.8, 6, 2.8, 0, 0, 4.2, DW, 4.2 })
	G("5", DW, join({ 3.4, 0, 0.6, 0, 0.35, 2.75 }, arc(1.75, 4.1, 1.9, 1.9, -138, 150)))
	G("6", DW, arc(1.85, 4.15, 1.85, 1.85, 0, 360), { 0.05, 3.8, 0.35, 2.2, 1.25, 0.75, 2.7, 0 })
	G("7", DW, { 0, 0, DW, 0, 1.3, 6 })
	G("8", DW, arc(1.85, 1.5, 1.5, 1.5, 0, 360), arc(1.85, 4.5, 1.85, 1.5, 0, 360))
	G("9", DW, arc(1.85, 1.85, 1.85, 1.85, 0, 360), { 3.65, 2.2, 3.35, 3.8, 2.45, 5.25, 1.0, 6 })
	G("-", 2.4, { 0, 3.3, 2.4, 3.3 })
	G("_", 3.4, { 0, 6, 3.4, 6 })
	G(".", 0.5, { 0.25, 5.45, 0.25, 6 })
	G(",", 0.6, { 0.5, 5.5, 0.1, 6.9 })
	G("?", 3.2, join(arc(1.6, 1.6, 1.6, 1.6, -170, 55), { 1.6, 3.6, 1.6, 4.3 }), { 1.6, 5.5, 1.6, 6 })
	G("+", 3.0, { 1.5, 1.7, 1.5, 4.7 }, { 0, 3.2, 3, 3.2 })
	G("/", 2.8, { 2.8, 0, 0, 6 })
	G(":", 0.5, { 0.25, 1.9, 0.25, 2.45 }, { 0.25, 5.45, 0.25, 6 })
	G("|", 0.0, { 0, -0.3, 0, 6.3 })
	G("(", 1.5, arc(3.6, 3, 3.6, 4.2, -128, -232))
	G(")", 1.5, arc(-2.1, 3, 3.6, 4.2, -52, 52))
	G("!", 0.8, { 0.4, 0, 0.4, 4.2 }, { 0.4, 5.5, 0.4, 6 })
	G("'", 0.6, { 0.3, 0, 0.3, 1.7 })
	G("=", 3.0, { 0, 2.3, 3, 2.3 }, { 0, 4.1, 3, 4.1 })
	G("<", 3.0, { 3, 1, 0, 3.2, 3, 5.4 })
	G(">", 3.0, { 0, 1, 3, 3.2, 0, 5.4 })
	G("&", 4.2, { 4.2, 6, 1.1, 2.2, 0.9, 1.2, 1.4, 0.35, 2.2, 0.2, 2.8, 0.9, 2.6, 1.9, 0.5, 3.8, 0.2, 4.8, 0.8, 5.7, 1.9, 6, 3.0, 5.4, 4.0, 3.7 })
end
local function text(g, s, x, y, h)          -- left x, top y, letter height h; returns end x
	s = tostring(s):upper()
	local k = h / 6
	for i = 1, #s do
		local gl = FONT[s:sub(i, i)]
		if gl then
			for _, st in ipairs(gl) do
				for j = 1, #st - 3, 2 do
					g:DrawLine(x + st[j] * k, y + st[j + 1] * k, x + st[j + 2] * k, y + st[j + 3] * k)
				end
			end
			x = x + (gl.w + FONT_GAP) * k
		else
			x = x + FONT_SPACE * k
		end
	end
	return x
end
local function textWidth(s, h)
	s = tostring(s):upper()
	local w = 0
	for i = 1, #s do
		local gl = FONT[s:sub(i, i)]
		w = w + (gl and (gl.w + FONT_GAP) or FONT_SPACE)
	end
	if #s > 0 and FONT[s:sub(-1)] then w = w - FONT_GAP end
	return w * h / 6
end

local function inRect(r, x, y) return r and x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4] end

-- where each page appears while dragging (preview only)
function T:Preview(i)
	local p = self.pages[i]
	local f, h = p.frame, p.hold
	local d = (type(self.drag) == "table" and not self.drag.pending) and self.drag or nil
	if d then
		if d.mode == "move" and self.sel[p.frame] then f = f + d.delta
		elseif d.mode == "ripple" and i >= d.page then f = f + d.delta
		elseif d.mode == "hold" and i == d.page then h = d.value end
	end
	return f, h
end

-- ===== v5.7 stick-figure poses in the fabs (from the Proper Flipbook demo) =====
-- world segments of every visible bone at frame f, by forward kinematics from the
-- keys (position + angle relative to the parent; length scaled by bone scale)
-- P0.2: which bones are controls, not skeleton (left out of the drawings, but still
-- used to place the bones below them). Doug's rigging conventions:
--   * zero strength (smart-bone dials, panel bones)
--   * a smart bone: the layer has an action named after it (or "<name> 2")
--   * a target: named TARGET..., or another bone aims at it
--   * the root bone (named root / Root / ROOT)
function T:ControlBones(moho, skel)
	-- v7.9: worked out once, then reused for 2 s (it was redone for every tile on every redraw)
	local now = os.clock()
	if self.ctrlCache and (now - self.ctrlCache.t) < 2 and self.ctrlCache.skel == skel then return self.ctrlCache.ctrl end
	local ctrl = self:ControlBonesNow(moho, skel)
	self.ctrlCache = { t = now, ctrl = ctrl, skel = skel }
	return ctrl
end
function T:ControlBonesNow(moho, skel)
	local ctrl = {}
	local acts = {}
	pcall(function()
		local bl = moho.layer
		for i = 0, bl:CountActions() - 1 do acts[bl:ActionName(i)] = true end
	end)
	local n = skel:CountBones()
	for i = 0, n - 1 do
		local b = skel:Bone(i)
		local name = ""
		pcall(function() name = b:Name() end)
		local low = name:lower()
		-- v7.6: by name only, following Doug's rigs: smart-bone dials (they have an action of
		-- the same name), anything named *target*, anything named *root*. Bone strength and
		-- IK target links no longer count (one of them was most likely hiding hands, feet, lower arms).
		if name ~= "" and (acts[name] or acts[name .. " 2"]) then ctrl[i] = true end
		if low:find("target", 1, true) then ctrl[i] = true end
		if low:find("root", 1, true) then ctrl[i] = true end   -- v7.5: any name with "root" in it (ROOT, Root_main, mainroot ...)
	end
	return ctrl
end

-- v7.1: ACCURATE pose drawings. Moho itself works out where every bone ends up at a frame
-- (IK, targets, smart bones, scale, flips, constraints). Flipbook briefly moves to each fab's
-- frame, reads the bones' real positions, and goes back; the result is kept per fab and only
-- redone when that fab's keys change. This runs after a mouse release, never while drawing.
T.poseCache = {}
T.exactPoses = false   -- v7.4: frame-stepping pose reading switched off while we check the play bug
function T:PoseSig(moho, f)
	local skel = moho:Skeleton()
	if skel == nil then return "" end
	local t = {}
	for i = 0, skel:CountBones() - 1 do
		pcall(function()
			local b = skel:Bone(i)
			local v = b.fAnimPos:GetValue(f)
			t[#t + 1] = string.format("%.4f,%.4f,%.4f,%.4f", b.fAnimAngle:GetValue(f), v.x, v.y, b.fAnimScale:GetValue(f))
		end)
	end
	return table.concat(t, ";")
end
function T:ExactSegments(moho, skel)
	local ctrl = self:ControlBones(moho, skel)
	local segs = {}
	for i = 0, skel:CountBones() - 1 do
		pcall(function()
			local b = skel:Bone(i)
			if ctrl[i] and not self.showCtrl then return end
			local a, t = LM.Vector2:new_local(), LM.Vector2:new_local()
			a:Set(0, 0); t:Set(b.fLength, 0)
			b.fMovedMatrix:Transform(a); b.fMovedMatrix:Transform(t)
			local nm = ""; pcall(function() nm = b:Name():lower() end)
			table.insert(segs, { a.x, a.y, t.x, t.y, head = (nm:find("head", 1, true) ~= nil) })
		end)
	end
	return segs
end
function T:RefreshPoseCache(moho, maxN)
	if not self.showPoses then return end
	local skel = moho:Skeleton()
	if skel == nil then return end
	self:ReadPages(moho)
	local cur = moho.frame
	local done, got = 0, 0
	for _, p in ipairs(self.pages or {}) do
		if not p.ref then
			local sig = self:PoseSig(moho, p.frame)
			local c = self.poseCache[p.frame]
			if not (c and c.sig == sig) then
				if done >= (maxN or 40) then self.poseNeed = true; break end
				local ok = pcall(function()
					moho:SetCurFrame(p.frame)
					local segs = self:ExactSegments(moho, moho:Skeleton())
					-- nothing readable (no matrices): keep the simple drawing rather than a blank
					if #segs > 0 then self.poseCache[p.frame] = { sig = sig, segs = segs }; got = got + 1 end
				end)
				done = done + 1
			end
		end
	end
	if done > 0 then pcall(function() moho:SetCurFrame(cur) end) end
	-- if Moho gave nothing back, stop retrying (the simple drawing stays)
	self.poseTried = (done > 0 and got == 0)
end

-- GODZILLA GZ-1: WIREFRAME SETUP. Per rig, once: hide bones, show hidden control bones, and
-- move joints so the stick figures read well. Display only - the rig is never touched.
-- Saved beside the .moho file as "<name>_chz_flipbook_wireframe.txt" (plain text), so it travels with it.
-- F-2.1: crash trace. Moho gives a script no warning before it dies, so the tool notes what it is
-- doing at each step in a small file in the Windows temp folder (overwritten in place, never
-- grows). On the next start the previous session's last note is copied to
-- <Moho Pro>/_claude_flipbook_devkit/fable_sessions.txt and into the fage-pictures file.
-- "idle" as the last note means Moho was not inside this tool when the session ended.
local trace
do
local TRACE = { last = nil }
trace = function(stage)
	if TRACE.off or stage == TRACE.last then return end
	TRACE.last = stage
	pcall(function()
		if TRACE.fh == nil then
			local dir = os.getenv("TEMP") or os.getenv("TMP") or "."
			TRACE.path = dir .. "/chz_moho_flipbook_trace.txt"
			local old = io.open(TRACE.path, "r")
			if old then TRACE.prev = (old:read("*a") or ""):gsub("%s+$", ""); old:close() end
			TRACE.fh = io.open(TRACE.path, "w")
			if TRACE.fh == nil then TRACE.off = true; return end
		end
		TRACE.fh:seek("set", 0)
		local line = os.date("%Y-%m-%d %H:%M:%S  ") .. tostring(stage)
		TRACE.fh:write(line .. string.rep(" ", math.max(0, 110 - #line)))   -- padded so a shorter note overwrites a longer one
		TRACE.fh:flush()
	end)
end
T._trace = TRACE
end
function T:ReportPrev(moho)
	local TRACE = T._trace
	if self.prevReported then return end
	self.prevReported = true
	trace("starting")
	local prev = TRACE.prev
	if prev == nil or prev == "" then prev = "(no earlier session recorded)" end
	self.prevSession = prev
	pcall(function()
		local dir = moho:UserAppDir()
		if dir == nil or dir == "" then return end
		if not DEV then return end
		local fh = io.open(dir .. "/_claude_flipbook_devkit/fable_sessions.txt", "a")
		if fh == nil then return end
		fh:write(os.date("%Y-%m-%d %H:%M:%S") .. "  started " .. self:Version() .. ".  Previous session's last step: " .. prev .. "\n")
		fh:close()
	end)
end

function T:WirePath(moho) return sideFile(moho, "wireframe") end
-- F-2: the stick-figure settings for this file. Display only; the rig is never touched.
--   hide / show  name            bone left out / control bone put back
--   nudge name dx dy             joint moved (its children follow)
--   rot   name degrees           bone turned about its joint (its children follow)
--   icon  name kind size         a shape drawn for the bone: head rect circle tri star (none = plain stick)
--   fig   rot degrees | flip 1   the whole figure turned / mirrored
function T:WireSettings(moho)
	local path = self:WirePath(moho) or "(unsaved)"
	if self.wf and self.wf.path == path then return self.wf end
	local wf = { path = path, hide = {}, show = {}, nudge = {}, rot = {}, icon = {}, isz = {}, figRot = 0, figFlip = false }
	if path ~= "(unsaved)" then
		pcall(function()
			local fh = io.open(path, "r")
			if not fh then return end
			for line in fh:lines() do
				local kind, a, b, c = line:match("^(%a+)\t([^\t]*)\t?([^\t]*)\t?([^\t]*)$")
				if kind == "hide" then wf.hide[a] = true
				elseif kind == "show" then wf.show[a] = true
				elseif kind == "nudge" and tonumber(b) and tonumber(c) then wf.nudge[a] = { tonumber(b), tonumber(c) }
				elseif kind == "rot" and tonumber(b) then wf.rot[a] = tonumber(b)
				elseif kind == "icon" and b ~= "" then wf.icon[a] = b; wf.isz[a] = tonumber(c) or 1
				elseif kind == "fig" and a == "rot" then wf.figRot = tonumber(b) or 0
				elseif kind == "fig" and a == "flip" then wf.figFlip = (b == "1") end
			end
			fh:close()
		end)
	end
	self.wf = wf
	return wf
end
function T:SaveWire(moho)
	local wf = self:WireSettings(moho)
	local path = self:WirePath(moho)
	if not path then return false end
	local ok = pcall(function()
		local lines = { "# Flipbook stick-figure settings (display only). Delete this file to reset." }
		for nm in pairs(wf.hide) do lines[#lines + 1] = "hide\t" .. nm end
		for nm in pairs(wf.show) do lines[#lines + 1] = "show\t" .. nm end
		for nm, v in pairs(wf.nudge) do lines[#lines + 1] = string.format("nudge\t%s\t%.5f\t%.5f", nm, v[1], v[2]) end
		for nm, v in pairs(wf.rot) do if v ~= 0 then lines[#lines + 1] = string.format("rot\t%s\t%.2f", nm, v) end end
		for nm, v in pairs(wf.icon) do lines[#lines + 1] = string.format("icon\t%s\t%s\t%.3f", nm, v, wf.isz[nm] or 1) end
		if (wf.figRot or 0) ~= 0 then lines[#lines + 1] = string.format("fig\trot\t%d", wf.figRot) end
		if wf.figFlip then lines[#lines + 1] = "fig\tflip\t1" end
		local fh = assert(io.open(path, "w")); fh:write(table.concat(lines, "\n") .. "\n"); fh:close()
	end)
	return ok
end

-- ===================================================================================
-- F-2: FAGE PICTURES
-- A script cannot show a rendered image on the canvas, but it can fill shapes. So a fage's
-- picture is the character's own vector shapes, read as they stand on screen (bones, smart
-- bones, point animation and all) and redrawn small in flat colour. A picture is taken:
--   - when you click the camera (before the playhead jumps on), and
--   - whenever the playhead is resting on a fage that has no picture yet.
-- Nothing ever steps through frames by itself (that caused the old play bug), so a fage you
-- have not visited since it was made shows bones until you do.
-- The same snapshot holds every bone's true position, so the stick figures are exact too.
-- Pictures are kept beside the .moho file as <name>_chz_flipbook_fagepics.txt, one per distinct pose.
-- ===================================================================================
T.picMode = "art"      -- "art" = artwork where there is a picture; "sticks" = always stick figures
T.pics = nil
T.picFail = {}

local function hash2(s)
	local h1, h2 = 5381, 0
	for i = 1, #s do
		local c = s:byte(i)
		h1 = (h1 * 33 + c) % 4294967296
		h2 = (c + h2 * 65599) % 4294967296
	end
	return string.format("%08x%08x", math.floor(h1), math.floor(h2))
end
-- F-2.16 (issue #7): a fage's picture is found by a fingerprint of its pose. It used to be the
-- bones only, so fages that differ only in their drawing (points moved, a mouth reshaped, a
-- colour or switch changed) shared one picture - every fage showed whichever was taken first.
-- Now the fingerprint also covers the drawing: every animated channel inside the bone layer
-- (points, styles, visibility, switches, shape and layer order), read at the fage's frame.
-- Channels with one key or none look the same on every fage, so they are skipped. The values
-- are folded into two running numbers (no long strings), which stays quick on big characters.
local function mixNum(h1, h2, n)
	local v = math.floor(n * 10000 + 0.5) % 4294967296
	h1 = (h1 * 33 + v) % 4294967296
	h2 = (h2 * 65599 + v + 7) % 4294967296
	return h1, h2
end
local function mixStr(h1, h2, str)
	for i = 1, #str do h1, h2 = mixNum(h1, h2, str:byte(i) / 10000) end
	return h1, h2
end
local function mixValue(h1, h2, v)
	local t = type(v)
	if t == "number" then return mixNum(h1, h2, v) end
	if t == "boolean" then return mixNum(h1, h2, v and 1 or 0) end
	if t == "string" then return mixStr(h1, h2, v) end
	if t == "userdata" or t == "table" then
		-- vectors (x, y, z) and colours (r, g, b, a); anything else is left out
		local got = false
		for _, k in ipairs({ "x", "y", "z", "r", "g", "b", "a" }) do
			local ok, c = pcall(function() return v[k] end)
			if ok and type(c) == "number" then h1, h2 = mixNum(h1, h2, c); got = true end
		end
		if not got then
			local ok, str = pcall(function() return v:GetValue() end)   -- string channels' values
			if ok and type(str) == "string" then h1, h2 = mixStr(h1, h2, str) end
		end
	end
	return h1, h2
end
function T:DrawingSig(moho, f)
	local h1, h2 = 5381, 0
	local list = {}
	pcall(function() list = self:Extras(moho) end)
	for _, e in ipairs(list) do
		pcall(function()
			if e.ch:CountKeys() > 1 then
				h1, h2 = mixValue(h1, h2, e.ch:GetValue(f))
			end
		end)
	end
	return string.format("%08x%08x", math.floor(h1), math.floor(h2))
end
function T:SigKey(moho, f)
	self.sigCache = self.sigCache or {}
	local kk = self.sigCache[f]
	if kk == nil then
		local dsig = ""
		pcall(function() dsig = self:DrawingSig(moho, f) end)
		kk = hash2(self:PoseSig(moho, f) .. "|" .. dsig)
		self.sigCache[f] = kk
	end
	return kk
end
function T:PicPath(moho) return sideFile(moho, "fagepics") end

local function numbers(s)
	local t = {}
	for w in s:gmatch("%S+") do t[#t + 1] = tonumber(w) end
	return t
end
local function boxOf(shot)
	local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
	for _, it in ipairs(shot.items) do
		local p = it.pts
		for j = 1, #p - 1, 2 do
			if p[j] < x1 then x1 = p[j] end; if p[j] > x2 then x2 = p[j] end
			if p[j + 1] < y1 then y1 = p[j + 1] end; if p[j + 1] > y2 then y2 = p[j + 1] end
		end
	end
	if x1 == math.huge then return nil end
	return { x1, y1, x2, y2 }
end

-- the pictures for this file (read once, then kept in memory)
function T:Pics(moho)
	local path = self:PicPath(moho) or "(unsaved)"
	if self.pics and self.picsPath == path then return self.pics end
	self.pics, self.picsPath, self.picsDirty, self.picFail = {}, path, false, {}
	if path == "(unsaved)" then return self.pics end
	pcall(function()
		local fh = io.open(path, "r")
		if not fh then return end
		local cur, key = nil, nil
		local current = false       -- only files written by this picture format are used
		for line in fh:lines() do
			local tag = line:sub(1, 1)
			if tag == "V" then current = (line:match("^V%s+(%d+)") == "2")
			elseif not current then
				-- a file from an older build: skip it; its pictures are taken again
			elseif tag == "F" then
				key = line:match("^F%s+(%S+)"); cur = { bones = {}, items = {}, t = tonumber(line:match("^F%s+%S+%s+(%d+)")) or 0 }
			elseif cur and tag == "B" then
				local nums, name = line:match("^B%s+([^\t]*)\t(.*)$")
				local n = numbers(nums or "")
				if #n >= 8 then
					cur.bones[#cur.bones + 1] = { i = n[1], par = n[2], ctrl = n[3] == 1, pin = n[4] == 1,
						x1 = n[5], y1 = n[6], x2 = n[7], y2 = n[8], name = name or "" }
				end
			elseif cur and tag == "P" then
				local n = numbers(line:sub(2))
				local pts = {}
				for j = 5, #n do pts[#pts + 1] = n[j] end
				if #pts >= 6 then cur.items[#cur.items + 1] = { fill = true, r = n[1], g = n[2], b = n[3], a = n[4], pts = pts } end
			elseif cur and tag == "L" then
				local n = numbers(line:sub(2))
				local pts = {}
				for j = 7, #n do pts[#pts + 1] = n[j] end
				if #pts >= 4 then cur.items[#cur.items + 1] = { r = n[1], g = n[2], b = n[3], a = n[4], w = n[5], closed = n[6] == 1, pts = pts } end
			elseif cur and tag == "E" then
				cur.box = boxOf(cur)
				if key then self.pics[key] = cur end
				cur, key = nil, nil
			end
		end
		fh:close()
	end)
	return self.pics
end

function T:SavePics(moho)
	local path = self:PicPath(moho)
	if not path or not self.pics then return false end
	-- keep the pictures of fages that exist now, plus the 30 most recent others
	local keep, others = {}, {}
	for _, p in ipairs(self.pages or {}) do
		if not p.ref then pcall(function() keep[self:SigKey(moho, p.frame)] = true end) end
	end
	for key, shot in pairs(self.pics) do if not keep[key] then others[#others + 1] = { key, shot.t or 0 } end end
	table.sort(others, function(a, b) return a[2] > b[2] end)
	for j = 1, math.min(30, #others) do keep[others[j][1]] = true end
	local ok = pcall(function()
		local out = { "# Flipbook fage pictures (display only). Delete this file and they are taken again.",
			"# last picture: " .. tostring(self.picLog or "-"),
			"# last drawing problem: " .. tostring(self.picErr or "none"),
			"# previous Moho session's last step (" .. tostring(self.Version and self:Version() or "?") .. "): " .. tostring(self.prevSession or "-"),
			"V 2" }
		for key, shot in pairs(self.pics) do
			if keep[key] then
				out[#out + 1] = string.format("F %s %d", key, shot.t or 0)
				for _, b in ipairs(shot.bones or {}) do
					out[#out + 1] = string.format("B %d %d %d %d %.4f %.4f %.4f %.4f\t%s", b.i, b.par or -1, b.ctrl and 1 or 0,
						b.pin and 1 or 0, b.x1, b.y1, b.x2, b.y2, b.name or "")
				end
				for _, it in ipairs(shot.items or {}) do
					local p = {}
					for j = 1, #it.pts do p[j] = string.format("%.4f", it.pts[j]) end
					if it.fill then
						out[#out + 1] = string.format("P %d %d %d %d ", it.r, it.g, it.b, it.a) .. table.concat(p, " ")
					else
						out[#out + 1] = string.format("L %d %d %d %d %.5f %d ", it.r, it.g, it.b, it.a, it.w or 0, it.closed and 1 or 0) .. table.concat(p, " ")
					end
				end
				out[#out + 1] = "E"
			else
				self.pics[key] = nil
			end
		end
		local fh = assert(io.open(path, "w")); fh:write(table.concat(out, "\n") .. "\n"); fh:close()
	end)
	if ok then self.picsDirty = false; self.picsSavedAt = os.clock() end
	return ok
end

-- Moho colours arrive either as 0..255 or as 0..1; hand back 0..255
local function rgba255(c)
	local r, g, b, a = c.r or 0, c.g or 0, c.b or 0, c.a
	if a == nil then a = 255 end
	local frac = (r % 1 ~= 0) or (g % 1 ~= 0) or (b % 1 ~= 0) or (a % 1 ~= 0)
	if r <= 1 and g <= 1 and b <= 1 and a <= 1 and (frac or a == 1) then r, g, b, a = r * 255, g * 255, b * 255, a * 255 end
	local function cl(v) return math.max(0, math.min(255, math.floor(v + 0.5))) end
	return cl(r), cl(g), cl(b), cl(a)
end

-- drop points that don't change the outline by more than tol (Ramer-Douglas-Peucker)
local function simplify(pts, tol, closed)
	local n = #pts / 2
	if n <= (closed and 4 or 2) then return pts end
	local keep = {}
	local function rdp(a, b)
		local ax, ay, bx, by = pts[2 * a - 1], pts[2 * a], pts[2 * b - 1], pts[2 * b]
		local dx, dy = bx - ax, by - ay
		local L2 = dx * dx + dy * dy
		local worst, wi = -1, nil
		for j = a + 1, b - 1 do
			local px, py = pts[2 * j - 1], pts[2 * j]
			local d
			if L2 < 1e-18 then d = math.sqrt((px - ax) ^ 2 + (py - ay) ^ 2)
			else
				local t = math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2))
				d = math.sqrt((px - (ax + t * dx)) ^ 2 + (py - (ay + t * dy)) ^ 2)
			end
			if d > worst then worst, wi = d, j end
		end
		if wi and worst > tol then keep[wi] = true; rdp(a, wi); rdp(wi, b) end
	end
	keep[1], keep[n] = true, true
	if closed then
		-- split at the point furthest from the first, so a closed outline can't collapse to a line
		local far, fi = -1, nil
		for j = 2, n - 1 do
			local d = (pts[2 * j - 1] - pts[1]) ^ 2 + (pts[2 * j] - pts[2]) ^ 2
			if d > far then far, fi = d, j end
		end
		if fi then keep[fi] = true; rdp(1, fi); rdp(fi, n) else rdp(1, n) end
	else
		rdp(1, n)
	end
	local out = {}
	for j = 1, n do if keep[j] then out[#out + 1] = pts[2 * j - 1]; out[#out + 1] = pts[2 * j] end end
	if closed and #out >= 8 then
		-- the start/end of a closed outline is an arbitrary point: drop it if it sits on a straight run
		local m = #out / 2
		local function offLine(px, py, ax, ay, bx, by)
			local dx, dy = bx - ax, by - ay
			local L2 = dx * dx + dy * dy
			if L2 < 1e-18 then return math.sqrt((px - ax) ^ 2 + (py - ay) ^ 2) end
			local t = math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / L2))
			return math.sqrt((px - (ax + t * dx)) ^ 2 + (py - (ay + t * dy)) ^ 2)
		end
		if offLine(out[2 * m - 1], out[2 * m], out[2 * m - 3], out[2 * m - 2], out[1], out[2]) <= tol then
			out[#out] = nil; out[#out] = nil; m = m - 1
		end
		if m >= 4 and offLine(out[1], out[2], out[2 * m - 1], out[2 * m], out[3], out[4]) <= tol then
			table.remove(out, 1); table.remove(out, 1)
		end
	end
	return out
end

-- cut a simple polygon into triangles (ear clipping); returns vertex numbers, three per triangle.
-- Every fill is drawn as triangles because a triangle is always filled correctly, whatever
-- Moho does with outlines that fold back on themselves.
T._triangulate = function(pts)
	local n = #pts / 2
	local tris = {}
	if n < 3 then return tris end
	local idx = {}
	local area = 0
	for j = 1, n do
		local j2 = j % n + 1
		area = area + pts[2 * j - 1] * pts[2 * j2] - pts[2 * j2 - 1] * pts[2 * j]
	end
	if area >= 0 then for j = 1, n do idx[j] = j end else for j = 1, n do idx[j] = n + 1 - j end end
	local function X(i) return pts[2 * i - 1] end
	local function Y(i) return pts[2 * i] end
	local function cross(a, b, c) return (X(b) - X(a)) * (Y(c) - Y(a)) - (Y(b) - Y(a)) * (X(c) - X(a)) end
	local guard = 0
	while #idx > 3 and guard < 4000 do
		guard = guard + 1
		local m = #idx
		local cut = nil
		for i = 1, m do
			local a, b, c = idx[(i - 2) % m + 1], idx[i], idx[i % m + 1]
			if cross(a, b, c) > 1e-14 then
				local ear = true
				for j = 1, m do
					local p = idx[j]
					if p ~= a and p ~= b and p ~= c then
						if cross(a, b, p) >= 0 and cross(b, c, p) >= 0 and cross(c, a, p) >= 0 then ear = false; break end
					end
				end
				if ear then cut = i; tris[#tris + 1] = a; tris[#tris + 1] = b; tris[#tris + 1] = c; break end
			end
		end
		if cut then table.remove(idx, cut)
		else
			-- no clean ear (an outline that crosses itself): fan what is left and stop
			for i = 2, #idx - 1 do tris[#tris + 1] = idx[1]; tris[#tris + 1] = idx[i]; tris[#tris + 1] = idx[i + 1] end
			idx = {}
		end
	end
	if #idx == 3 then tris[#tris + 1] = idx[1]; tris[#tris + 1] = idx[2]; tris[#tris + 1] = idx[3] end
	return tris
end

T._simplify = simplify   -- for tests

-- F-2.2: layer masks. A masked layer is shown only inside the outlines of the group's mask.
-- Clipping is done against each mask outline's convex hull (exact for the usual oval or round
-- mask such as an eye white; slightly generous for a mask with dents).
T._hull = function(pts)            -- convex hull, counter-clockwise, as x,y,x,y,...
	local P = {}
	for j = 1, #pts - 1, 2 do P[#P + 1] = { pts[j], pts[j + 1] } end
	table.sort(P, function(a, b) if a[1] == b[1] then return a[2] < b[2] end return a[1] < b[1] end)
	if #P < 3 then return nil end
	local function cr(o, a, b) return (a[1] - o[1]) * (b[2] - o[2]) - (a[2] - o[2]) * (b[1] - o[1]) end
	local H = {}
	for i = 1, #P do
		while #H >= 2 and cr(H[#H - 1], H[#H], P[i]) <= 0 do H[#H] = nil end
		H[#H + 1] = P[i]
	end
	local lower = #H + 1
	for i = #P - 1, 1, -1 do
		while #H >= lower and cr(H[#H - 1], H[#H], P[i]) <= 0 do H[#H] = nil end
		H[#H + 1] = P[i]
	end
	H[#H] = nil
	if #H < 3 then return nil end
	local out = {}
	for _, q in ipairs(H) do out[#out + 1] = q[1]; out[#out + 1] = q[2] end
	return out
end
T._clipPoly = function(pts, hull)   -- the part of outline pts inside the convex hull (Sutherland-Hodgman)
	local out = pts
	local hn = #hull / 2
	for e = 1, hn do
		local e2 = e % hn + 1
		local ax, ay, bx, by = hull[2 * e - 1], hull[2 * e], hull[2 * e2 - 1], hull[2 * e2]
		local inp = out
		out = {}
		local n = #inp / 2
		if n == 0 then break end
		local function side(x, y) return (bx - ax) * (y - ay) - (by - ay) * (x - ax) end
		local px, py = inp[2 * n - 1], inp[2 * n]
		local ps = side(px, py)
		for j = 1, n do
			local cx, cy = inp[2 * j - 1], inp[2 * j]
			local cs = side(cx, cy)
			if (cs >= 0) ~= (ps >= 0) then
				local t = ps / (ps - cs)
				out[#out + 1] = px + (cx - px) * t; out[#out + 1] = py + (cy - py) * t
			end
			if cs >= 0 then out[#out + 1] = cx; out[#out + 1] = cy end
			px, py, ps = cx, cy, cs
		end
	end
	return out
end
T._inHull = function(x, y, hull)
	local hn = #hull / 2
	for e = 1, hn do
		local e2 = e % hn + 1
		local ax, ay, bx, by = hull[2 * e - 1], hull[2 * e], hull[2 * e2 - 1], hull[2 * e2]
		if (bx - ax) * (y - ay) - (by - ay) * (x - ax) < 0 then return false end
	end
	return true
end
-- pieces (fills and strokes) cut down to what lies inside the mask outlines
T._clipItems = function(items, mask)
	local out = {}
	for _, it in ipairs(items) do
		if it.fill then
			for _, hull in ipairs(mask) do
				local p = T._clipPoly(it.pts, hull)
				if #p >= 6 then out[#out + 1] = { fill = true, r = it.r, g = it.g, b = it.b, a = it.a, pts = p, closed = true } end
			end
		else
			-- a stroke: keep the runs of points that are inside the mask
			local p = it.pts
			local n = #p / 2
			local run = {}
			local function flush()
				if #run >= 4 then out[#out + 1] = { r = it.r, g = it.g, b = it.b, a = it.a, w = it.w, closed = false, pts = run } end
				run = {}
			end
			local total = it.closed and n + 1 or n
			for j = 1, total do
				local jj = (j - 1) % n + 1
				local x, y = p[2 * jj - 1], p[2 * jj]
				local inside = false
				for _, hull in ipairs(mask) do if T._inHull(x, y, hull) then inside = true; break end end
				if inside then run[#run + 1] = x; run[#run + 1] = y else flush() end
			end
			flush()
		end
	end
	return out
end

-- every bone's true position right now, in world space (the document must be on the frame)
function T:GrabBones(moho)
	local list = {}
	local skel = moho:Skeleton()
	if skel == nil then return list end
	local frame = moho.frame
	local bm = nil
	pcall(function() bm = LM.Matrix:new_local(); moho.layer:GetFullTransform(frame, bm, nil) end)
	local ctrl = self:ControlBonesNow(moho, skel)
	for i = 0, skel:CountBones() - 1 do
		pcall(function()
			local b = skel:Bone(i)
			local a, t = LM.Vector2:new_local(), LM.Vector2:new_local()
			local pin = false
			pcall(function() pin = b:IsZeroLength() end)
			a:Set(0, 0); t:Set(pin and 0 or b.fLength, 0)
			local mm = (frame == 0) and b.fRestMatrix or b.fMovedMatrix
			mm:Transform(a); mm:Transform(t)
			if bm then bm:Transform(a); bm:Transform(t) end
			local nm = ""; pcall(function() nm = b:Name() end)
			local par = -1; pcall(function() par = b.fParent end)
			list[#list + 1] = { i = i, par = par or -1, x1 = a.x, y1 = a.y, x2 = t.x, y2 = t.y, name = nm,
				ctrl = ctrl[i] and true or false, pin = pin }
		end)
	end
	return list
end

-- the picture itself: bones + every visible vector shape inside the bone layer, as it stands now
function T:GrabShot(moho)
	local t0 = os.clock()
	local frame = moho.frame
	trace("taking a picture, frame " .. tostring(frame))
	local shot = { bones = {}, items = {}, t = os.time() }
	local log = { layers = 0, vec = 0, shapes = 0, err = nil }
	pcall(function() shot.bones = self:GrabBones(moho) end)
	local raw = {}
	local sink = raw          -- where grabVector puts pieces; swapped while a masked layer is read
	local function note(e) if not log.err then log.err = tostring(e):gsub("^.*[\\/]", ""):sub(1, 120) end end

	local function grabVector(layer)
		local vl = moho:LayerAsVector(layer)
		if vl == nil then return end
		local mesh = vl:Mesh()
		if mesh == nil then return end
		log.vec = log.vec + 1
		local lname = "?"
		pcall(function() lname = layer:Name() end)
		trace("taking a picture, frame " .. tostring(frame) .. ", layer " .. tostring(lname))
		local m = LM.Matrix:new_local()
		layer:GetFullTransform(frame, m, nil)
		local o, u = LM.Vector2:new_local(), LM.Vector2:new_local()
		o:Set(0, 0); u:Set(1, 0); m:Transform(o); m:Transform(u)
		local lsc = math.sqrt((u.x - o.x) ^ 2 + (u.y - o.y) ^ 2)
		-- stacking order, bottom first (the animated order when the layer uses one)
		local order = {}
		local n = mesh:CountShapes()
		pcall(function()
			local ch = shapeOrderChannel(moho, layer)
			if ch == nil then return end
			local v = ch:GetValue(frame)
			local s = type(v) == "string" and v or nil
			if s == nil then pcall(function() s = v:Buffer() end) end
			if s == nil then return end
			local seen, list = {}, {}
			for id in s:gmatch("[^|]+") do
				local sid = tonumber(id)
				if sid and not seen[sid] then
					seen[sid] = true
					local sh = mesh:ShapeByID(sid)
					if sh then list[#list + 1] = sh end
				end
			end
			if #list == n then order = list end
		end)
		if #order == 0 then for i = 0, n - 1 do order[#order + 1] = mesh:Shape(i) end end
		local v2 = LM.Vector2:new_local()
		for _, shape in ipairs(order) do
			local okS, errS = pcall(function()
				if shape.fHidden then return end
				local hasFill, hasLine = shape.fHasFill, shape.fHasOutline
				if not hasFill and not hasLine then return end
				log.shapes = log.shapes + 1
				-- sample every edge of the shape along its real (deformed) curve
				local edges = {}
				for e = 0, shape:CountEdges() - 1 do
					local c, sg = -1, -1
					local ok1 = pcall(function() c, sg = shape:GetEdge(e, c, sg) end)
					if not ok1 or c == nil or c < 0 then c, sg = shape:GetEdge(e) end
					local curve = mesh:Curve(c)
					local p0, p1 = curve:GetSegmentRange(sg)
					local steps = 5
					local pts = {}
					for sI = 0, steps do
						local loc = curve:GetPercentLocation(p0 + (p1 - p0) * sI / steps)
						v2:Set(loc.x, loc.y); m:Transform(v2)
						pts[#pts + 1] = v2.x; pts[#pts + 1] = v2.y
					end
					edges[#edges + 1] = pts
				end
				if #edges == 0 then return end
				-- join the edges end to end into outlines
				local used, chains = {}, {}
				local eps2 = 1e-9
				local function near(ax, ay, bx, by) return (ax - bx) ^ 2 + (ay - by) ^ 2 < eps2 end
				for i = 1, #edges do
					if not used[i] then
						used[i] = true
						local ch = {}
						for j = 1, #edges[i] do ch[j] = edges[i][j] end
						local grew = true
						while grew do
							grew = false
							local tx, ty = ch[#ch - 1], ch[#ch]
							if #ch >= 6 and near(tx, ty, ch[1], ch[2]) then break end
							for j = 1, #edges do
								if not used[j] then
									local ej = edges[j]
									if near(ej[1], ej[2], tx, ty) then
										for q = 3, #ej do ch[#ch + 1] = ej[q] end
										used[j] = true; grew = true; break
									elseif near(ej[#ej - 1], ej[#ej], tx, ty) then
										for q = #ej - 3, 1, -2 do ch[#ch + 1] = ej[q]; ch[#ch + 1] = ej[q + 1] end
										used[j] = true; grew = true; break
									end
								end
							end
						end
						local closed = #ch >= 8 and near(ch[#ch - 1], ch[#ch], ch[1], ch[2])
						if closed then ch[#ch] = nil; ch[#ch] = nil end
						chains[#chains + 1] = { pts = ch, closed = closed }
					end
				end
				-- colours (a style applied to the shape wins where it defines them)
				local fr, fg, fb, fa = 128, 128, 128, 255
				local lr, lg, lb, la = 0, 0, 0, 255
				local lw = 0
				pcall(function() fr, fg, fb, fa = rgba255(shape.fMyStyle.fFillCol.value) end)
				pcall(function() lr, lg, lb, la = rgba255(shape.fMyStyle.fLineCol.value) end)
				pcall(function() lw = shape.fMyStyle.fLineWidth end)
				pcall(function()
					local st = shape.fInheritedStyle
					if st == nil then return end
					if st.fDefineFillCol then fr, fg, fb, fa = rgba255(st.fFillCol.value) end
					if st.fDefineLineCol then lr, lg, lb, la = rgba255(st.fLineCol.value) end
					if st.fDefineLineWidth then lw = st.fLineWidth end
				end)
				for _, chn in ipairs(chains) do
					if hasFill and fa > 8 and #chn.pts >= 6 and (chn.closed or #chains == 1) then
						sink[#sink + 1] = { fill = true, r = fr, g = fg, b = fb, a = fa, pts = chn.pts, closed = true }
					end
					if hasLine and la > 8 and #chn.pts >= 4 then
						sink[#sink + 1] = { r = lr, g = lg, b = lb, a = la, w = (lw or 0) * lsc, pts = chn.pts, closed = chn.closed }
					end
				end
			end)
			if not okS then note(errS) end
		end
	end

	local function shown(layer)
		local v = true
		pcall(function() v = layer:IsVisible() end)
		if v then pcall(function() if layer.fVisibility.value == false then v = false end end) end
		if v then pcall(function() if layer:IsEditOnly() then v = false end end) end   -- "don't render" layers (control icons)
		return v
	end
	local function walk(layer, depth)
		if depth > 12 or not shown(layer) then return end
		log.layers = log.layers + 1
		local lt = -1
		pcall(function() lt = layer:LayerType() end)
		if lt == MOHO.LT_VECTOR then
			local ok, e = pcall(grabVector, layer)
			if not ok then note(e) end
		elseif lt == MOHO.LT_SWITCH then
			local g = moho:LayerAsGroup(layer)
			if g == nil then return end
			local want = nil
			pcall(function() want = moho:LayerAsSwitch(layer):SwitchValues().value:Buffer() end)
			if want == nil then pcall(function() want = tostring(moho:LayerAsSwitch(layer):SwitchValues():GetValue(frame)) end) end
			local pick = nil
			for i = 0, g:CountLayers() - 1 do
				local c = g:Layer(i)
				local nm = nil
				pcall(function() nm = c:Name() end)
				if nm == want then pick = c end
			end
			if pick == nil and g:CountLayers() > 0 then pick = g:Layer(g:CountLayers() - 1) end
			if pick then
				-- the switch shows one child whatever that child's own eye says
				local lt2 = -1
				pcall(function() lt2 = pick:LayerType() end)
				log.layers = log.layers + 1
				if lt2 == MOHO.LT_VECTOR then local ok, e = pcall(grabVector, pick); if not ok then note(e) end
				else
					local g2 = nil
					pcall(function() g2 = moho:LayerAsGroup(pick) end)
					if g2 then for i = 0, g2:CountLayers() - 1 do walk(g2:Layer(i), depth + 1) end end
				end
			end
		elseif lt == MOHO.LT_GROUP or lt == MOHO.LT_BONE then
			local g = moho:LayerAsGroup(layer)
			if g == nil then return end
			local n = g:CountLayers()
			-- bottom layer first; with animated layer order, ask Moho for the order at this frame
			local list = {}
			local ordered = false
			pcall(function() ordered = g:IsLayerOrderingEnabled() end)
			if ordered then
				pcall(function()
					local tmp = {}
					for i = 0, n - 1 do
						local l = g:LayerByDepth(i)
						if l == nil then return end
						tmp[#tmp + 1] = l
					end
					if #tmp == n then list = tmp end
				end)
			end
			if #list == 0 then for i = 0, n - 1 do list[#list + 1] = g:Layer(i) end end
			-- group masking: the mask is built up from the bottom layer; nil = everything shows
			local gm = nil
			pcall(function() gm = g:GetGroupMask() end)
			local masking = (gm ~= nil and gm ~= MOHO.GROUP_MASK_NONE)
			local mask = nil
			if masking and gm == MOHO.GROUP_MASK_HIDE_ALL then mask = {} end
			local MM_MASKED, MM_NOT = MOHO.MM_MASKED or 0, MOHO.MM_NOTMASKED or 1
			local MM_ADD, MM_SUB, MM_CLR = MOHO.MM_ADD_MASK or 2, MOHO.MM_SUB_MASK or 3, MOHO.MM_CLEAR_ADD_MASK or 4
			local MM_ADD_INV, MM_CLR_INV = MOHO.MM_ADD_MASK_INVIS or 5, MOHO.MM_CLEAR_ADD_MASK_INVIS or 6
			for _, l in ipairs(list) do
				local mode = MM_NOT
				if masking then pcall(function() mode = l:MaskingMode() end) end
				if not masking or mode == MM_NOT then
					walk(l, depth + 1)
				else
					-- read this layer's pieces aside, then decide what the mask does with them
					local keep = sink
					local got = {}
					sink = got
					local okL, eL = pcall(walk, l, depth + 1)
					sink = keep
					if not okL then note(eL) end
					if mode == MM_ADD or mode == MM_ADD_INV or mode == MM_CLR or mode == MM_CLR_INV then
						if mode == MM_CLR or mode == MM_CLR_INV then mask = {} end
						if mask ~= nil then
							for _, it in ipairs(got) do
								if it.fill then
									local h = T._hull(it.pts)
									if h then mask[#mask + 1] = h end
								end
							end
						end
						if mode == MM_ADD or mode == MM_CLR then for _, it in ipairs(got) do sink[#sink + 1] = it end end
						log.masks = (log.masks or 0) + 1
					elseif mode == MM_SUB then
						log.masks = (log.masks or 0) + 1      -- subtracting from a mask is not worked out; the layer itself is invisible
					else
						-- "mask this layer": only what lies inside the mask shows
						if mask == nil then
							for _, it in ipairs(got) do sink[#sink + 1] = it end
						else
							for _, it in ipairs(T._clipItems(got, mask)) do sink[#sink + 1] = it end
						end
					end
				end
			end
		end
	end
	local okW, errW = pcall(function()
		local g = moho:LayerAsGroup(moho.layer)
		if g == nil then return end
		for i = 0, g:CountLayers() - 1 do walk(g:Layer(i), 1) end
	end)
	if not okW then note(errW) end

	-- size of the whole figure, then thin the outlines to what a tile can show
	local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
	for _, it in ipairs(raw) do
		local p = it.pts
		for j = 1, #p - 1, 2 do
			if p[j] < x1 then x1 = p[j] end; if p[j] > x2 then x2 = p[j] end
			if p[j + 1] < y1 then y1 = p[j + 1] end; if p[j + 1] > y2 then y2 = p[j + 1] end
		end
	end
	local total = 0
	if x1 ~= math.huge then
		local diag = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
		local tol = diag / 260
		for pass = 1, 5 do
			shot.items, total = {}, 0
			for _, it in ipairs(raw) do
				local p = simplify(it.pts, tol, it.closed)
				-- skip anything too small to see
				local ax, ay, bx, by = math.huge, math.huge, -math.huge, -math.huge
				for j = 1, #p - 1, 2 do
					ax = math.min(ax, p[j]); bx = math.max(bx, p[j]); ay = math.min(ay, p[j + 1]); by = math.max(by, p[j + 1])
				end
				if (bx - ax) + (by - ay) > diag / 110 and #p >= (it.fill and 6 or 4) then
					shot.items[#shot.items + 1] = { fill = it.fill, r = it.r, g = it.g, b = it.b, a = it.a, w = it.w, closed = it.closed, pts = p }
					total = total + #p / 2
				end
			end
			if total <= 1400 then break end
			tol = tol * 1.7
		end
	end
	shot.box = boxOf(shot)
	trace("picture taken")
	self.picLog = string.format("frame %d, layers %d, vector layers %d, shapes %d, mask layers %d, pieces %d, points %d, bones %d, %.0f ms%s",
		frame, log.layers, log.vec, log.shapes, log.masks or 0, #shot.items, total, #shot.bones, (os.clock() - t0) * 1000,
		log.err and (", first error: " .. log.err) or "")
	return shot
end

-- keep a picture for the fage at frame f (its pose is the key, so copies of a pose share it)
function T:StoreShot(moho, f, shot)
	if not shot then return end
	local pics = self:Pics(moho)
	self.sigCache = self.sigCache or {}
	self.sigCache[f] = nil
	local key = self:SigKey(moho, f)
	pics[key] = shot
	self.picsDirty = true
end

-- the playhead is resting on a real fage that has no picture: take one. Called when Moho updates
-- the tool (frame change, after a click or a button), never from the drawing routine.
function T:TryShoot(moho)
	if not self.showPoses or self.wfEdit or self.mouseIsDown or self.drag ~= nil then return end
	local playing = false
	pcall(function() playing = moho:IsPlaying() end)
	if playing then return end
	pcall(function()
		local i0, ex = self:CurrentIndex(moho.frame)
		local p0 = ex and self.pages[i0] or nil
		if p0 and not p0.ref and (p0.star or p0.breakdown) then
			self.sigCache = self.sigCache or {}
			self.sigCache[p0.frame] = nil
			local key = self:SigKey(moho, p0.frame)
			local pics = self:Pics(moho)
			if pics[key] == nil and not self.picFail[key] then
				self.picFail[key] = true          -- one try per pose
				local shot = self:GrabShot(moho)
				if shot and (#shot.items > 0 or #shot.bones > 0) then pics[key] = shot; self.picsDirty = true; self.segCache = {} end
			end
		end
		if self.picsDirty and (os.clock() - (self.picsSavedAt or 0)) > 2 then
			trace("saving pictures")
			self:SavePics(moho)
		end
	end)
	trace("idle")
end

-- Refresh Preview Images (26 Nov, Doug; was "Retake all pictures"): visit every fage once, take its picture, come back.
-- Reached from the bar's recycle button, Fix > Refresh Preview Images and Settings > FAGE PICTURES.
function T:RefreshPreviewImages(moho)
	self:ReadPages(moho)
	local here = moho.frame
	local n = 0
	for _, p in ipairs(self.pages or {}) do
		if not p.ref then
			pcall(function()
				moho:SetCurFrame(p.frame)
				local shot = self:GrabShot(moho)
				self:StoreShot(moho, p.frame, shot)
				n = n + 1
			end)
		end
	end
	pcall(function() moho:SetCurFrame(here) end)
	self:SavePics(moho)
	self.segCache = {}
	self.note = n .. " PREVIEW IMAGES REFRESHED"; self.noteFrame = here
	moho:UpdateUI()
end

-- the bones of the fage at frame f: exact from its picture when there is one; otherwise worked
-- out from the keys (which cannot follow IK, targets or smart bones), then placed with the
-- bone layer's own position, turn and flip at that frame
function T:RawBones(moho, f)
	local shot = nil
	pcall(function() shot = self:Pics(moho)[self:SigKey(moho, f)] end)
	if shot and shot.bones and #shot.bones > 0 then return shot.bones, true end
	local skel = moho:Skeleton()
	if skel == nil then return {}, false end
	local n = skel:CountBones()
	local W = {}
	local function world(i)
		if W[i] then return W[i] end
		local b = skel:Bone(i)
		local px, py = 0, 0
		pcall(function() local v = b.fAnimPos:GetValue(f); px, py = v.x, v.y end)
		local a = 0
		pcall(function() a = b.fAnimAngle:GetValue(f) end)
		local sc = 1
		pcall(function() sc = b.fAnimScale:GetValue(f) end)
		local len = 0
		pcall(function() len = b.fLength end)
		local par = -1
		pcall(function() par = b.fParent end)
		local w
		if par ~= nil and par >= 0 and par < n and par ~= i then
			local P = world(par)
			local c, s2 = math.cos(P.a), math.sin(P.a)
			w = { x = P.x + px * c - py * s2, y = P.y + px * s2 + py * c, a = P.a + a, par = par }
		else
			w = { x = px, y = py, a = a, par = -1 }
		end
		w.len = len * (sc or 1)
		w.tx, w.ty = w.x + math.cos(w.a) * w.len, w.y + math.sin(w.a) * w.len
		W[i] = w
		return w
	end
	local ctrl = self:ControlBones(moho, skel)
	local bm = nil
	pcall(function() bm = LM.Matrix:new_local(); moho.layer:GetFullTransform(f, bm, nil) end)
	local list = {}
	for i = 0, n - 1 do
		local ok, w = pcall(world, i)
		if ok and w then
			local name = ""; pcall(function() name = skel:Bone(i):Name() end)
			local x1, y1, x2, y2 = w.x, w.y, w.tx, w.ty
			if bm then
				pcall(function()
					local a, t = LM.Vector2:new_local(), LM.Vector2:new_local()
					a:Set(x1, y1); t:Set(x2, y2); bm:Transform(a); bm:Transform(t)
					x1, y1, x2, y2 = a.x, a.y, t.x, t.y
				end)
			end
			list[#list + 1] = { i = i, par = w.par, x1 = x1, y1 = y1, x2 = x2, y2 = y2, name = name,
				ctrl = ctrl[i] and true or false, pin = (w.len or 0) < 1e-6 }
		end
	end
	return list, false
end

-- left / right from a bone's name: -1 = left, 1 = right, 0 = neither
local function sideOfName(name)
	if name:match("[_%.%s%-][Ll]$") or name:match("^[Ll][_%.%s%-]") or name:lower():find("left", 1, true) then return -1 end
	if name:match("[_%.%s%-][Rr]$") or name:match("^[Rr][_%.%s%-]") or name:lower():find("right", 1, true) then return 1 end
	return 0
end

-- raw bones -> what is drawn, after this file's stick-figure settings (hide, move, turn, icons)
function T:WireSegs(moho, raw, all)
	local wf = self:WireSettings(moho)
	local byI, kids, roots = {}, {}, {}
	for _, b in ipairs(raw) do byI[b.i] = b end
	for _, b in ipairs(raw) do
		local p = byI[b.par]
		if p and p ~= b then kids[p.i] = kids[p.i] or {}; table.insert(kids[p.i], b) else roots[#roots + 1] = b end
	end
	local segs = {}
	local function go(b, A, depth, side)
		local bx, by = A[1] * b.x1 + A[3] * b.y1 + A[5], A[2] * b.x1 + A[4] * b.y1 + A[6]
		local A2 = A
		local nd = wf.nudge[b.name]
		if nd then A2 = { A[1], A[2], A[3], A[4], A[5] + nd[1], A[6] + nd[2] }; bx, by = bx + nd[1], by + nd[2] end
		local rt = wf.rot[b.name]
		if rt and rt ~= 0 then
			local c, s = math.cos(math.rad(rt)), math.sin(math.rad(rt))
			A2 = { c * A2[1] - s * A2[2], s * A2[1] + c * A2[2], c * A2[3] - s * A2[4], s * A2[3] + c * A2[4],
				c * (A2[5] - bx) - s * (A2[6] - by) + bx, s * (A2[5] - bx) + c * (A2[6] - by) + by }
		end
		local tx, ty = A2[1] * b.x2 + A2[3] * b.y2 + A2[5], A2[2] * b.x2 + A2[4] * b.y2 + A2[6]
		local sd = sideOfName(b.name)
		if sd == 0 then sd = side end
		local on = (self.showCtrl or not b.ctrl or wf.show[b.name]) and not wf.hide[b.name]
		if on or all then
			local icon = wf.icon[b.name]
			if icon == nil and b.name:lower():find("head", 1, true) then icon = "head" end
			if icon == "none" then icon = nil end
			segs[#segs + 1] = { bx, by, tx, ty, name = b.name, on = on and true or false, ctrl = b.ctrl, depth = depth, side = sd,
				icon = icon, isz = wf.isz[b.name] or 1, pin = b.pin, head = (icon == "head") }
		end
		if depth < 60 then for _, c in ipairs(kids[b.i] or {}) do go(c, A2, depth + 1, sd) end end
	end
	for _, r in ipairs(roots) do go(r, { 1, 0, 0, 1, 0, 0 }, 0, 0) end
	-- the whole figure turned / mirrored
	local fr, fl = wf.figRot or 0, wf.figFlip
	if fr ~= 0 or fl then
		local c, s = math.cos(math.rad(fr)), math.sin(math.rad(fr))
		for _, q in ipairs(segs) do
			for e = 1, 3, 2 do
				local x, y = q[e], q[e + 1]
				if fl then x = -x end
				q[e], q[e + 1] = c * x - s * y, s * x + c * y
			end
			if fl then q.side = -(q.side or 0) end
		end
	end
	return segs
end

-- live = true reads the bones as they stand right now (the editor); otherwise the fage's own
function T:PoseSegments(moho, f, all, live)
	local raw = nil
	if live then pcall(function() raw = self:GrabBones(moho) end) end
	if raw == nil or #raw == 0 then raw = self:RawBones(moho, f) end
	return self:WireSegs(moho, raw, all)
end

-- ---------- drawing figures (tiles and the editor share these) ----------
local SIDE_L, SIDE_R = { 216, 58, 54 }, { 44, 158, 86 }   -- left = red, right = green
local triV = nil
local function fillPoly(g, xy)          -- a convex outline, x,y,x,y,...
	local n = #xy / 2
	if n < 3 then return end
	g:BeginShape()
	for j = 1, n do
		local j2 = j % n + 1
		g:AddLine(V(xy[2 * j - 1], xy[2 * j]), V(xy[2 * j2 - 1], xy[2 * j2]))
	end
	g:EndShape()
end

-- the icon bank: a shape that stands for a bone. (ux,uy) = the bone's direction on screen.
local function drawIcon(g, kind, cx, cy, ux, uy, R)
	local vx, vy = -uy, ux
	local function P(u, v) return cx + (ux * u + vx * v) * R, cy + (uy * u + vy * v) * R end
	if kind == "circle" then
		g:FillCirclePixelRadius(V(cx, cy), R * 0.86)
	elseif kind == "rect" then
		local xy = {}
		for _, c in ipairs({ { 1, 0.62 }, { 1, -0.62 }, { -1, -0.62 }, { -1, 0.62 } }) do
			local x, y = P(c[1], c[2]); xy[#xy + 1] = x; xy[#xy + 1] = y
		end
		fillPoly(g, xy)
	elseif kind == "tri" then
		local xy = {}
		for _, c in ipairs({ { 1.05, 0 }, { -0.75, 0.9 }, { -0.75, -0.9 } }) do
			local x, y = P(c[1], c[2]); xy[#xy + 1] = x; xy[#xy + 1] = y
		end
		fillPoly(g, xy)
	elseif kind == "star" then
		local inner, tips = {}, {}
		for j = 0, 4 do
			local a1, a2 = math.rad(j * 72), math.rad(j * 72 + 36)
			tips[j + 1] = { P(1.1 * math.cos(a1), 1.1 * math.sin(a1)) }
			inner[j + 1] = { P(0.46 * math.cos(a2), 0.46 * math.sin(a2)) }
		end
		local xy = {}
		for j = 1, 5 do xy[#xy + 1] = inner[j][1]; xy[#xy + 1] = inner[j][2] end
		fillPoly(g, xy)
		for j = 1, 5 do
			local prev = inner[(j - 2) % 5 + 1]
			fillPoly(g, { prev[1], prev[2], tips[j][1], tips[j][2], inner[j][1], inner[j][2] })
		end
	else   -- "head": an egg, wider at the crown (the far end of the bone), with a short neck
		local xy = {}
		for j = 0, 19 do
			local a = j * math.pi / 10
			local u = math.cos(a)
			local wv = 0.74 + 0.1 * u            -- a little wider toward the crown
			local x, y = P(u, wv * math.sin(a)); xy[#xy + 1] = x; xy[#xy + 1] = y
		end
		fillPoly(g, xy)
	end
end

-- one bone, the way Moho draws them: a knob at the joint, widest just after it, a point at the tip
local function boneShape(g, x1, y1, x2, y2, w)
	local dx, dy = x2 - x1, y2 - y1
	local L = math.sqrt(dx * dx + dy * dy)
	if L < 0.6 then g:FillCirclePixelRadius(V(x1, y1), w); return end
	local nx, ny = -dy / L, dx / L
	w = math.max(0.7, math.min(w, L * 0.17))      -- never fatter than the bone is long
	local sx, sy = x1 + dx * 0.2, y1 + dy * 0.2
	fillPoly(g, { x1, y1, sx + nx * w, sy + ny * w, x2, y2, sx - nx * w, sy - ny * w })
	g:FillCirclePixelRadius(V(x1, y1), w * 0.8)
end

-- the same bone for small figures: a smooth limb, thick at the joint and thinner at the tip
local function limbShape(g, x1, y1, x2, y2, w)
	local dx, dy = x2 - x1, y2 - y1
	local L = math.sqrt(dx * dx + dy * dy)
	local w1, w2 = w * 0.62, w * 0.36
	if L > 0.6 then
		local nx, ny = -dy / L, dx / L
		fillPoly(g, { x1 + nx * w1, y1 + ny * w1, x2 + nx * w2, y2 + ny * w2, x2 - nx * w2, y2 - ny * w2, x1 - nx * w1, y1 - ny * w1 })
	end
	g:FillCirclePixelRadius(V(x1, y1), w1)
	g:FillCirclePixelRadius(V(x2, y2), w2)
end

-- a stick figure. ink = body colour; one = a single colour for everything;
-- asBones = draw Moho-style bone shapes (the editor) instead of smooth limbs (the tiles)
local function drawSticks(g, sg, ox, oy, sc, k, ink, figH, one, asBones)
	local base = math.max(1.7 * k, math.min(3.6 * k, figH * 0.06))
	for pass = -1, 1 do          -- left behind, middle, right in front
		local later = {}
		for _, q in ipairs(sg) do
			if q.on and (q.side or 0) == pass then
				local c = one or (pass == -1 and SIDE_L) or (pass == 1 and SIDE_R) or ink
				local x1, y1, x2, y2 = ox + q[1] * sc, oy - q[2] * sc, ox + q[3] * sc, oy - q[4] * sc
				local w = math.max(1.0 * k, base * (0.88 ^ math.min(5, q.depth or 1)))
				col(g, c)
				if q.icon then
					later[#later + 1] = { q, c, x1, y1, x2, y2, w }
				elseif q.pin then
					g:FillCirclePixelRadius(V(x1, y1), w * 0.9)
				elseif asBones then
					boneShape(g, x1, y1, x2, y2, w)
				else
					limbShape(g, x1, y1, x2, y2, w)
				end
			end
		end
		-- this side's icons go over this side's sticks
		for _, it in ipairs(later) do
			local q, c, x1, y1, x2, y2, w = it[1], it[2], it[3], it[4], it[5], it[6], it[7]
			local dx, dy = x2 - x1, y2 - y1
			local L = math.sqrt(dx * dx + dy * dy)
			local ux, uy = 0, -1
			if L > 0.6 then ux, uy = dx / L, dy / L end
			local at = (q.icon == "head") and 0.62 or 0.5
			local cx, cy = x1 + dx * at, y1 + dy * at
			local R
			if q.icon == "head" then R = math.max(2.8 * k, math.min(math.max(L * 0.5, 2.8 * k), figH * 0.13))
			else R = math.max(2.6 * k, math.min(math.max(L * 0.5, 2.6 * k), figH * 0.22)) end
			R = R * (q.isz or 1)
			col(g, c)
			if L > 0.6 then g:SetPenWidth(math.max(1, w * 0.9)); g:DrawLine(x1, y1, cx, cy) end
			drawIcon(g, q.icon, cx, cy, ux, uy, R)
		end
	end
end

-- a picture: every piece in stacking order, one fill call per piece. Moho fills an outline that
-- folds back on itself correctly (its own lasso tool draws one this way), so nothing is cut into
-- triangles, and smoothing is set once, not per piece.
local function drawArt(g, shot, ox, oy, sc, k, fade)
	fade = fade or 1
	triV = triV or { LM.Vector2:new_local(), LM.Vector2:new_local() }
	local a, b = triV[1], triV[2]
	for _, it in ipairs(shot.items) do
		local p = it.pts
		local n = #p / 2
		if it.fill then
			if n >= 3 then
				g:SetColor(it.r, it.g, it.b, it.a * fade)
				g:BeginShape()
				for j = 1, n do
					local j2 = j % n + 1
					a:Set(ox + p[2 * j - 1] * sc, oy - p[2 * j] * sc)
					b:Set(ox + p[2 * j2 - 1] * sc, oy - p[2 * j2] * sc)
					g:AddLine(a, b)
				end
				g:EndShape()
			end
		else
			g:SetColor(it.r, it.g, it.b, it.a * fade)
			g:SetPenWidth(math.max(1, math.min(2.6 * k, (it.w or 0) * sc)))
			for j = 1, n - 1 do
				g:DrawLine(ox + p[2 * j - 1] * sc, oy - p[2 * j] * sc, ox + p[2 * j + 1] * sc, oy - p[2 * j + 2] * sc)
			end
			if it.closed and n > 2 then
				g:DrawLine(ox + p[2 * n - 1] * sc, oy - p[2 * n] * sc, ox + p[1] * sc, oy - p[2] * sc)
			end
		end
	end
end
do  -- F-2.3: time picture drawing
	local drawArt0 = drawArt
	drawArt = function(g, shot, ...)
		local t = os.clock()
		drawArt0(g, shot, ...)
		PERF.add("draw one picture", os.clock() - t)
	end
end

-- v6.6: which kinds of drawing change at each fab: { [frame] = { v = points, o = layer order,
-- s = shape order } }. A mark means the value CHANGES there (pinned copies don't count).
-- Cached for half a second so redraws stay quick.
function T:FabFlags(moho)
	local now = os.clock()
	-- v7.9: reuse for 3 s, unless the fabs themselves changed (frames/holds)
	local stamp = ""
	pcall(function() local t = {}; for _, p in ipairs(self.pages or {}) do t[#t + 1] = p.frame .. ":" .. (p.hold or 0) end; stamp = table.concat(t, ",") end)
	-- F-2.4: no timer. Reuse until a Flipbook edit clears the cache or the fages change;
	-- while Moho is playing, always reuse whatever we have.
	local playing = false
	pcall(function() playing = moho:IsPlaying() end)
	if self.flagCache and playing then return self.flagCache.map end
	if self.flagCache and self.flagCache.layer == moho.layer and self.flagCache.stamp == stamp then return self.flagCache.map end
	local map = {}
	for _, e in ipairs(self:Extras(moho)) do
		local bit = (e.kind == "pt" and "v") or (e.kind == "ord" and "o") or (e.kind == "sord" and "s") or (e.kind == "vis" and "h")
			or ((e.kind == "fill" or e.kind == "line" or e.kind == "lw" or e.kind == "exp") and "p")   -- HS: p = paint/style
			or (e.kind == "bone" and "f") or nil   -- HS-10: f = a bone property (flip, parent, IK, dynamics)
		if bit then
			pcall(function()
				local n = e.ch:CountKeys()
				local prev = nil
				for id = 0, n - 1 do
					local f = e.ch:GetKeyWhen(id)
					local v = copyv(e.ch:GetValue(f))
					local changed
					if type(v) ~= "table" or type(prev) ~= "table" then changed = (v ~= prev)
					else changed = not same(v, prev) end
					if f > 0 and prev ~= nil and changed then
						map[f] = map[f] or {}
						map[f][bit] = true
						-- HS-9: which layers, for the click-a-mark list
						local nm = "?"
						pcall(function() nm = e.layer:Name() end)
						if bit == "h" then nm = nm .. ((v == true or v == 1) and " (shown)" or " (hidden)") end
						if bit == "f" then
							-- HS-10: name the bone and what changed, e.g. "foot_R flip"
							pcall(function()
								local bi, pn = tostring(e.id):match(":b(%d+):(f%w+)$")
								local labels = { fFlipH = "flip H", fFlipV = "flip V", fAnimParent = "parent", fTargetBone = "target",
									fIKLock = "IK lock", fIKGlobalAngle = "IK angle", fBoneDynamics = "dynamics" }
								local sk = moho:LayerAsBone(e.layer):Skeleton()
								nm = sk:Bone(tonumber(bi)):Name() .. " " .. (labels[pn] or pn)
							end)
						end
						map[f].ln = map[f].ln or {}
						map[f].ln[bit] = map[f].ln[bit] or {}
						map[f].lu = map[f].lu or {}            -- F-2.16: layer ids, to go to the layer
						map[f].lu[bit] = map[f].lu[bit] or {}
						local seen = false
						for _, x in ipairs(map[f].ln[bit]) do if x == nm then seen = true end end
						if not seen then
							table.insert(map[f].ln[bit], nm)
							table.insert(map[f].lu[bit], layerUID(e.layer))
						end
					end
					prev = v
				end
			end)
		end
	end
	self.flagCache = { t = now, map = map, layer = moho.layer, stamp = stamp }
	return map
end

-- v6.2: frames as seconds at the document's frame rate ("0.5 S")
function T:Secs(moho, frames)
	local fps = 24
	pcall(function() fps = moho.document:Fps() end)
	if not fps or fps <= 0 then fps = 24 end
	local sec = (frames or 0) / fps
	local str = string.format("%.2f", sec):gsub("0+$", ""):gsub("%.$", "")
	return str .. " S"
end

-- v8.3: Windows display scaling (e.g. 200% on a 4K TV): Moho's Graphics() reports the canvas
-- in screen pixels (2856 x 1216) while drawing happens in scaled units (1428 x 608), which put the
-- fimeline below the bottom edge. Use the view's size whenever the two disagree.
local function canvasSize(g, view)
	local W, H = 1200, 600
	pcall(function() H = g:Height() end)
	pcall(function() W = g:Width() end)
	pcall(function()
		local vw, vh = view:Width(), view:Height()
		if vw and vh and vw > 0 and vh > 0 and (H > vh * 1.05 or W > vw * 1.05) then W, H = vw, vh end
	end)
	return W, H
end

function T:DrawStrip(moho, view)
	local g = view:Graphics()
	local W, H = canvasSize(g, view)
	-- v8.0: stepping fast (redraws less than 0.3 s apart on a new frame) reuses everything
	-- worked out on the last redraw instead of re-reading every key; only the playhead moves.
	-- Stops the strip falling behind and "scrolling on" after you let go of the arrow keys.
	local now = os.clock()
	local rapid = self.lastDrawT ~= nil and (now - self.lastDrawT) < 0.3 and self.lastDrawFrame ~= moho.frame
	self.lastDrawT, self.lastDrawFrame = now, moho.frame
	if not moho:IsPlaying() and self.drag == nil and not rapid then
		self:ReadPages(moho)
		self.segCache = {}
		-- F-2.16: fingerprints now read the drawing too, which costs more on big characters, so
		-- they are kept between redraws. The fage under the playhead (the one you can be editing)
		-- is always worked out again; everything is redone when fages are added, moved or
		-- removed, and at least every 2 seconds (catches undo and other changes elsewhere).
		local fs = {}
		for _, p in ipairs(self.pages or {}) do fs[#fs + 1] = p.frame end
		local fsKey = table.concat(fs, ",")
		if self.sigFrames ~= fsKey or (now - (self.sigClearT or 0)) > 2 then
			if self.sigFrames ~= fsKey then self.lastShot = {} end   -- F-2.16: fages added, moved or removed
			self.sigCache = {}
			self.sigFrames, self.sigClearT = fsKey, now
		elseif self.sigCache then
			self.sigCache[moho.frame] = nil
		end
	end
	self.segCache = self.segCache or {}
	local pages = self.pages
	local cur = moho.frame
	local idx, exact = self:CurrentIndex(cur)
	local d = (type(self.drag) == "table" and not self.drag.pending) and self.drag or nil

	useScheme(self.scheme or 1)   -- GZ-2
	g:Push()
	local m = g:CurrentTransform(); m:Invert(); g:ApplyMatrix(m)
	g:SetSmoothing(true)

	local hits = { tiles = {}, edges = {}, holds = {} }
	local left, right = 10, W - 10
	local k = self.large and 1.5 or 1          -- strip size: Compact = 1, Large = 1.5
	local ext = self.showPoses and 36 or 0     -- v5.7: taller tiles hold the pose drawings
	-- v9.3: the heading sits 6 higher, leaving room for taller riffle name tabs
	local top0 = H - 8 - (140 + ext) * k
	-- F-2.16: minimized = the button row and the whole timing bar only. The tiles and the
	-- camera cluster are laid out below the bottom of the view (so nothing draws or clicks there).
	local mini = self.mini and true or false
	if mini then top0 = H - 8 - 84 * k end
	-- GZ-2: a title bar of its own along the top, like a window (the panel grows 6 upward to hold it)
	local top, bottom = top0 - 12 * k, H - 8
	local titleH = 20 * k
	if self.wfEdit then
		self:DrawWireEditor(moho, g, k, left, right, math.min(top, bottom - 0.62 * H), bottom, hits)
		g:Pop()
		self.hits = hits
		return
	end
	col(g, C.shadow); roundFill(g, left + 2, top + 3, right + 2, bottom + 3, 10 * k)
	col(g, C.panel); roundFill(g, left, top, right, bottom, 10 * k)
	col(g, C.title); roundFill(g, left, top, right, top + titleH + 10 * k, 10 * k)
	col(g, C.panel); fillRect(g, left + 1, top + titleH, right - 1, top + titleH + 10 * k)
	col(g, C.titleLine); g:SetPenWidth(1); g:DrawLine(left + 1, top + titleH, right - 1, top + titleH)
	col(g, C.panelEdge); g:SetPenWidth(1); roundRect(g, left, top, right, bottom, 10 * k)
	hits.panel = { left, top, right, bottom }   -- 26 Nov: a click on blank Fimeline clears the selection

	-- 26 Nov (Doug): Refresh Preview Images, top-left of the title bar: two arrows chasing round
	-- (recycle) on a dark square. The square is the panel colour pushed toward black, so it stays
	-- dark in every colour scheme; the arrows are recycle green.
	do
		local r = { left + 8, top + 3 * k, left + 8 + 22 * k, top + 17 * k }
		hits.refresh = r
		local base = mix(C.panel, BLACK, 0.6)
		col(g, base); roundFill(g, r[1], r[2], r[3], r[4], 3 * k)
		col(g, C.panelEdge); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 3 * k)
		local cx, cy, rad = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, 4.6 * k
		g:SetColor(76, 200, 96, 255); g:SetPenWidth(1.8 * k)   -- 26 Nov (Doug): green arrows (recycle)
		local function arc(a0, a1)
			local n = 8
			for i = 0, n - 1 do
				local t0 = math.rad(a0 + (a1 - a0) * i / n)
				local t1 = math.rad(a0 + (a1 - a0) * (i + 1) / n)
				g:DrawLine(cx + rad * math.cos(t0), cy + rad * math.sin(t0), cx + rad * math.cos(t1), cy + rad * math.sin(t1))
			end
		end
		local function head(a)   -- arrowhead at angle a (degrees), pointing clockwise
			local t = math.rad(a)
			local px, py = cx + rad * math.cos(t), cy + rad * math.sin(t)
			local tx, ty = -math.sin(t), math.cos(t)
			local nx, ny = math.cos(t), math.sin(t)
			local L, Wd = 3.2 * k, 2.6 * k
			local p1 = { px + tx * L, py + ty * L }
			local p2 = { px + nx * Wd, py + ny * Wd }
			local p3 = { px - nx * Wd, py - ny * Wd }
			g:BeginShape()
			g:AddLine(V(p1[1], p1[2]), V(p2[1], p2[2])); g:AddLine(V(p2[1], p2[2]), V(p3[1], p3[2])); g:AddLine(V(p3[1], p3[2]), V(p1[1], p1[2]))
			g:EndShape()
		end
		arc(200, 320); head(320)
		arc(20, 140); head(140)
		-- 26 Nov (Doug): T button right of it = Rename This Fage (as Pose > Rename This Fage...)
		local t = { r[3] + 4 * k, r[2], r[3] + 4 * k + 22 * k, r[4] }
		hits.rename = t
		col(g, base); roundFill(g, t[1], t[2], t[3], t[4], 3 * k)
		col(g, C.panelEdge); g:SetPenWidth(1); roundRect(g, t[1], t[2], t[3], t[4], 3 * k)
		local tx, ty = (t[1] + t[3]) / 2, (t[2] + t[4]) / 2
		g:SetColor(240, 241, 244, 255); g:SetPenWidth(2 * k)
		g:DrawLine(tx - 4.5 * k, ty - 4 * k, tx + 4.5 * k, ty - 4 * k)
		g:DrawLine(tx, ty - 4 * k, tx, ty + 4.5 * k)
		-- 26 Nov (Doug): right of the T, little fage pictures as buttons:
		--   a fage with a thick dotted red outline = Repair Broken Fages (always there)
		--   a fage with hazard tape = Claim Hand-Keyed Fages (only while a fage is unclaimed)
		local function miniFage(b)   -- a small fage in the scheme's card colour; returns its rect
			local cx, cy = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2
			local m = { cx - 6 * k, cy - 4.5 * k, cx + 6 * k, cy + 4.5 * k }
			col(g, C.card); roundFill(g, m[1], m[2], m[3], m[4], 1.5 * k)
			return m
		end
		local function slot(x)
			local b = { x, t[2], x + 22 * k, t[4] }
			col(g, base); roundFill(g, b[1], b[2], b[3], b[4], 3 * k)
			col(g, C.panelEdge); g:SetPenWidth(1); roundRect(g, b[1], b[2], b[3], b[4], 3 * k)
			return b
		end
		-- 26 Nov (Doug): the repair button shows only while a fage is broken (like the claim button)
		local brokenN = 0
		for _, pg in ipairs(self.pages or {}) do if pg.broken then brokenN = brokenN + 1 end end
		hits.repair = nil
		local lastX = t[3]
		if brokenN > 0 then
			local wr = slot(t[3] + 4 * k)
			hits.repair = wr
			lastX = wr[3]
			local m = miniFage(wr)
			-- thick red dots all round, a little outside the fage
			g:SetColor(240, 56, 50, 255)
			local o = 2 * k
			local x1, y1, x2, y2 = m[1] - o, m[2] - o, m[3] + o, m[4] + o
			local dr = 1.05 * k
			local function dots(ax, ay, bx, by, n)
				for i = 0, n do
					local px, py = ax + (bx - ax) * i / n, ay + (by - ay) * i / n
					roundFill(g, px - dr, py - dr, px + dr, py + dr, dr)
				end
			end
			dots(x1, y1, x2, y1, 5); dots(x1, y2, x2, y2, 5)
			dots(x1, y1, x1, y2, 4); dots(x2, y1, x2, y2, 4)
		end
		hits.claim = nil
		local unclaimedN = 0
		for _, pg in ipairs(self.pages or {}) do
			if not pg.ref and not pg.star and not pg.breakdown and pg.frame > 0 then unclaimedN = unclaimedN + 1 end
		end
		hits.titleEnd = lastX
		if unclaimedN > 0 then
			local cb = slot(lastX + 4 * k)
			hits.claim = cb
			hits.titleEnd = cb[3]
			-- 26 Nov (Doug): a plain hazard block: yellow, three bold black diagonal bands, dark edge
			local cx, cy = (cb[1] + cb[3]) / 2, (cb[2] + cb[4]) / 2
			local m = { cx - 7 * k, cy - 5 * k, cx + 7 * k, cy + 5 * k }
			col(g, HAZARD_YELLOW); fillRect(g, m[1], m[2], m[3], m[4])
			g:SetColor(15, 15, 15, 255)
			local hh = m[4] - m[2]
			local bw = 2.6 * k          -- band width along x
			for _, bx in ipairs({ m[1] - 4 * k, m[1] + 2.6 * k, m[1] + 9.2 * k }) do
				-- one parallelogram band, clipped to the block by trimming its corners
				local x1, x2 = bx, bx + bw
				local pts = { { x1, m[4] }, { x2, m[4] }, { x2 + hh, m[2] }, { x1 + hh, m[2] } }
				for _, q in ipairs(pts) do q[1] = math.max(m[1], math.min(m[3], q[1])) end
				g:BeginShape()
				for qi = 1, 4 do local a, b2 = pts[qi], pts[qi % 4 + 1]; g:AddLine(V(a[1], a[2]), V(b2[1], b2[2])) end
				g:EndShape()
			end
			g:SetColor(15, 15, 15, 255); g:SetPenWidth(1.2)
			g:DrawLine(m[1], m[2], m[3], m[2]); g:DrawLine(m[3], m[2], m[3], m[4])
			g:DrawLine(m[3], m[4], m[1], m[4]); g:DrawLine(m[1], m[4], m[1], m[2])
		end
	end


	-- v4.0 control cluster (right): big [<] [camera] [>], toggles above each
	local tTop, tBot = top0 + 52 * k, top0 + (92 + ext) * k
	if mini then tTop, tBot = H + 400 * k, H + (440 + ext) * k end
	local bw, cwid, gapC = 34 * k, 76 * k, 6
	hits.next = { right - 8 - bw, tTop, right - 8, tBot }
	local cam = { hits.next[1] - gapC - cwid, tTop, hits.next[1] - gapC, tBot }
	hits.prev = { cam[1] - gapC - bw, tTop, cam[1] - gapC, tBot }
	hits.cam = cam
	-- v7.0: delete-fab button, left of the cluster (a red X)
	do   -- F-1: a small round-cornered button, centred on the row, set a little apart
		local my, ds = (tTop + tBot) / 2, 15 * k
		-- F-2.16 (Doug, 25 Nov): the X on top, Moho's "0 and back" frame-0 button under it
		local x1, x2 = hits.prev[1] - gapC - 8 * k - 2 * ds, hits.prev[1] - gapC - 8 * k
		hits.del = { x1, tTop, x2, my - 2 }
		hits.zero = { x1, my + 2, x2, tBot }
	end
	local function bigBtn(r, dir)
		col(g, C.btn); roundFill(g, r[1], r[2], r[3], r[4], 8 * k)
		col(g, C.btnEdge); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 8 * k)
		g:SetColor(255, 255, 255, C.light and 90 or 22); g:SetPenWidth(1); g:DrawLine(r[1] + 8 * k, r[2] + 1.5, r[3] - 8 * k, r[2] + 1.5)
		col(g, C.btnIcon)
		local cx, cy, q = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, 9 * k
		g:BeginShape()
		g:AddLine(V(cx - dir * q * 0.6, cy - q), V(cx + dir * q * 0.7, cy))
		g:AddLine(V(cx + dir * q * 0.7, cy), V(cx - dir * q * 0.6, cy + q))
		g:AddLine(V(cx - dir * q * 0.6, cy + q), V(cx - dir * q * 0.6, cy - q))
		g:EndShape()
	end
	bigBtn(hits.prev, -1)
	bigBtn(hits.next, 1)
	do
		local r = hits.del
		local canDel = exact or next(self.sel) ~= nil
		col(g, C.chipOff); roundFill(g, r[1], r[2], r[3], r[4], 7 * k)
		col(g, C.btnEdge); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 7 * k)
		local cx, cy, q = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, 5 * k
		if canDel then col(g, C.del) else col(g, C.btnIcon, 60) end; g:SetPenWidth(2.2 * k)
		g:DrawLine(cx - q, cy - q, cx + q, cy + q)
		g:DrawLine(cx - q, cy + q, cx + q, cy - q)
	end
	do   -- F-2.16: frame 0 and back, drawn like Moho's own button: a 0 and two opposite arrows
		local r = hits.zero
		col(g, C.chipOff); roundFill(g, r[1], r[2], r[3], r[4], 7 * k)
		col(g, C.btnEdge); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 7 * k)
		local cy = (r[2] + r[4]) / 2
		local lh = 7 * k
		local zx = r[1] + 5 * k
		col(g, C.btnIcon); g:SetPenWidth(1.4 * k)
		local ax = text(g, "0", zx, cy - lh / 2, lh) + 3 * k
		local aw, a = r[3] - 4 * k - ax, 2 * k
		if aw > 4 * k then
			local y1, y2 = cy - 2 * k, cy + 2 * k
			g:DrawLine(ax, y1, ax + aw, y1)                                  -- top arrow, pointing right
			g:DrawLine(ax + aw, y1, ax + aw - a, y1 - a)
			g:DrawLine(ax, y2, ax + aw, y2)                                  -- bottom arrow, pointing left
			g:DrawLine(ax, y2, ax + a, y2 + a)
		end
	end
	-- F-1: the camera says what it will record, and is the only coloured button
	do
		local camC, camLabel = C.pose, "POSE"
		if self:SelectedRun() then camC, camLabel = PURPLE, "RIFFLE"
		elseif self.snapType == "breakdown" then camC, camLabel = C.brk, "BREAKDOWN" end
		col(g, camC); roundFill(g, cam[1], cam[2], cam[3], cam[4], 8 * k)
		col(g, mix(camC, BLACK, 0.25)); g:SetPenWidth(1)
		roundRect(g, cam[1], cam[2], cam[3], cam[4], 8 * k)
		g:SetColor(255, 255, 255, 60); g:DrawLine(cam[1] + 8 * k, cam[2] + 1.5, cam[3] - 8 * k, cam[2] + 1.5)
		local inkC = C.bandInk(camC)
		local lh = 6.5 * k
		local ccx, ccy = (cam[1] + cam[3]) / 2, (cam[2] + cam[4]) / 2 - 5 * k
		local bwid, bh = 15 * k, 10 * k
		col(g, inkC)
		roundFill(g, ccx - bwid, ccy - bh, ccx + bwid, ccy + bh, 3 * k)             -- body
		roundFill(g, ccx - 7 * k, ccy - bh - 3.5 * k, ccx + 1 * k, ccy - bh + 2 * k, 1.5 * k)   -- viewfinder
		col(g, camC); g:FillCirclePixelRadius(V(ccx, ccy), 6.6 * k)                 -- lens
		col(g, inkC); g:FillCirclePixelRadius(V(ccx, ccy), 4.4 * k)
		col(g, camC); g:FillCirclePixelRadius(V(ccx + 1.4 * k, ccy - 1.4 * k), 1.3 * k)
		g:FillCirclePixelRadius(V(ccx + bwid - 4 * k, ccy - bh + 3.5 * k), 1.2 * k)      -- flash dot
		col(g, inkC); g:SetPenWidth(1.25 * k)
		text(g, camLabel, ccx - textWidth(camLabel, lh) / 2, cam[4] - lh - 6 * k, lh)
	end
	-- v4.4 toggles row: separate, taller buttons, right-aligned above the cluster:
	--   [-] [HOLD n] [+]    [S|B]    [JUMP n]
	local py1, py2 = top + 26 * k, top + 47 * k
	local pr = 6 * k
	local function chipBody(r, on)
		col(g, on and C.chipOn or C.chipOff)
		roundFill(g, r[1], r[2], r[3], r[4], (r[4] - r[2]) / 2)
		col(g, C.btnEdge); g:SetPenWidth(1)
		roundRect(g, r[1], r[2], r[3], r[4], (r[4] - r[2]) / 2)
	end
	local function chipText(r, label, on, lh2)
		col(g, on and C.chipTxtOn or C.chipTxtOff)
		g:SetPenWidth(2)
		text(g, label, (r[1] + r[3]) / 2 - textWidth(label, lh2) / 2, (r[2] + r[4]) / 2 - lh2 / 2, lh2)
	end
	local x = right - 8
	local function place(w) local r = { x - w, py1, x, py2 }; x = x - w - 5; return r end
	local jumpOn = self.jump ~= false
	-- v5.6: [LABEL|#] drawn as one lozenge, like the S|B pill
	local function pair(label, num, on, wl, wn)
		local rn = { x - wn, py1, x, py2 }
		local rl = { x - wn - wl, py1, x - wn, py2 }
		x = x - wn - wl - 5
		local rr2 = (py2 - py1) / 2
		local cOn = on and C.chipOn or C.chipOff
		col(g, cOn)
		roundFill(g, rl[1], py1, rl[3] + rr2, py2, rr2)
		col(g, C.chipNum)
		roundFill(g, rn[1] - rr2, py1, rn[3], py2, rr2)
		col(g, cOn); fillRect(g, rl[3] - rr2, py1, rl[3], py2)
		col(g, C.chipNum); fillRect(g, rn[1], py1, rn[1] + rr2, py2)
		col(g, C.btnEdge); g:SetPenWidth(1)
		roundRect(g, rl[1], py1, rn[3], py2, rr2)
		col(g, C.btnEdge, 160); g:SetPenWidth(1)
		g:DrawLine(rn[1], py1 + 3 * k, rn[1], py2 - 3 * k)
		chipText({ rl[1] + 3 * k, py1, rl[3], py2 }, label, on, 8 * k)
		chipText({ rn[1], py1, rn[3] - 3 * k, py2 }, num, true, 8 * k)
		return rl, rn
	end
	-- S|B pill
	local sbR = place(60 * k)
	local pmid = (sbR[1] + sbR[3]) / 2
	local modeS = { sbR[1], py1, pmid, py2 }
	local modeB = { pmid, py1, sbR[3], py2 }
	hits.modeS, hits.modeB = modeS, modeB
	local isB = (self.snapType == "breakdown")
	local rr = (py2 - py1) / 2
	col(g, C.pose, isB and 110 or 255)
	halfFill(g, modeS[1], py1, modeS[3], py2, rr, true)
	col(g, C.brk, isB and 255 or 110)
	halfFill(g, modeB[1], py1, modeB[3], py2, rr, false)
	col(g, C.btnEdge); g:SetPenWidth(1)
	roundRect(g, sbR[1], py1, sbR[3], py2, rr)
	g:SetPenWidth(2.2)
	local lh = 10 * k
	local pInk, bInk = C.bandInk(C.pose), C.bandInk(C.brk)
	col(g, pInk, isB and 150 or 255)
	text(g, "P", (modeS[1] + modeS[3]) / 2 - textWidth("P", lh) / 2, (py1 + py2) / 2 - lh / 2, lh)
	col(g, bInk, isB and 255 or 150)
	text(g, "B", (modeB[1] + modeB[3]) / 2 - textWidth("B", lh) / 2, (py1 + py2) / 2 - lh / 2, lh)
	x = x - 6
	-- F-2.16: JUMP sits between HOLD and P|B (Doug: P B next to the camera)
	local js = string.format("%d", self.step or 0)
	hits.jumpChip, hits.jumpNum = pair("JUMP", js, jumpOn, 46 * k, math.max(26 * k, textWidth(js, 8 * k) + 14 * k))
	x = x - 6
	-- [-] [HOLD n] [+]
	-- GZ-2: [-] [HOLD|n] [+], the same pill as JUMP and PAUSE (click the number to change it)
	local hn = string.format("%d", self.holdDefault or 0)
	-- F-2.16: the - / + chips say what they do to the selected fages' holds: -6 / +6
	hits.addHold = place(26 * k)
	hits.holdChip, hits.holdNum = pair("HOLD", hn, self.holdOn, 46 * k, math.max(26 * k, textWidth(hn, 8 * k) + 14 * k))
	hits.subHold = place(26 * k)
	chipBody(hits.addHold, true); chipText(hits.addHold, "+", true, 11 * k)
	chipBody(hits.subHold, true); chipText(hits.subHold, "-", true, 11 * k)
	x = x - 6
	local ps = string.format("%d", self.pauseLen or 0)
	if self.pauseUnits == "seconds" then ps = secsText(self.pauseSecs) .. "S" end   -- F-2.16
	hits.pauseChip, hits.pauseNum = pair("PAUSE", ps, true, 52 * k, math.max(26 * k, textWidth(ps, 8 * k) + 14 * k))   -- insert button
	-- F-2.16: interpolation button: an empty key dot with a line through it (like a step key);
	-- opens the interpolation popup
	do
		x = x - 6
		local r = place(26 * k)
		hits.interp = r
		chipBody(r, true)   -- F-2.16: the same white lozenge as the - / + buttons
		local cx, cy, rr3 = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, 3.6 * k
		col(g, C.chipTxtOn); g:SetPenWidth(1.6)
		g:DrawLine(cx - 8 * k, cy, cx + 8 * k, cy)
		col(g, C.chipOn); roundFill(g, cx - rr3, cy - rr3, cx + rr3, cy + rr3, rr3)
		col(g, C.chipTxtOn); g:SetPenWidth(1.6)
		roundRect(g, cx - rr3, cy - rr3, cx + rr3, cy + rr3, rr3)
		g:DrawLine(cx - rr3, cy, cx + rr3, cy)
	end

	-- F-2.16: window buttons, top-right, as in Windows: [_] minimize, then maximize (one box) or
	-- restore down (two overlapping boxes) while large
	local sz = { right - 22 * k - 8, top + 3 * k, right - 8, top + 17 * k }
	hits.size = sz
	local mn = { sz[1] - 4 * k - 22 * k, sz[2], sz[1] - 4 * k, sz[4] }
	hits.mini = mn
	for _, r in ipairs({ sz, mn }) do col(g, C.btn); roundFill(g, r[1], r[2], r[3], r[4], 3 * k) end
	col(g, C.btnIcon); g:SetPenWidth(1.5)
	do
		local cx, cy, q = (sz[1] + sz[3]) / 2, (sz[2] + sz[4]) / 2, 3.6 * k
		if self.large and not mini then
			-- restore down: two overlapping boxes
			local o = 1.6 * k
			g:DrawLine(cx - q + o, cy - q - o, cx + q + o, cy - q - o); g:DrawLine(cx + q + o, cy - q - o, cx + q + o, cy + q - o)
			g:DrawLine(cx + q + o, cy + q - o, cx + q, cy + q - o); g:DrawLine(cx - q + o, cy - q - o, cx - q + o, cy - q)
			roundRect(g, cx - q - o, cy - q + o, cx + q - o, cy + q + o, 0.5 * k)
		else
			-- maximize: one box
			roundRect(g, cx - q, cy - q, cx + q, cy + q, 0.5 * k)
			g:DrawLine(cx - q, cy - q + 0.8 * k, cx + q, cy - q + 0.8 * k)
		end
		local mx, my = (mn[1] + mn[3]) / 2, (mn[2] + mn[4]) / 2
		if mini then
			-- minimized: the same button shows restore (two boxes) to bring the fages back
			local o = 1.6 * k
			g:DrawLine(mx - q + o, my - q - o, mx + q + o, my - q - o); g:DrawLine(mx + q + o, my - q - o, mx + q + o, my + q - o)
			g:DrawLine(mx + q + o, my + q - o, mx + q, my + q - o); g:DrawLine(mx - q + o, my - q - o, mx - q + o, my - q)
			roundRect(g, mx - q - o, my - q + o, mx + q - o, my + q + o, 0.5 * k)
		else
			g:SetPenWidth(2); g:DrawLine(mx - q, my + q - 0.5 * k, mx + q, my + q - 0.5 * k)
		end
	end

	-- GZ-2: colour scheme button (click = next scheme, Shift-click = previous)
	do
		local sw = { hits.mini[1] - 6 - 30 * k, sz[2], hits.mini[1] - 6, sz[4] }
		hits.scheme = sw
		col(g, C.btn); roundFill(g, sw[1], sw[2], sw[3], sw[4], 3 * k)
		-- F-2.12: a fixed mid-grey outline, visible on light and dark schemes alike
		g:SetColor(150, 150, 156, 255); g:SetPenWidth(self.schemePick and 2 or 1.2)
		roundRect(g, sw[1], sw[2], sw[3], sw[4], 3 * k)
		local cw = (sw[3] - sw[1] - 8 * k) / 3
		for j, c in ipairs({ C.pose, C.brk, C.style == "band" and C.card or C.plain }) do
			local a = sw[1] + 4 * k + (j - 1) * cw
			col(g, c); roundFill(g, a + 0.5 * k, sw[2] + 3 * k, a + cw - 0.5 * k, sw[4] - 3 * k, 1.5 * k)
		end
	end

	-- tiles (v4.0): only the fabs inside Moho's play range (Alt-click the timeline
	-- to set it); they widen to fill the strip, slim down and scroll when crowded
	local maxX = hits.del[1] - 12
	local tx = left + 10
	local gapT = 5
	local pr1, pr2 = nil, nil
	pr1, pr2 = self:WorkRange(moho)
	local vis1, vis2 = 1, #pages
	if pr1 then
		vis1, vis2 = #pages + 1, 0
		for i, p in ipairs(pages) do
			if p.frame >= pr1 and p.frame <= pr2 then
				if i < vis1 then vis1 = i end
				if i > vis2 then vis2 = i end
			end
		end
	end
	local function wt(p) if p.ref then return 1.5 end if p.star then return 1 end if p.breakdown then return 0.82 end if p.frame > 0 then return 1 end return 0.68 end   -- 26 Nov: unclaimed = normal width
	local function sumW(a, b) local w = 0; for i = a, b do w = w + wt(pages[i]) end; return w end
	-- v7.8: tiles shrink only a little (about 1/6) to fit more; past that the strip scrolls
	-- around the fab you're on. T.tileShrink sets how far (0 = never shrink).
	local maxU = 78 * k
	local minU = maxU * (1 - (self.tileShrink or 0.18))
	local nVis = math.max(0, vis2 - vis1 + 1)
	-- room at each end for a "n MORE" marker when some fabs are out of view
	local res = 42 * k
	local mayHide = (pr1 ~= nil and nVis < #pages) or
		(nVis > 0 and sumW(vis1, vis2) * minU + gapT * (nVis - 1) > (maxX - tx))
	if mayHide then tx = tx + res; maxX = maxX - res end
	local avail = maxX - tx
	local unit = maxU
	local first, last = vis1, vis2
	if nVis > 0 then
		unit = (avail - gapT * (nVis - 1)) / math.max(0.1, sumW(vis1, vis2))
		unit = math.min(maxU, unit)
		if unit < minU then
			unit = minU
			-- too many to fit: show a window around the fab you're on
			local function fits(a, b) return sumW(a, b) * unit + gapT * (b - a) <= avail end
			local c = math.max(vis1, math.min(vis2, idx))
			first, last = c, c
			local grew = true
			while grew do
				grew = false
				if last < vis2 and fits(first, last + 1) then last = last + 1; grew = true end
				if first > vis1 and fits(first - 1, last) then first = first - 1; grew = true end
			end
		end
	end
	local function tw(p) return wt(p) * unit end
	local hiddenL, hiddenR = first - 1, #pages - last
	if nVis == 0 then hiddenL, hiddenR = 0, 0 end
	local function more(n, xc, dir)
		-- v4.3: bigger and brighter
		local my = (tTop + tBot) / 2
		col(g, C.btn)
		roundFill(g, xc - res / 2 + 5, tTop, xc + res / 2 - 5, tBot, 5 * k)
		col(g, C.btnIcon); g:SetPenWidth(2.4)
		local ns = tostring(n)
		local nh = (#ns > 1 and 10 or 12) * k
		text(g, ns, xc - textWidth(ns, nh) / 2, my - 3 * k - nh, nh)
		g:SetPenWidth(1.5)
		text(g, "MORE", xc - textWidth("MORE", 5.5 * k) / 2, my + 0 * k, 5.5 * k)
		g:BeginShape()
		g:AddLine(V(xc - dir * 4 * k, my + 8 * k), V(xc + dir * 5 * k, my + 13 * k))
		g:AddLine(V(xc + dir * 5 * k, my + 13 * k), V(xc - dir * 4 * k, my + 18 * k))
		g:AddLine(V(xc - dir * 4 * k, my + 18 * k), V(xc - dir * 4 * k, my + 8 * k))
		g:EndShape()
	end
	if hiddenL > 0 then more(hiddenL, tx - res / 2 - 6, -1) end
	if hiddenR > 0 then more(hiddenR, maxX + res / 2 + 6, 1) end
	if #pages == 0 then
		if self.tutorial ~= false and self.tipLevel ~= "hard" then   -- 26 Nov (Doug): Tutorial Mode on, and not with Tooltips: Show hard stuff only
			col(g, C.textDim)
			g:SetPenWidth(1.5)
			text(g, "FIMELINE (FLIPBOOK TIMELINE). POSE YOUR ART. CLICK THE CAMERA.", tx, tTop + 14 * k, 10 * k)   -- 26 Nov (Doug)
		end
	elseif nVis == 0 then
		col(g, C.textDim)
		g:SetPenWidth(1.5)
		text(g, "NO FAGES IN THE PLAY RANGE", tx, tTop + 14 * k, 10 * k)
	end
	local refs = self.refs or {}
	local tileX = {}            -- tileX[frame] = { x1, x2 } for capsules
	local refsBefore, nr = {}, 0    -- fab numbers skip references
	for i, p in ipairs(pages) do refsBefore[i] = nr; if p.ref then nr = nr + 1 end end
	-- a reference = a stack of pages with a chain link (it is a page: select, drag, delete)
	local function drawRef(p, r, here, sel, moving)
		local x1, x2 = r[1], r[3]
		for j, o in ipairs({ 8, 4, 0 }) do
			local a1, b1 = x1 + o, tTop + (8 - o) * 0.6
			local a2, b2 = x2 - 8 + o, tBot - o * 0.6
			if j == 3 then
				if here then col(g, mix(C.refFill, PURPLE, 0.3)) else col(g, C.refFill) end
			else col(g, C.refBack) end
			roundFill(g, a1, b1, a2, b2, 5 * k)
			g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255); g:SetPenWidth(j == 3 and 2 or 1.2)
			roundRect(g, a1, b1, a2, b2, 5 * k)
		end
		if sel then
			col(g, C.sel); g:SetPenWidth(2.5)
			roundRect(g, x1 - 3, tTop - 3, x2 + 3, tBot + 3, 7 * k)
		end
		g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255); g:SetPenWidth(1.5)
		if here then col(g, C.cur) end
		text(g, ((p.riffle or "?"):gsub("^riffle: ", "")):sub(1, 11), x1 + 4 * k, tTop + 12 * k, 5 * k)
		chain(g, x2 - 30 * k, tBot - 13 * k, k)
		if p.cut then
			g:SetColor(255, 70, 70, 255); g:SetPenWidth(3)
			g:DrawLine(x1 + 6, tBot - 4, x2 - 14, tTop + 4)
		end
	end
	-- v4.11: fabs that share a name (copies of one pose) get a folded corner
	local nameCount = {}
	for _, p in ipairs(pages) do if p.name and not p.ref then nameCount[p.name] = (nameCount[p.name] or 0) + 1 end end
	local curName = (exact and pages[idx] and pages[idx].name) or nil
	local fabFlags = nil
	pcall(function() fabFlags = self:FabFlags(moho) end)   -- v6.6
	-- F-2: what each fage shows. The artwork (the character's own shapes as they stood when the
	-- picture was taken) where a picture exists and Settings asks for artwork; otherwise the bones.
	-- All figures share one scale, so they stay in proportion; each sits centred in its tile.
	local figs, bx2, by2 = {}, 0, 0
	local pics = {}
	pcall(function() pics = self:Pics(moho) end)
	local function sticksFor(frame)
		local ok, sg = true, self.segCache[frame]
		if sg == nil then
			ok, sg = pcall(function() return self:PoseSegments(moho, frame) end)
			if ok and sg then self.segCache[frame] = sg end
		end
		if not ok or not sg or #sg == 0 then return nil end
		if sg.box == nil then
			local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
			for _, q in ipairs(sg) do
				if q.on then
					x1 = math.min(x1, q[1], q[3]); x2 = math.max(x2, q[1], q[3])
					y1 = math.min(y1, q[2], q[4]); y2 = math.max(y2, q[2], q[4])
				end
			end
			if x1 == math.huge then return nil end
			sg.box = { x1, y1, x2, y2 }
		end
		return sg
	end
	if self.showPoses then
		for i = first, last do
			local p = pages[i]
			if p and not p.ref then
				local fig = nil
				local shot = nil
				pcall(function() shot = pics[self:SigKey(moho, p.frame)] end)
				-- F-2.16 (Doug, 25 Nov): while you key the drawing, a channel getting its second key
				-- changes every fage's fingerprint at once, and all the pictures went blank until each
				-- fage was visited. Now a fage keeps showing its last picture until a new one is taken.
				self.lastShot = self.lastShot or {}
				if shot then self.lastShot[p.frame] = shot else shot = self.lastShot[p.frame] end
				if self.picMode ~= "sticks" and shot and shot.items and #shot.items > 0 and shot.box then
					fig = { art = shot, box = shot.box }
				else
					local sg = sticksFor(p.frame)
					if sg then fig = { sg = sg, box = sg.box } end
				end
				if fig then
					figs[i] = fig
					bx2 = math.max(bx2, fig.box[3] - fig.box[1]); by2 = math.max(by2, fig.box[4] - fig.box[2])
				end
			end
		end
	end
	local function drawPose(i, r, ink, bg)
		local fig = figs[i]
		if not fig or (bx2 <= 0 and by2 <= 0) then return false end
		local ax1, ay1, ax2, ay2 = r[1] + 4 * k, r[2] + (C.style == "band" and 13 or 11) * k, r[3] - 4 * k, r[4] - 12 * k
		local sc = math.min((ax2 - ax1) / math.max(1e-6, bx2), (ay2 - ay1) / math.max(1e-6, by2))
		local b = fig.box
		local ox = (ax1 + ax2) / 2 - (b[1] + b[3]) / 2 * sc
		local oy = (ay1 + ay2) / 2 + (b[2] + b[4]) / 2 * sc
		bg = bg or C.card
		if fig.art then
			drawArt(g, fig.art, ox, oy, sc, k)
			return true
		end
		local sg = fig.sg
		local figH = math.max((b[4] - b[2]) * sc, (b[3] - b[1]) * sc * 0.6)
		-- floor shadow under the lowest point
		do
			local lowY, xa, xb = -math.huge, math.huge, -math.huge
			for _, q in ipairs(sg) do
				if q.on then
					lowY = math.max(lowY, oy - q[2] * sc, oy - q[4] * sc)
					xa = math.min(xa, ox + q[1] * sc, ox + q[3] * sc); xb = math.max(xb, ox + q[1] * sc, ox + q[3] * sc)
				end
			end
			local cx, rw, rh = (xa + xb) / 2, math.max(6 * k, (xb - xa) * 0.42), 1.6 * k
			col(g, ink, 40)
			local xy = {}
			for t = 0, 15 do
				local an = t * math.pi / 8
				xy[#xy + 1] = cx + rw * math.cos(an); xy[#xy + 1] = lowY + 1.5 * k + rh * math.sin(an)
			end
			fillPoly(g, xy)
		end
		drawSticks(g, sg, ox, oy, sc, k, ink, figH, nil)
		return true
	end
	for i = first, last do
		local p = pages[i]
		local w = tw(p)
		tileX[p.frame] = { tx, tx + w }
		-- all tiles share one centre line: key full height, breakdown and plain inset equally top and bottom
		-- 26 Nov (Doug): unclaimed fages are full height too (smaller was hard to read)
		local inset = (p.star or p.ref or (not p.breakdown and p.frame > 0)) and 0 or (p.breakdown and 4 * k or 7 * k)
		local y1, y2 = tTop + inset, tBot - inset
		local moving = d and ((d.mode == "move" and self.sel[p.frame]) or (d.mode == "ripple" and i >= d.page))
		local slide = 0
		if moving then slide = math.max(-40, math.min(40, d.delta * 2)) end
		local r = { tx + slide, y1, tx + w + slide, y2 }
		hits.tiles[i] = { tx, y1, tx + w, y2 }
		local here = (i == idx)
		if p.ref then
			drawRef(p, r, here, self.sel[p.frame], moving)
			if moving and ((d.mode == "move" and p.frame == d.grab) or (d.mode == "ripple" and i == d.page)) then
				g:SetColor(170, 230, 170, 255); g:SetPenWidth(1.5)
				text(g, (d.delta >= 0 and "+" or "") .. string.format("%d", d.delta), r[3] + 3, tTop - 2 * k, 8 * k)
			end
			tx = tx + w + gapT
		else
		local fillC, edgeC = C.plain, C.plainEdge
		if p.star then fillC, edgeC = C.pose, C.poseEdge elseif p.breakdown then fillC, edgeC = C.brk, C.brkEdge end
		-- 26 Nov (Doug): unclaimed (hand-keyed) fages look the same in every scheme: a hazard-yellow
		-- title strip with black-and-yellow hazard tape under it ("not a pose yet"), the word
		-- UNCLAIMED in the strip; full height like a key pose
		local unclaimed = not p.star and not p.breakdown and p.frame > 0
		if unclaimed then fillC, edgeC = HAZARD_YELLOW, { 40, 36, 20 } end
		local tr = 5 * k
		-- GZ-2: "band" schemes = a neutral card with the pose / breakdown colour as a strip along the top
		local band = (C.style == "band")
		local bandH = band and 10 * k or 0
		if band then
			col(g, C.card); roundFill(g, r[1], r[2], r[3], r[4], tr)
			col(g, fillC); roundFill(g, r[1], r[2], r[3], r[2] + bandH + tr, tr)
			col(g, C.card); fillRect(g, r[1], r[2] + bandH, r[3], r[2] + bandH + tr)
			edgeC = C.cardEdge
		else
			col(g, fillC); roundFill(g, r[1], r[2], r[3], r[4], tr)
		end
		if unclaimed then
			-- hazard tape: a black-and-yellow striped band along the bottom of the tile
			-- (27 Nov, Doug: moved from under the title strip to the bottom, twice as tall)
			local sx1, sx2, sy1, sy2 = r[1] + 1, r[3] - 1, r[4] - 10 * k - tr * 0.4, r[4] - tr * 0.4
			col(g, HAZARD_YELLOW); fillRect(g, sx1, sy1, sx2, sy2)
			local hgt = sy2 - sy1
			local step = 6 * k   -- equal black and yellow bands, like real hazard tape
			g:SetColor(20, 20, 20, 255); g:SetPenWidth(math.max(1.5, step * 0.36))
			local x = sx1 - hgt
			while x < sx2 do
				local ax, ay, bx, by = x, sy2, x + hgt, sy1
				if ax < sx1 then ay = ay - (sx1 - ax); ax = sx1 end
				if bx > sx2 then by = by + (bx - sx2); bx = sx2 end
				if bx > ax then g:DrawLine(ax, ay, bx, by) end
				x = x + step
			end
		end
		if self.sel[p.frame] then
			col(g, C.sel); g:SetPenWidth(2.5)
			roundRect(g, r[1] - 4, r[2] - 4, r[3] + 4, r[4] + 4, tr + 3)
		end
		col(g, edgeC); g:SetPenWidth(1)
		roundRect(g, r[1], r[2], r[3], r[4], tr)
		-- 27 Nov (Doug): the yellow outline round unclaimed fages removed (overkill)
		if here then
			-- F-1: one mark for "you are here": a bar under the tile (short and soft when the
			-- playhead is past this fage, between it and the next)
			local inset2 = exact and tr or (r[3] - r[1]) * 0.3
			col(g, C.cur, exact and 255 or 170)
			roundFill(g, r[1] + inset2, r[4] + 1.5 * k, r[3] - inset2, r[4] + (exact and 4.5 or 3.5) * k, 1.5 * k)
		end
		-- v4.0 periodic-table tile: fab number centred, name along the bottom,
		-- the key's real frame number small in the top-right corner
		local ink = band and C.ink or (p.breakdown and { 22, 30, 60 } or { 30, 30, 35 })
		local topInk = band and C.bandInk(fillC) or ink   -- number, hold and frame sit on the strip
		local tW = r[3] - r[1]
		local label = tostring(i - (refsBefore[i] or 0))
		if figs[i] and figs[i].art then trace("drawing the picture of fage " .. i) end
		local okP, posed = pcall(drawPose, i, r, ink, band and C.card or fillC)   -- the picture fills the tile; number goes small, top-left
		if figs[i] and figs[i].art then trace("DrawMe") end
		if not okP then
			self.picErr = tostring(posed):gsub("^.*[\\/]", ""):sub(1, 140)
			posed = false
			pcall(function() g:SetSmoothing(true) end)
			if figs[i] and figs[i].art then
				-- artwork failed to draw: stay usable on stick figures, and say so
				self.picMode = "sticks"; self.picsDirty = true
				self.note = "PICTURES COULD NOT BE DRAWN. SHOWING STICK FIGURES."; self.noteFrame = cur
			end
		end
		local fh = (self.large and 4.5 or 5.5) * k
		if not posed then
			local lh = 12 * k
			local cyN = (r[2] + r[4]) / 2 - lh / 2 - (p.name and 3 * k or 0)
			g:SetColor(ink[1], ink[2], ink[3], 255); g:SetPenWidth(2.5)
			text(g, label, (r[1] + r[3]) / 2 - textWidth(label, lh) / 2, cyN, lh)
		end
		local fl = string.format("%d", p.frame)
		col(g, topInk); g:SetPenWidth(1.1)
		text(g, fl, r[3] - textWidth(fl, fh) - 2.5 * k, r[2] + (band and (bandH - fh) / 2 + 0.5 * k or 2 * k), fh)
		local dog = 0
		if p.name and not p.ref and (nameCount[p.name] or 0) > 1 then
			-- folded top-left corner: this pose also sits elsewhere under the same name;
			-- solid when it's a twin of the fab you're on
			dog = 12 * k
			local x1, y1 = r[1], r[2]
			col(g, C.panel, 255)
			g:BeginShape()
			g:AddLine(V(x1, y1), V(x1 + dog, y1)); g:AddLine(V(x1 + dog, y1), V(x1, y1 + dog)); g:AddLine(V(x1, y1 + dog), V(x1, y1))
			g:EndShape()
			if self.sel[p.frame] then col(g, C.sel)   -- v4.16: cyan when selected
			else col(g, band and C.card or { 250, 246, 235 }) end
			g:BeginShape()
			g:AddLine(V(x1 + dog, y1), V(x1 + dog, y1 + dog)); g:AddLine(V(x1 + dog, y1 + dog), V(x1, y1 + dog)); g:AddLine(V(x1, y1 + dog), V(x1 + dog, y1))
			g:EndShape()
			g:SetColor(ink[1], ink[2], ink[3], 255); g:SetPenWidth(1)
			g:DrawLine(x1 + dog, y1, x1, y1 + dog)
			g:SetPenWidth(1.1)
		end
		-- 26 Nov (Doug): a bold word centred in the tile's coloured title strip, shrunk to fit between
		-- the fage number and the frame number
		local function stripWord(word)
			local eh = band and math.max(6 * k, bandH - 2 * k) or 9 * k
			local room = (r[3] - r[1]) - 2 * (textWidth("00", fh) + 5 * k)
			local w0 = textWidth(word, eh)
			if w0 > room and room > 0 then eh = eh * room / w0 end
			local ey = r[2] + (band and ((bandH - eh) / 2) or 2 * k)
			local ex = (r[1] + r[3]) / 2 - textWidth(word, eh) / 2
			col(g, topInk); g:SetPenWidth(eh >= 6 * k and 2.4 or 1.6)
			text(g, word, ex, ey, eh)
		end
		-- HS: a broken fab (some bone keys deleted by hand): red dashed outline and "!"
		if p.broken then
			g:SetColor(235, 50, 50, 255); g:SetPenWidth(2.5)
			local dash = 5 * k
			local function dashed(x1, y1, x2, y2)
				local len = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
				local nseg = math.max(1, math.floor(len / dash))
				for sI = 0, nseg - 1, 2 do
					local a, b = sI / nseg, math.min(1, (sI + 1) / nseg)
					g:DrawLine(x1 + (x2 - x1) * a, y1 + (y2 - y1) * a, x1 + (x2 - x1) * b, y1 + (y2 - y1) * b)
				end
			end
			dashed(r[1] - 2, r[2] - 2, r[3] + 2, r[2] - 2); dashed(r[3] + 2, r[2] - 2, r[3] + 2, r[4] + 2)
			dashed(r[3] + 2, r[4] + 2, r[1] - 2, r[4] + 2); dashed(r[1] - 2, r[4] + 2, r[1] - 2, r[2] - 2)
			-- 26 Nov (Doug): the "!" was lost at the bottom; now bold, centred in the coloured title strip
			-- (Doug, 26 Nov: the word BROKEN!).
			stripWord("BROKEN!")
		elseif not p.ref and not p.star and not p.breakdown and p.frame > 0 then
			-- 26 Nov (Doug): a hand-keyed fage (keys made in Moho's timeline, not with the camera)
			-- says UNCLAIMED in its title strip; Fix > Claim Hand-Keyed Fages makes it P or B
			stripWord("UNCLAIMED")
		end
		-- v6.6: small marks down the right edge for what else this fab changes:
		-- dot in a square = points (vector), three bars = layer order, two overlapping squares = shape order
		pcall(function()
			local fl = fabFlags and fabFlags[p.frame]
			if not fl then return end
			local ix, iy, s5 = r[3] - 6 * k, r[2] + (band and bandH + 7 * k or 12 * k), 3 * k
			g:SetColor(ink[1], ink[2], ink[3], 255); g:SetPenWidth(1.2)
			for _, kd in ipairs(MARK_ORDER) do
				if fl[kd] then drawMark(g, kd, ix, iy, k); iy = iy + 9 * k end
			end
		end)
		local lx = r[1] + 2 * k + dog
		if posed then
			local nh2 = band and 6.5 * k or 7 * k
			col(g, topInk); g:SetPenWidth(2)
			text(g, label, lx + 1 * k, r[2] + (band and (bandH - nh2) / 2 + 0.3 * k or 2 * k), nh2)
			lx = lx + textWidth(label, nh2) + 5 * k
			g:SetPenWidth(1.1)
		end
		if self.large and (p.hold or 0) > 0 then
			col(g, topInk, band and 190 or 255)
			text(g, "H" .. string.format("%d", p.hold), lx, r[2] + (band and (bandH - fh) / 2 + 0.5 * k or 2 * k), fh)
		end
		col(g, ink)
		if p.name then
			local nh = 5.5 * k
			local nm = p.name:upper()
			while #nm > 1 and textWidth(nm, nh) > tW - 4 * k do nm = nm:sub(1, -2) end
			g:SetPenWidth(1.4)
			text(g, nm, (r[1] + r[3]) / 2 - textWidth(nm, nh) / 2, r[4] - nh - 2.5 * k, nh)
		end
		if moving and ((d.mode == "move" and p.frame == d.grab) or (d.mode == "ripple" and i == d.page)) then
			g:SetColor(170, 230, 170, 255); g:SetPenWidth(1.5)
			text(g, (d.delta >= 0 and "+" or "") .. string.format("%d", d.delta), r[3] + 3, tTop - 2 * k, 8 * k)
		end
		tx = tx + w + gapT
		end
	end

	-- F-2.16: between fages (or before the first), a "+" in the gap where the playhead is:
	-- the camera puts a new fage there
	if not exact and #pages > 0 and nVis > 0 then
		local gx = nil
		local pa, pb = pages[idx], pages[idx + 1]
		if pa and tileX[pa.frame] and pb and tileX[pb.frame] then
			gx = (tileX[pa.frame][2] + tileX[pb.frame][1]) / 2
		elseif pa and tileX[pa.frame] and not pb then
			gx = tileX[pa.frame][2] + gapT / 2 + 2
		elseif idx == 0 and pb and tileX[pb.frame] then
			gx = tileX[pb.frame][1] - gapT / 2 - 2
		end
		if gx then
			local cr, cy = 7 * k, tTop - 7.5 * k   -- 26 Nov (Doug): bigger (was 4.5 / -5)
			hits.plus = { gx - cr - 2, cy - cr - 2, gx + cr + 2, cy + cr + 2 }
			col(g, C.cur); roundFill(g, gx - cr, cy - cr, gx + cr, cy + cr, cr)
			col(g, C.panel); g:SetPenWidth(2.2 * k)
			g:DrawLine(gx - cr * 0.55, cy, gx + cr * 0.55, cy)
			g:DrawLine(gx, cy - cr * 0.55, gx, cy + cr * 0.55)
		end
	end
	-- capsules around pasted copies (badge + name under the tiles; click = select)
	hits.caps = {}
	for _, c in ipairs(self.copies or {}) do
		local x1, x2
		for f, xx in pairs(tileX) do
			if f >= c.frame and f <= c.frame + c.len - 1 then
				x1 = x1 and math.min(x1, xx[1]) or xx[1]
				x2 = x2 and math.max(x2, xx[2]) or xx[2]
			end
		end
		if x1 then
			-- v3.18: the riffle's name is a tab sitting on the cartouche's top edge;
			-- the fab names sit inside, under it, so nothing overlaps
			local cy1, cy2 = tTop - 5 * k, tBot + 5 * k
			g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255); g:SetPenWidth(2.5)
			roundRect(g, x1 - 5, cy1, x2 + 5, cy2, 8 * k)
			local lab, lh = c.name:upper():sub(1, 16), 8.5 * k
			while #lab > 1 and textWidth(lab, lh) > (x2 - x1) + 30 * k do lab = lab:sub(1, -2) end
			local tx1, tx2 = x1 + 2, x1 + 2 + textWidth(lab, lh) + 10 * k
			g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255)
			roundFill(g, tx1, tTop - 16 * k, tx2, tTop - 1, 5 * k)
			col(g, C.bandInk(PURPLE)); g:SetPenWidth(2)
			text(g, lab, tx1 + 5 * k, tTop - 12.5 * k, lh)
			-- v9.3: the whole tab (and the band above the tiles) grabs the riffle, not just its bottom edge
			hits.caps[#hits.caps + 1] = { math.min(x1 - 5, tx1 - 4), tTop - 17 * k, math.max(x2 + 5, tx2 + 4), tTop - 1, a = c.frame, b = c.frame + c.len - 1 }
		end
	end

	-- bar: each page = solid hold + striped travel
	-- the bar gets breathing room: gap above (triangle, drag labels) and below (range numbers)
	local rx1, rx2, ry1, ry2 = left + 10, hits.next[3], top0 + (112 + ext) * k, top0 + (124 + ext) * k
	if mini then ry1, ry2 = top0 + 56 * k, top0 + 68 * k end
	hits.ruler = { rx1, ry1 - 12 * k, rx2, ry2 + 7 * k }
	local endF = math.max(1, self.endFrame or 240)
	-- zoom: Moho's play range (green..red) if one is set, otherwise the whole scene
	local r1, r2 = 1, endF
	local ps, pe = self:WorkRange(moho)
	if ps then r1, r2 = ps, pe end
	self.r1, self.r2 = r1, r2
	local function fx(f) return rx1 + (rx2 - rx1) * (f - r1) / math.max(1, r2 - r1) end
	local function clampX(x) return math.max(rx1, math.min(rx2, x)) end
	col(g, C.track); roundFill(g, rx1, ry1, rx2, ry2, (ry2 - ry1) / 2)
	for i, p in ipairs(pages) do
		local f, h = self:Preview(i)
		local nf = pages[i + 1] and (self:Preview(i + 1)) or (endF + 1)
		local a0, b0 = fx(f), fx(math.min(endF, nf))
		local a, hb, b = clampX(a0), clampX(fx(math.min(endF, f + h))), clampX(b0)
		local visible = b0 > rx1 and a0 < rx2
		local base = C.hold
		if visible and p.ref then
			-- reference: stacked purple outlines over its length, then plain travel to the next page
			local re = clampX(fx(math.min(endF, f + (p.len or 1))))
			g:SetColor(base[1], base[2], base[3], 90)
			fillRect(g, a, ry1 + 3, math.max(a + 1, b - 1), ry2 - 3)
			g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], self.sel[p.frame] and 200 or 110)
			fillRect(g, a, ry1, math.max(a + 1, re), ry2)
			g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255)
			for j = 0, 2 do g:SetPenWidth(j == 0 and 2 or 1); roundRect(g, a + j * 3, ry1 - 3 - j * 2, math.max(a + 4, re) + j * 3, ry2 + 3 - j * 2, 3) end
			if p.cut and not d then
				local xc = clampX(fx(p.cut))
				g:SetColor(255, 70, 70, 255); g:SetPenWidth(3)
				g:DrawLine(xc - 4, ry2 + 5, xc + 4, ry1 - 5)
			end
		elseif visible then
		-- travel (striped)
		g:SetColor(base[1], base[2], base[3], 70)
		fillRect(g, a, ry1 + 3, math.max(a + 1, b - 1), ry2 - 3)
		g:SetColor(base[1], base[2], base[3], 150)
		g:SetPenWidth(1)
		local sx = hb + 3
		while sx < b - 2 do g:DrawLine(sx, ry2 - 3, math.min(b - 2, sx + 4), ry1 + 3); sx = sx + 5 end
		-- hold (solid)
		if h > 0 then g:SetColor(base[1], base[2], base[3], 255); roundFill(g, a, ry1 + 1, math.max(a + 1, hb), ry2 - 1, 2) end
		-- hold tick (drag to change the hold); with no hold it waits just inside the block
		local tx2 = (h > 0) and hb or math.min(b - 2, a + 7)
		local bh = self.barHover
		local hovT = bh and bh.kind == "hold" and bh.i == i and not d
		if h > 0 or hovT then col(g, C.tick) else col(g, C.tick, 150) end
		g:SetPenWidth(hovT and 4 or 2)
		g:DrawLine(tx2, ry1 - (hovT and 6 or 2), tx2, ry2 + (hovT and 6 or 2))
		if hovT then
			col(g, C.text); g:SetPenWidth(1.5)
			text(g, "DRAG = HOLD " .. string.format("%d", math.floor(h + 0.5)), tx2 + 4, ry1 - 14 * k, 8 * k)
		end
		hits.holds[i] = { x = tx2, a = a }
		end
		if visible then
		-- page start handle (drag = ripple); a big white grip on the current / selected pages
		if a0 >= rx1 - 1 then
			-- F-2.10: coloured like the tile (pose / breakdown / plain key)
			local gc = p.star and C.pose or (p.breakdown and C.brk) or C.plain
			local bh = self.barHover
			local hovE = bh and bh.kind == "edge" and bh.i == i and not d
			if hovE then
				col(g, gc)
				roundFill(g, a - 5, ry1 - 11, a + 6, ry2 + 11, 3)
				col(g, C.bandInk(gc)); g:SetPenWidth(2)
				local my = (ry1 + ry2) / 2
				g:DrawLine(a - 3, my, a + 4, my)
				g:DrawLine(a - 3, my, a - 1, my - 3); g:DrawLine(a - 3, my, a - 1, my + 3)
				g:DrawLine(a + 4, my, a + 2, my - 3); g:DrawLine(a + 4, my, a + 2, my + 3)
				col(g, C.text); g:SetPenWidth(1.5)
				text(g, "DRAG = RIPPLE", a + 8, ry1 - 14 * k, 8 * k)
			elseif i == idx or self.sel[p.frame] then
				col(g, gc)
				roundFill(g, a - 3, ry1 - 8, a + 4, ry2 + 8, 2)
				col(g, C.bandInk(gc)); g:SetPenWidth(1.5)
				g:DrawLine(a - 1, (ry1 + ry2) / 2, a + 2, (ry1 + ry2) / 2)
				g:DrawLine(a - 1, (ry1 + ry2) / 2, a, (ry1 + ry2) / 2 - 2); g:DrawLine(a - 1, (ry1 + ry2) / 2, a, (ry1 + ry2) / 2 + 2)
				g:DrawLine(a + 2, (ry1 + ry2) / 2, a + 1, (ry1 + ry2) / 2 - 2); g:DrawLine(a + 2, (ry1 + ry2) / 2, a + 1, (ry1 + ry2) / 2 + 2)
			else
				col(g, gc)
				roundFill(g, a - 1, ry1 - 5, a + 2, ry2 + 5, 1.5)
			end
			hits.edges[i] = a
		end
		if self.sel[p.frame] then
			col(g, C.sel); g:SetPenWidth(1.8)
			roundRect(g, a, ry1 - 2, math.max(a + 2, b - 1), ry2 + 2, 3)
		end
		end
	end
	-- riffles on the bar: capsule = pasted copy, stacked outline = reference
	for _, c in ipairs(self.copies or {}) do
		local a, b = clampX(fx(c.frame)), clampX(fx(c.frame + c.len))
		if b > a then
			g:SetColor(PURPLE[1], PURPLE[2], PURPLE[3], 255); g:SetPenWidth(2)
			roundRect(g, a - 1, ry1 - 4, b + 1, ry2 + 4, (ry2 - ry1) / 2 + 4)
		end
	end
	if d and d.mode == "hold" then
		local p = pages[d.page]
		col(g, C.text); g:SetPenWidth(1.5)
		local hv = math.floor(d.value + 0.5)
		text(g, "HOLD " .. string.format("%d", hv) .. " = " .. self:Secs(moho, hv), fx(p.frame + d.value) + 4, ry1 - 14 * k, 8 * k)
	end
	-- F-2.16: a time ruler under the bar, so you can see how much time goes by: a tick at every
	-- second (numbered) and a short one every 6 frames. Drawn under the bar, thin and dim, so
	-- they never look like grips or hold ticks and can't be grabbed. Labels and small ticks are
	-- thinned out when the bar is crowded.
	pcall(function()
		local fps = 24
		pcall(function() fps = moho.document:Fps() end)
		if not fps or fps <= 0 then fps = 24 end
		fps = math.floor(fps + 0.5)
		local pxPerF = (rx2 - rx1) / math.max(1, r2 - r1)
		-- 26 Nov (Doug): the ruler follows Settings > PAUSE DISPLAY UNITS.
		--   frames : a mark at every second, labelled with its frame (24, 48, ...); optionally a mark
		--            at every half second too (12, 24, 36, ...)
		--   seconds: a mark at every second, labelled 1, 2, 3 ..., and a small unlabelled tick at
		--            every half second (Doug, 26 Nov)
		local secs = self.pauseUnits == "seconds"
		local half = (secs or self.rulerHalf) and fps % 2 == 0
		local step = half and math.floor(fps / 2) or fps
		local stepPx = pxPerF * step
		if stepPx < 3 then return end
		local lh = 5.5 * k
		local function label(f) return secs and string.format("%d", math.floor(f / fps + 0.5)) or string.format("%d", f) end
		-- label every n marks, so labels don't run into each other (in seconds, only whole seconds are labelled)
		local lstep = secs and fps or step
		local widest = textWidth(label(r2 - r2 % lstep), lh)
		local every = 1
		for _, n in ipairs({ 1, 2, 4, 5, 10, 20, 30, 60, 120, 300 }) do
			every = n
			if pxPerF * lstep * n >= widest + 8 then break end
		end
		local y0 = ry2 + 1.5
		local f = math.max(step, math.ceil(r1 / step) * step)
		while f <= r2 do
			local x = fx(f)
			local onSec = (f % fps == 0)
			col(g, C.textMute, onSec and 255 or 170); g:SetPenWidth(onSec and 1.4 or 1)
			g:DrawLine(x, y0, x, y0 + (onSec and 4 or 3) * k)
			if (f % lstep == 0) and ((f / lstep) % every == 0) then
				local lbl = label(f)
				local lw = textWidth(lbl, lh)
				-- keep clear of the range numbers at both ends
				if x - lw / 2 > rx1 + 16 * k and x + lw / 2 < rx2 - 16 * k then
					g:SetPenWidth(1)
					text(g, lbl, x - lw / 2, y0 + 4.5 * k, lh)
				end
			end
			f = f + step
		end
	end)
	if self.showPlayhead ~= false and cur >= r1 and cur <= r2 then   -- F-2.16: Settings > ADVANCED > Show playhead on Fimeline
		local px = fx(cur)
		g:SetColor(255, 60, 60, 255)
		-- red triangle above the bar (never covers a grip or hold tick)
		local th = 7 * k
		-- F-2.4: map pin. Round head above the bar, point resting on the bar's top edge.
		local pr = 5.5 * k                    -- head radius
		local pcy = ry1 - pr - 5 * k          -- head centre
		g:BeginShape()
		g:AddLine(V(px - pr * 0.82, pcy + pr * 0.55), V(px + pr * 0.82, pcy + pr * 0.55))
		g:AddLine(V(px + pr * 0.82, pcy + pr * 0.55), V(px, ry1 - 1))
		g:AddLine(V(px, ry1 - 1), V(px - pr * 0.82, pcy + pr * 0.55))
		g:EndShape()
		g:FillCirclePixelRadius(V(px, pcy), pr)
		g:SetColor(255, 255, 255, 235)
		g:FillCirclePixelRadius(V(px, pcy), pr * 0.38)
		g:SetColor(255, 60, 60, 255)
		hits.playhead = { px - pr - 3 * k, pcy - pr - 3 * k, px + pr + 3 * k, ry1 - 1 }   -- F-2.8: head only
		-- and a matching one below, pointing up
		g:BeginShape()
		g:AddLine(V(px - th * 0.7, ry2 + th + 3), V(px + th * 0.7, ry2 + th + 3))
		g:AddLine(V(px + th * 0.7, ry2 + th + 3), V(px, ry2 + 2))
		g:AddLine(V(px, ry2 + 2), V(px - th * 0.7, ry2 + th + 3))
		g:EndShape()
	end
	-- range ends
	col(g, C.textMute); g:SetPenWidth(1)
	local s1, s2 = string.format("%d", math.floor(r1 + 0.5)), string.format("%d", math.floor(r2 + 0.5))
	text(g, s1, rx1, ry2 + 2, 6 * k)
	text(g, s2, rx2 - textWidth(s2, 6 * k), ry2 + 2, 6 * k)

	-- heading (v4.0): FRAME n - NAME centred and bold; details beside it in grey;
	-- warnings in red at the left
	do
		local function n0(x) return string.format("%d", math.floor((x or 0) + 0.5)) end
		local head = "FRAME " .. n0(cur)
		-- F-2.16: while dragging in the timing bar, the heading counts the frames as they go by
		if d then
			pcall(function()
				-- F-2.16: with Settings > Pause in seconds, the change is also shown in seconds
				local function signed(n)
					n = math.floor(n + 0.5)
					local str = (n >= 0 and "+" or "") .. string.format("%d", n)
					if self.pauseUnits == "seconds" then
						str = str .. " = " .. (n < 0 and "-" or "+") .. self:Secs(moho, math.abs(n))
					end
					return str
				end
				if d.mode == "ripple" and pages[d.page] then
					head = "FRAME " .. n0(pages[d.page].frame + d.delta) .. " (" .. signed(d.delta) .. ")"
				elseif d.mode == "move" and d.grab then
					head = "FRAME " .. n0(d.grab + d.delta) .. " (" .. signed(d.delta) .. ")"
				elseif d.mode == "hold" then
					head = "HOLD " .. n0(d.value) .. " = " .. self:Secs(moho, math.floor(d.value + 0.5))
				end
			end)
		end
		-- HS-8: on a fab, the hyphen becomes marks for what the fab changes (bone first)
		local marks = {}
		if exact and pages[idx] and not pages[idx].ref then
			marks = { "b" }
			local fl = fabFlags and fabFlags[cur]
			if fl then for _, kd in ipairs(MARK_ORDER) do if fl[kd] then table.insert(marks, kd) end end end
		end
		local head2 = (exact and pages[idx] and pages[idx].name) and pages[idx].name:upper() or nil
		local info = {}
		local ns = 0
		for _ in pairs(self.sel) do ns = ns + 1 end
		local selTxt = (ns > 1) and (ns .. " SELECTED") or nil   -- HS-8: big, like FRAME
		local warn = nil
		for _, r in ipairs(refs) do
			if cur >= r.frame and cur < r.frame + r.len then
				table.insert(info, "IN '" .. (r.name:gsub("^riffle: ", "")) .. "'")
			end
			if r.cut then warn = "! KEY AT " .. string.format("%d", r.cut) .. " CUTS '" .. (r.name:gsub("^riffle: ", "")) .. "' SHORT" end
		end
		for _, c in ipairs(self.copies or {}) do
			if cur >= c.frame and cur <= c.frame + c.len - 1 then table.insert(info, "IN " .. c.name:upper()) end
		end
		if self.rough then table.insert(info, "POSE TEST") end
		-- v7.4 heading: [FRAME n - NAME] big   [IN RIFFLE | ...] medium, not bold   [0.17 S (4 FRAMES)] big
		-- the hold part shows only while the playhead is on a fab's hold
		local holdTxt = nil
		pcall(function()
			local p = pages[idx]
			local hf = p and (p.hold or 0) or 0
			if hf > 0 and cur >= p.frame and cur <= p.frame + hf then
				holdTxt = self:Secs(moho, hf) .. " (" .. n0(hf) .. (hf == 1 and " FRAME)" or " FRAMES)")
			end
		end)
		local hh, ih, gap = 13 * k, 8 * k, 14 * k
		local mid = nil
		local midCol = C.textDim
		if self.note and self.noteFrame == cur then mid = self.note; midCol = C.light and { 30, 140, 60 } or { 150, 230, 150 }
		else self.note = nil; if #info > 0 then mid = table.concat(info, "  |  ") end end
		local mu = 1.8 * k                       -- mark size in the heading
		local mstep = 11 * mu
		local hw = textWidth(head, hh) + (head2 and (textWidth(" - ", hh) + textWidth(head2, hh)) or 0)
		local mw = mid and textWidth(mid, ih) or 0
		local tw2 = holdTxt and textWidth(holdTxt, hh) or 0
		local sw = selTxt and textWidth(selTxt, hh) or 0
		local total = hw + (mid and (gap + mw) or 0) + (holdTxt and (gap + tw2) or 0) + (selTxt and (gap + sw) or 0)
		local x = (left + right) / 2 - total / 2
		local ty = top + 3.5 * k
		-- 26 Nov (Doug, option B): FRAME n ends at a fixed point a little left of centre and the marks
		-- start there, so they stay put whatever the name and info beside them say
		local anchor = (left + right) / 2 - 40 * k
		col(g, C.text); g:SetPenWidth(2.6)
		text(g, head, anchor - textWidth(head, hh), ty, hh)
		x = anchor + 10 * k   -- 26 Nov (Doug): a little more room after the frame number
		if #marks > 0 then
			-- a chip set off from the panel (opposite tone) with an outline
			local chip = C.light and mix(C.panel, BLACK, 0.22) or mix(C.panel, WHITE, 0.22)
			local cw = #marks * mstep + 6 * k
			col(g, chip); roundFill(g, x, ty - 2.5 * k, x + cw, ty + hh + 2.5 * k, 4 * k)
			col(g, C.light and { 60, 60, 66 } or { 200, 200, 206 }); g:SetPenWidth(1)
			roundRect(g, x, ty - 2.5 * k, x + cw, ty + hh + 2.5 * k, 4 * k)
			g:SetPenWidth(2.5)
			hits.marks = {}
			local px = x + 3 * k
			for _, kd in ipairs(marks) do
				drawMark(g, kd, px + mstep / 2, ty + hh / 2, mu)
				table.insert(hits.marks, { px, ty - 3 * k, px + mstep, ty + hh + 3 * k, kind = kd, frame = cur })
				px = px + mstep
			end
			x = x + cw + 6 * k + textWidth(" ", hh)   -- 27 Nov (Doug): one space after the marks
			col(g, C.text); g:SetPenWidth(2.6)
			if head2 then x = text(g, head2, x, ty, hh) end
		elseif head2 then
			x = text(g, "- ", x, ty, hh)
			x = text(g, head2, x, ty, hh)
		end
		if selTxt then
			x = x + gap
			col(g, C.sel)   -- cyan, like selected fages
			text(g, selTxt, x, ty, hh)
			x = x + sw
			col(g, C.text)
		end
		-- 26 Nov (Doug): with FRAME fixed left of centre, long info could run under the window
		-- buttons and vanish. Fit it to the room left, shortening with "..." if it must.
		local limit = right - 8 * k
		for _, nm in ipairs({ "scheme", "mini", "size" }) do
			if hits[nm] then limit = math.min(limit, hits[nm][1] - 6 * k) end
		end
		local function fit(t, h)
			if t == nil then return nil end
			if x + gap + textWidth(t, h) <= limit then return t end
			while #t > 1 and x + gap + textWidth(t .. "...", h) > limit do t = t:sub(1, -2) end
			return (#t > 1) and (t .. "...") or nil
		end
		-- 27 Nov (Doug): the info (green note, POSE TEST, IN 'riffle') is as big as FRAME n; it
		-- shrinks only when it wouldn't fit, and is cut with "..." only below the old small size
		local mh = hh
		if mid then
			local room = limit - x - gap
			local w = textWidth(mid, hh)
			if w > room and room > 0 then mh = math.max(ih, hh * room / w) end
		end
		mid = fit(mid, mh)
		if mid then
			x = x + gap
			g:SetColor(midCol[1], midCol[2], midCol[3], 255); g:SetPenWidth(mh >= 11 * k and 2.2 or 1.3)
			text(g, mid, x, ty + (hh - mh) / 2, mh)
			x = x + textWidth(mid, mh)
		end
		holdTxt = fit(holdTxt, hh)
		if holdTxt then
			x = x + gap
			col(g, C.textDim); g:SetPenWidth(2.2)
			text(g, holdTxt, x, ty, hh)
		end
		if warn then
			g:SetColor(255, 90, 90, 255); g:SetPenWidth(1.5)
			text(g, warn, (hits.titleEnd or (left + 74 * k)) + 8 * k, top + 7 * k, 6.5 * k)   -- in the title bar, right of its buttons
		end
		-- HS-9: clicked a mark in the heading: list the layers it stands for
		local mi = self.markInfo
		if mi and mi.frame == cur then
			local titles = { f = "BONE PROPERTIES (FLIP / PARENT / IK)", b = "BONES", v = "POINTS", o = "LAYER ORDER", s = "SHAPE ORDER", p = "STYLE", h = "SHOWN / HIDDEN" }
			local lines = { titles[mi.kind] or "?" }
			if mi.kind == "b" then
				table.insert(lines, "BONE KEYS ON THIS LAYER")
			else
				local fl = fabFlags and fabFlags[cur]
				local list = fl and fl.ln and fl.ln[mi.kind] or {}
				if #list == 0 then table.insert(lines, "(NONE FOUND)") end
				for _, nm in ipairs(list) do table.insert(lines, nm:upper()) end
			end
			local lh2, pad = 8 * k, 6 * k
			local bw = 0
			for _, l in ipairs(lines) do bw = math.max(bw, textWidth(l, lh2)) end
			bw = bw + 2 * pad
			local bh = #lines * (lh2 + 5 * k) + 2 * pad - 5 * k
			local bx = math.max(left + 4, math.min(right - 4 - bw, mi.x - bw / 2))
			local by = ty + hh + 6 * k
			col(g, C.popup); roundFill(g, bx, by, bx + bw, by + bh, 6 * k)
			col(g, C.sel); g:SetPenWidth(1.5); roundRect(g, bx, by, bx + bw, by + bh, 6 * k)
			local yy = by + pad
			for li, l in ipairs(lines) do
				if li == 1 then col(g, C.sel); g:SetPenWidth(2) else col(g, C.text); g:SetPenWidth(1.3) end
				text(g, l, bx + pad, yy, lh2)
				yy = yy + lh2 + 5 * k
			end
			hits.markBox = { bx, by, bx + bw, by + bh }
		else
			self.markInfo = nil
		end
	end

	-- F-2.12: colour scheme picker. Opens upward from the swatch button, over the canvas.
	hits.schemeCells, hits.schemeBox = nil, nil
	if self.schemePick and hits.scheme then
		pcall(function()
			local list = self.SCHEMES
			local cols = 4
			local rows = math.ceil(#list / cols)
			local cw, ch, gap, pad = 112 * k, 40 * k, 6 * k, 8 * k
			local titleH = 16 * k
			local bw = cols * cw + (cols - 1) * gap + 2 * pad
			local bh = titleH + rows * ch + (rows - 1) * gap + 2 * pad
			local sw = hits.scheme
			local bx2 = math.min(right - 4, sw[3])
			local bx = math.max(left + 4, bx2 - bw); bx2 = bx + bw
			local by2 = sw[2] - 4 * k
			local by = by2 - bh
			g:SetColor(36, 36, 40, 250); roundFill(g, bx, by, bx2, by2, 6 * k)
			g:SetColor(170, 170, 176, 255); g:SetPenWidth(1.5); roundRect(g, bx, by, bx2, by2, 6 * k)
			g:SetColor(235, 235, 240, 255); g:SetPenWidth(1.6)
			text(g, "COLOURS", bx + pad, by + pad, 8 * k)
			hits.schemeBox = { bx, by, bx2, by2 }
			hits.schemeCells = {}
			for i, sc in ipairs(list) do
				local cI, rI = (i - 1) % cols, math.floor((i - 1) / cols)
				local cx = bx + pad + cI * (cw + gap)
				local cy = by + pad + titleH + rI * (ch + gap)
				-- preview: the scheme's own panel with its pose / breakdown / card colours
				local px1, py1, px2, py2 = cx, cy, cx + cw, cy + ch - 12 * k
				col(g, sc.panel or { 40, 40, 40 }); roundFill(g, px1, py1, px2, py2, 3 * k)
				local chips = { sc.pose, sc.brk, sc.style == "band" and sc.card or (sc.card or sc.plain) }
				local chw = (cw - 16 * k) / 3
				for j, c in ipairs(chips) do
					local a = px1 + 4 * k + (j - 1) * (chw + 4 * k)
					col(g, c); roundFill(g, a, py1 + 4 * k, a + chw, py2 - 4 * k, 2 * k)
				end
				if i == (self.scheme or 1) then
					g:SetColor(84, 208, 250, 255); g:SetPenWidth(2.5)
					roundRect(g, px1 - 2, py1 - 2, px2 + 2, py2 + 2, 4 * k)
				else
					g:SetColor(110, 110, 116, 255); g:SetPenWidth(1)
					roundRect(g, px1, py1, px2, py2, 3 * k)
				end
				g:SetColor(225, 225, 230, 255); g:SetPenWidth(1.2)
				local nm = (sc.name or ("SCHEME " .. i)):upper()
				text(g, nm, cx + 1, py2 + 3 * k, 6.5 * k)
				hits.schemeCells[i] = { cx, cy, cx + cw, cy + ch }
			end
		end)
	end

	-- F-2.16: interpolation popup. Opens upward from its button, over the canvas, like the
	-- colour picker: three columns (every fage / this fage or selected / new fages).
	hits.interpCells, hits.interpBox = nil, nil
	if self.interpPick and hits.interp then
		pcall(function()
			local cur = nil
			pcall(function()
				local fi = exact and self:FabInterp(moho, moho.frame) or nil
				cur = fi and fi[1] or nil
			end)
			local colsT = {
				{ title = "EVERY FAGE", items = {
					{ "POSE TEST: ALL STEP", self.MSG_ROUGH, self.rough and true or false },
					{ "BACK TO EACH FAGE'S OWN", self.MSG_SMOOTH, not self.rough } } },
				{ title = "THIS FAGE / SELECTED", items = {} },
				{ title = "NEW FAGES GET", items = { { "MOHO'S DEFAULT", self.MSG_INTERP + 49, self.newInterp == nil } } },
			}
			for i, it in ipairs(self.INTERPS) do
				table.insert(colsT[2].items, { it.label:upper(), self.MSG_INTERP + i, exact and cur == it.mode })
				table.insert(colsT[3].items, { it.label:upper(), self.MSG_INTERP + 50 + i, self.newInterp == it.mode })
			end
			local rowH, pad, cw, gapC = 14 * k, 8 * k, 132 * k, 8 * k
			local nRows = 0
			for _, c in ipairs(colsT) do nRows = math.max(nRows, #c.items) end
			local bw = #colsT * cw + (#colsT - 1) * gapC + 2 * pad
			local bh = 16 * k + nRows * rowH + 2 * pad
			local ib = hits.interp
			local bx = math.max(left + 4, math.min(right - 4 - bw, ib[1] - bw / 2))
			local bx2 = bx + bw
			local by2 = ib[2] - 4 * k
			local by = by2 - bh
			g:SetColor(36, 36, 40, 250); roundFill(g, bx, by, bx2, by2, 6 * k)
			g:SetColor(170, 170, 176, 255); g:SetPenWidth(1.5); roundRect(g, bx, by, bx2, by2, 6 * k)
			hits.interpBox = { bx, by, bx2, by2 }
			hits.interpCells = {}
			for ci, c in ipairs(colsT) do
				local cx = bx + pad + (ci - 1) * (cw + gapC)
				g:SetColor(150, 150, 156, 255); g:SetPenWidth(1.4)
				text(g, c.title, cx, by + pad, 6.5 * k)
				for ri, it in ipairs(c.items) do
					local ry = by + pad + 16 * k + (ri - 1) * rowH
					local cell = { cx - 2, ry - 2, cx + cw, ry + rowH - 2, msg = it[2] }
					table.insert(hits.interpCells, cell)
					if it[3] then
						g:SetColor(84, 208, 250, 255); g:FillCirclePixelRadius(V(cx + 4 * k, ry + 4 * k), 3 * k)
					else
						g:SetColor(110, 110, 116, 255); g:SetPenWidth(1)
						roundRect(g, cx + 1 * k, ry + 1 * k, cx + 7 * k, ry + 7 * k, 3 * k)
					end
					g:SetColor(it[3] and 255 or 220, it[3] and 255 or 220, it[3] and 255 or 226, 255); g:SetPenWidth(1.3)
					text(g, it[1], cx + 12 * k, ry + 1 * k, 6.5 * k)
				end
			end
		end)
	end

	-- F-2.16: tooltip for whatever the pointer rests on (Settings > TOOLTIPS > Show tooltips)
	if self.tip and self.showTips ~= false and not self.mouseIsDown and not self.interpPick and not self.schemePick then
		pcall(function()
			-- 26 Nov (Doug): twice the size, and always the opposite of the panel (contrast)
			local th = 14 * k
			local t = self.tip.text
			local tw3 = textWidth(t, th) + 24 * k
			local tx1 = math.max(left + 4, math.min(right - 4 - tw3, self.tip.x - tw3 / 2))
			local ty2 = self.tip.y - 12 * k
			local ty1 = ty2 - th - 20 * k
			if ty1 < top then ty1 = self.tip.y + 20 * k; ty2 = ty1 + th + 20 * k end
			g:SetColor(0, 0, 0, 60); roundFill(g, tx1 + 2, ty1 + 3, tx1 + tw3 + 2, ty2 + 3, 6 * k)   -- soft shadow
			-- the opposite of the panel, so it always stands out: light tip on dark schemes, dark tip on light ones
			if C.light then
				g:SetColor(28, 28, 32, 250); roundFill(g, tx1, ty1, tx1 + tw3, ty2, 6 * k)
				g:SetColor(150, 150, 156, 255); g:SetPenWidth(1); roundRect(g, tx1, ty1, tx1 + tw3, ty2, 6 * k)
				g:SetColor(245, 245, 248, 255); g:SetPenWidth(2.2)
			else
				g:SetColor(250, 249, 242, 250); roundFill(g, tx1, ty1, tx1 + tw3, ty2, 6 * k)
				g:SetColor(90, 90, 96, 255); g:SetPenWidth(1); roundRect(g, tx1, ty1, tx1 + tw3, ty2, 6 * k)
				g:SetColor(25, 25, 30, 255); g:SetPenWidth(2.2)
			end
			text(g, t, tx1 + 12 * k, ty1 + 10 * k, th)
		end)
	end

	g:Pop()
	self.hits = hits
	self.rx1, self.rx2, self.endF = rx1, rx2, endF
end

-- F-2: the stick-figure editor. The figure of the current frame on the left (the bones exactly
-- where Moho has them), the tools on the right. Click a bone to select it (Shift-click adds),
-- then use the buttons; drag a joint dot to move it. Nothing here changes the rig.
-- F-2.16 (Doug, 25 Nov): with no bone layer, the Fimeline panel shows a message where the fages go.
-- Display only: nothing here can be clicked, and nothing in the file is read or changed.
function T:DrawNoBones(moho, view)
	local g = view:Graphics()
	local W, H = canvasSize(g, view)
	useScheme(self.scheme or 1)
	g:Push()
	local m = g:CurrentTransform(); m:Invert(); g:ApplyMatrix(m)
	g:SetSmoothing(true)
	local k = self.large and 1.5 or 1
	local left, right, bottom = 10, W - 10, H - 8
	local top = bottom - 74 * k
	col(g, C.shadow); roundFill(g, left + 2, top + 3, right + 2, bottom + 3, 10 * k)
	col(g, C.panel); roundFill(g, left, top, right, bottom, 10 * k)
	col(g, C.panelEdge); g:SetPenWidth(1); roundRect(g, left, top, right, bottom, 10 * k)
	-- the fage area, as an empty tray with the message in it
	local tx1, ty1, tx2, ty2 = left + 14 * k, top + 14 * k, right - 14 * k, bottom - 14 * k
	col(g, C.track); roundFill(g, tx1, ty1, tx2, ty2, 7 * k)
	local lh = 9 * k
	local cy = (ty1 + ty2) / 2
	-- F-2.16 (Doug, 25 Nov): Make Bone Layer button on the left of the message
	local blab = "MAKE BONE LAYER"
	local bw = textWidth(blab, 7 * k) + 24 * k
	local br = { tx1 + 10 * k, cy - 14 * k, tx1 + 10 * k + bw, cy + 14 * k }
	self.noBoneBtn = br
	col(g, C.btn); roundFill(g, br[1], br[2], br[3], br[4], 8 * k)
	col(g, C.btnEdge); g:SetPenWidth(1); roundRect(g, br[1], br[2], br[3], br[4], 8 * k)
	col(g, C.text); g:SetPenWidth(1.4 * k)
	text(g, blab, br[1] + 12 * k, cy - 3.5 * k, 7 * k)
	local msg = self.NOBONES
	local w = textWidth(msg, lh)
	local mx = math.max(br[3] + 16 * k, (tx1 + tx2) / 2 - w / 2)
	col(g, C.text); g:SetPenWidth(1.6 * k)
	text(g, msg, mx, cy - lh / 2, lh)
	g:Pop()
end

-- F-2.16 (Doug, 25 Nov): the Make Bone Layer button. Kept minimal on purpose: it does what Moho's
-- New Layer > Bone does (a bone layer above the selected layer, which Moho then selects) and adds
-- one bone, _Root, at strength 0 so it moves no artwork. Nothing else is moved, nested or selected.
-- One Edit > Undo removes it.
function T:MakeBoneLayer(moho)
	local bl = nil
	local ok = pcall(function() bl = moho:CreateNewLayer(MOHO.LT_BONE, true) end)
	if not ok or bl == nil then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Moho didn't make the bone layer.", nil, nil, "OK", nil, nil)
		return
	end
	local okB, err = pcall(function()
		local skel = moho:LayerAsBone(bl):Skeleton()
		local aspect = 4 / 3
		pcall(function() aspect = moho.document:AspectRatio() end)
		local b = skel:AddBone(0)
		b:SetName("_Root")
		local v = LM.Vector2:new_local()
		v:Set(-aspect * 2 / 3, -0.5)
		b.fAnimPos:SetValue(0, v)
		b.fAnimAngle:SetValue(0, math.pi / 2)
		b.fLength = 0.4
		b.fStrength = 0
	end)
	if not okB then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "The bone layer was made, but its bone wasn't.", tostring(err), nil, "OK", nil, nil)
	end
	pcall(function() moho.document:SetDirty() end)
	pcall(function() moho:UpdateUI() end)
	MOHO.Redraw()
	-- 26 Nov (Doug): users nest their own layers (as with Moho's New Layer > Bone). Say so in a
	-- Moho window, like the other explanation boxes (Tutorial Mode; "Show this each time").
	pcall(function()
		self:Explain("boneInfo", "Bone layer made", {
			"The new bone layer has one bone, _Root.",
			"Drag your artwork layers into the bone layer, then bind them to its bones as usual.",
			{ image = "ScriptResources/chz_moho_flipbook/chz_flipbook_icon", text = {
				"Note: If the FIMELINE (Flipbook Timeline) closes while you are using a tool,",
				"just click the Flipbook toolbar icon again. It's normal behaviour!",
			} },
		})
	end)
end

function T:DrawWireEditor(moho, g, k, left, right, top, bottom, hits)
	col(g, C.shadow); roundFill(g, left + 2, top + 3, right + 2, bottom + 3, 10 * k)
	col(g, C.panel); roundFill(g, left, top, right, bottom, 10 * k)
	col(g, C.title); roundFill(g, left, top, right, top + 30 * k, 10 * k)
	col(g, C.panel); fillRect(g, left + 1, top + 20 * k, right - 1, top + 30 * k)
	col(g, C.titleLine); g:SetPenWidth(1); g:DrawLine(left + 1, top + 20 * k, right - 1, top + 20 * k)
	col(g, C.panelEdge); g:SetPenWidth(1); roundRect(g, left, top, right, bottom, 10 * k)
	local segs = {}
	pcall(function() segs = self:PoseSegments(moho, moho.frame, true, true) end)
	local wf = self:WireSettings(moho)
	self.wfSel = self.wfSel or {}
	local sel = self.wfSel
	local nSel, oneName, anyOn = 0, nil, false
	for nm in pairs(sel) do nSel = nSel + 1; oneName = nm end
	for _, q in ipairs(segs) do if sel[q.name] and q.on then anyOn = true end end

	-- title bar
	col(g, C.text); g:SetPenWidth(2.4)
	text(g, "STICK FIGURE SETUP", left + 12, top + 4.5 * k, 11 * k)
	col(g, C.textDim); g:SetPenWidth(1.3)
	local tip = "CLICK A BONE TO SELECT IT (SHIFT-CLICK ADDS).  DRAG A DOT TO MOVE A JOINT.  YOUR RIG IS NOT CHANGED."
	text(g, tip, left + 12 + textWidth("STICK FIGURE SETUP", 11 * k) + 18 * k, top + 7 * k, 6.5 * k)

	-- the tool column
	hits.wfBtns = {}
	local colW = 172 * k
	local cx2 = right - 12
	local cx1 = cx2 - colW
	local rows = 9
	local availH = (bottom - 10) - (top + 28 * k)
	local gapY = 5 * k
	local rh = math.max(14 * k, math.min(26 * k, (availH - gapY * (rows - 1)) / rows))
	local y = top + 28 * k
	local function btn(r, label, id, on, tone)
		local live = (on ~= false)
		col(g, tone or C.btn, live and 255 or 110); roundFill(g, r[1], r[2], r[3], r[4], 6 * k)
		col(g, C.btnEdge); g:SetPenWidth(1); roundRect(g, r[1], r[2], r[3], r[4], 6 * k)
		if label then
			col(g, tone and C.bandInk(tone) or C.btnIcon, live and 255 or 90); g:SetPenWidth(1.7)
			local lh = math.min(7.5 * k, (r[4] - r[2]) * 0.42)
			text(g, label, (r[1] + r[3]) / 2 - textWidth(label, lh) / 2, (r[2] + r[4]) / 2 - lh / 2, lh)
		end
		if live then hits.wfBtns[#hits.wfBtns + 1] = { r[1], r[2], r[3], r[4], id = id } end
	end
	local function label(txt)
		col(g, C.textDim); g:SetPenWidth(1.3)
		local lh = math.min(6.5 * k, rh * 0.4)
		while #txt > 1 and textWidth(txt, lh) > colW do txt = txt:sub(1, -2) end
		text(g, txt, cx1, y + (rh - lh) / 2, lh)
		y = y + rh * 0.62 + gapY * 0.4
	end
	local function pair(l1, id1, l2, id2, on, tone1, tone2)
		local mid = (cx1 + cx2) / 2
		btn({ cx1, y, mid - 3 * k, y + rh }, l1, id1, on, tone1)
		btn({ mid + 3 * k, y, cx2, y + rh }, l2, id2, on, tone2)
		y = y + rh + gapY
	end
	-- what is selected
	local what = (nSel == 0) and "NOTHING SELECTED" or (nSel == 1 and oneName:upper() or (nSel .. " BONES SELECTED"))
	col(g, nSel > 0 and C.sel or C.textDim); g:SetPenWidth(1.8)
	do
		local lh = math.min(8 * k, rh * 0.5)
		local s = what
		while #s > 1 and textWidth(s, lh) > colW do s = s:sub(1, -2) end
		text(g, s, cx1, y + (rh * 0.7 - lh) / 2, lh)
		y = y + rh * 0.7 + gapY * 0.5
	end
	-- hide / show the selection
	btn({ cx1, y, cx2, y + rh }, (nSel > 0 and not anyOn) and "SHOW" or "HIDE", "hide", nSel > 0)
	y = y + rh + gapY
	-- the icon bank: plain stick, then the shapes
	do
		local kinds = { "none", "head", "rect", "circle", "tri", "star" }
		local bw = (colW - 5 * 4 * k) / 6
		local cur = nil
		if nSel == 1 then
			cur = wf.icon[oneName]
			if cur == nil and oneName:lower():find("head", 1, true) then cur = "head" end
			cur = cur or "none"
		end
		for j, kd in ipairs(kinds) do
			local r = { cx1 + (j - 1) * (bw + 4 * k), y, cx1 + (j - 1) * (bw + 4 * k) + bw, y + rh }
			btn(r, nil, "icon:" .. kd, nSel > 0, (cur == kd) and C.sel or nil)
			local ic = (cur == kd) and C.bandInk(C.sel) or C.btnIcon
			col(g, ic, nSel > 0 and 255 or 90)
			local mx, my, R = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2, math.min(bw, rh) * 0.3
			if kd == "none" then boneShape(g, mx, my + R * 1.1, mx, my - R * 1.1, R * 0.45)
			else drawIcon(g, kd, mx, my, 0, -1, R) end
		end
		y = y + rh + gapY
	end
	pair("SMALLER", "size-", "BIGGER", "size+", nSel > 0)
	pair("TURN LEFT", "turn+", "TURN RIGHT", "turn-", true)
	label(nSel > 0 and "SELECTED BONES, 15 DEGREES" or "WHOLE FIGURE, 90 DEGREES")
	btn({ cx1, y, cx2, y + rh }, "FLIP WHOLE FIGURE", "flip", true)
	y = y + rh + gapY
	pair("SHOW ALL", "showall", "RESET", "reset", true)
	btn({ cx1, bottom - 10 - rh, cx2, bottom - 10 }, "DONE", "done", true, { 58, 150, 92 })

	-- the figure
	local ax1, ay1, ax2, ay2 = left + 12, top + 28 * k, cx1 - 14 * k, bottom - 10
	col(g, C.card); roundFill(g, ax1, ay1, ax2, ay2, 6 * k)
	col(g, C.cardEdge); g:SetPenWidth(1); roundRect(g, ax1, ay1, ax2, ay2, 6 * k)
	hits.wfArea = { ax1, ay1, ax2, ay2 }
	if wf.path == "(unsaved)" then
		g:SetColor(214, 120, 30, 255); g:SetPenWidth(1.4)
		text(g, "SAVE THE .MOHO FILE FIRST TO KEEP THESE SETTINGS.", ax1 + 10, ay1 + 8 * k, 6.5 * k)
	end
	if #segs == 0 then
		col(g, C.ink); g:SetPenWidth(1.5)
		text(g, "NO BONES ON THIS LAYER", ax1 + 14, ay1 + 24 * k, 9 * k)
		self.wfXf = nil
		return
	end
	-- fit to the bones that are shown (plus hidden body bones); far-off control bones (dials,
	-- targets) don't stretch the frame, and are drawn only if they fall inside it
	local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
	for _, q in ipairs(segs) do
		if q.on or not q.ctrl then
			x1 = math.min(x1, q[1], q[3]); x2 = math.max(x2, q[1], q[3])
			y1 = math.min(y1, q[2], q[4]); y2 = math.max(y2, q[2], q[4])
		end
	end
	if x1 == math.huge then x1, y1, x2, y2 = -1, -1, 1, 1 end
	local inBox = function(q)
		local mx, my = (x2 - x1) * 0.15, (y2 - y1) * 0.15
		return math.min(q[1], q[3]) >= x1 - mx and math.max(q[1], q[3]) <= x2 + mx
			and math.min(q[2], q[4]) >= y1 - my and math.max(q[2], q[4]) <= y2 + my
	end
	local pad = 18 * k
	local sc = math.min((ax2 - ax1 - 2 * pad) / math.max(1e-6, x2 - x1), (ay2 - ay1 - 2 * pad) / math.max(1e-6, y2 - y1))
	local ox = (ax1 + ax2) / 2 - (x1 + x2) / 2 * sc
	local oy = (ay1 + ay2) / 2 + (y1 + y2) / 2 * sc
	local vis = {}
	for _, q in ipairs(segs) do if q.on or inBox(q) then vis[#vis + 1] = q end end
	self.wfXf = { sc = sc, ox = ox, oy = oy, segs = vis }
	local figH = math.max((y2 - y1) * sc, 40 * k)
	if self.wfArt and self.wfArt.items and #self.wfArt.items > 0 and (wf.figRot or 0) == 0 and not wf.figFlip then
		pcall(function() drawArt(g, self.wfArt, ox, oy, sc, k, 0.28) end)
		pcall(function() g:SetSmoothing(true) end)
	end
	-- hidden bones: faint and dashed
	for _, q in ipairs(vis) do
		if not q.on then
			local sx1, sy1, sx2, sy2 = ox + q[1] * sc, oy - q[2] * sc, ox + q[3] * sc, oy - q[4] * sc
			col(g, sel[q.name] and C.sel or mix(C.ink, C.card, 0.55)); g:SetPenWidth(1.5)
			local len = math.sqrt((sx2 - sx1) ^ 2 + (sy2 - sy1) ^ 2)
			local nseg = math.max(1, math.floor(len / (5 * k)))
			for d = 0, nseg - 1, 2 do
				local a, b = d / nseg, math.min(1, (d + 1) / nseg)
				g:DrawLine(sx1 + (sx2 - sx1) * a, sy1 + (sy2 - sy1) * a, sx1 + (sx2 - sx1) * b, sy1 + (sy2 - sy1) * b)
			end
		end
	end
	-- a glow under the selected bones, then the figure as the fages will show it
	for _, q in ipairs(vis) do
		if q.on and sel[q.name] then
			local sx1, sy1, sx2, sy2 = ox + q[1] * sc, oy - q[2] * sc, ox + q[3] * sc, oy - q[4] * sc
			col(g, C.sel, 150); g:SetPenWidth(9 * k)
			g:DrawLine(sx1, sy1, sx2, sy2)
			g:FillCirclePixelRadius(V(sx1, sy1), 6.5 * k)
		end
	end
	drawSticks(g, vis, ox, oy, sc, k * 1.6, C.ink, figH, nil, true)
	-- joints: a handle at the base of every visible bone (orange once moved or turned)
	for _, q in ipairs(vis) do
		if q.on then
			local sx1, sy1 = ox + q[1] * sc, oy - q[2] * sc
			col(g, C.card); g:FillCirclePixelRadius(V(sx1, sy1), 4.2 * k)
			if wf.nudge[q.name] or (wf.rot[q.name] or 0) ~= 0 then g:SetColor(240, 150, 40, 255)
			elseif sel[q.name] then col(g, C.sel) else g:SetColor(70, 140, 230, 255) end
			g:FillCirclePixelRadius(V(sx1, sy1), 3 * k)
		end
	end
	-- the bone under the pointer is named
	if self.wfHover then
		col(g, C.ink); g:SetPenWidth(1.5)
		text(g, self.wfHover, ax1 + 10, ay2 - 13 * k, 8 * k)
	end
end

-- what is under the pointer in the editor: a joint (to drag) or a bone
function T:WireHit(x, y)
	local xf = self.wfXf
	if not xf then return nil end
	local best, bestD = nil, 8 * ((self.large and 1.5) or 1)
	for _, q in ipairs(xf.segs) do
		if q.on then
			local sx, sy = xf.ox + q[1] * xf.sc, xf.oy - q[2] * xf.sc
			local dd = math.sqrt((x - sx) ^ 2 + (y - sy) ^ 2)
			if dd < bestD then best, bestD = { joint = q.name, name = q.name, on = true, ctrl = q.ctrl }, dd end
		end
	end
	if best then return best end
	bestD = 8
	for _, q in ipairs(xf.segs) do
		local x1, y1 = xf.ox + q[1] * xf.sc, xf.oy - q[2] * xf.sc
		local x2, y2 = xf.ox + q[3] * xf.sc, xf.oy - q[4] * xf.sc
		local dx, dy = x2 - x1, y2 - y1
		local L2 = dx * dx + dy * dy
		local t = L2 > 0 and math.max(0, math.min(1, ((x - x1) * dx + (y - y1) * dy) / L2)) or 0
		local dd = math.sqrt((x - (x1 + t * dx)) ^ 2 + (y - (y1 + t * dy)) ^ 2)
		if dd < bestD then best, bestD = { bone = q.name, name = q.name, on = q.on, ctrl = q.ctrl }, dd end
	end
	return best
end

-- one of the editor's buttons was pressed
function T:WireButton(moho, id)
	local wf = self:WireSettings(moho)
	local sel = self.wfSel or {}
	local nSel = 0
	for _ in pairs(sel) do nSel = nSel + 1 end
	if id == "done" then
		self.wfEdit = false; self.wfSel = {}
		if self:WirePath(moho) then self:SaveWire(moho) end
		self.note = "STICK FIGURES SAVED"; self.noteFrame = moho.frame
	elseif id == "reset" then
		if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Reset the stick figures for this file?",
			"Every hidden, moved and turned bone, and every icon, goes back to normal.", nil, "Reset", "Cancel", nil) == 0 then
			wf.hide, wf.show, wf.nudge, wf.rot, wf.icon, wf.isz, wf.figRot, wf.figFlip = {}, {}, {}, {}, {}, {}, 0, false
			self.wfSel = {}
		end
	elseif id == "showall" then
		wf.hide = {}
	elseif id == "flip" then
		wf.figFlip = not wf.figFlip
	elseif id == "turn+" or id == "turn-" then
		local dir = (id == "turn+") and 1 or -1
		if nSel == 0 then
			wf.figRot = ((wf.figRot or 0) + dir * 90) % 360
		else
			for nm in pairs(sel) do
				local v = ((wf.rot[nm] or 0) + dir * 15 + 180) % 360 - 180
				wf.rot[nm] = (math.abs(v) > 0.01) and v or nil
			end
		end
	elseif id == "size+" or id == "size-" then
		for nm in pairs(sel) do
			local v = (wf.isz[nm] or 1) * ((id == "size+") and 1.25 or 0.8)
			wf.isz[nm] = math.max(0.3, math.min(5, v))
			if wf.icon[nm] == nil then
				-- sizing a bone with no icon of its own: a head-named bone keeps its head, others get a circle
				wf.icon[nm] = nm:lower():find("head", 1, true) and "head" or "circle"
			end
		end
	elseif id == "hide" then
		local anyOn = false
		for _, q in ipairs(self.wfXf and self.wfXf.segs or {}) do if sel[q.name] and q.on then anyOn = true end end
		for _, q in ipairs(self.wfXf and self.wfXf.segs or {}) do
			if sel[q.name] then
				if anyOn then wf.hide[q.name] = true; wf.show[q.name] = nil
				else wf.hide[q.name] = nil; if q.ctrl and not self.showCtrl then wf.show[q.name] = true end end
			end
		end
	elseif id:sub(1, 5) == "icon:" then
		local kd = id:sub(6)
		for nm in pairs(sel) do
			if kd == "none" then
				-- a plain stick; a head-named bone needs "none" written down to lose its head
				wf.icon[nm] = nm:lower():find("head", 1, true) and "none" or nil
				if wf.icon[nm] == nil then wf.isz[nm] = nil end
			else
				wf.icon[nm] = kd
			end
		end
	end
	self:SaveWire(moho)
	self.segCache = {}
end

function T:Flash(view)
	local g = view:Graphics()
	local W, H = canvasSize(g, view)
	g:Push()
	local m = g:CurrentTransform(); m:Invert(); g:ApplyMatrix(m)
	g:SetColor(255, 255, 255, 140)
	fillRect(g, 0, 0, W, H)
	g:Pop()
	view:RefreshView()
	LM.Snooze(70)
end

-- ---------------- tool events ----------------
function T:DrawMe(moho, view)
	if not self:HasBones(moho) then pcall(function() self:DrawNoBones(moho, view) end); return end   -- F-2.16
	moho = self:Wrap(moho)
	local tool, onPts = self:CanvasTool()
	if tool and tool.DrawMe then pcall(function() tool:DrawMe(onPts and self.realMoho or moho, view) end) end
	local ok, err = pcall(function() self:DrawStrip(moho, view) end)
	if not ok then self.drawError = err end
	-- v8.1: if the fimeline failed to draw, say why on the canvas (red, top left)
	-- instead of showing nothing; also printed once to the Lua console
	if not ok then
		pcall(function()
			local g = view:Graphics()
			g:Push()
			local m = g:CurrentTransform(); m:Invert(); g:ApplyMatrix(m)
			g:SetColor(255, 60, 60, 255)
			local msg = "FLIPBOOK DRAW ERROR: " .. tostring(err):gsub("^.*[\\/]", "")
			local y = 12
			for i = 1, #msg, 90 do text(g, msg:sub(i, i + 89), 12, y, 10); y = y + 16 end
			g:Pop()
		end)
		if self.lastPrintedErr ~= tostring(err) then
			self.lastPrintedErr = tostring(err)
			print("Flipbook draw error: " .. tostring(err))
		end
	end
end

function T:FrameFromX(x)
	if not self.rx1 then return nil end
	local t = (x - self.rx1) / math.max(1, self.rx2 - self.rx1)
	t = math.max(0, math.min(1, t))
	local r1, r2 = self.r1 or 1, self.r2 or self.endF
	return math.floor(r1 + t * (r2 - r1) + 0.5)
end


function T:FramesPerPixel() return ((self.r2 or self.endF) - (self.r1 or 1)) / math.max(1, self.rx2 - self.rx1) end
local function snap4(n, alt) if alt then return math.floor(n / 4 + 0.5) * 4 end return n end

function T:OnMouseDown(moho, e)
	if not self:HasBones(moho) then   -- F-2.16: only the Make Bone Layer button works without a bone layer
		local r = self.noBoneBtn
		local x, y = nil, nil
		pcall(function() x, y = e.pt.x, e.pt.y end)
		if r and x and x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4] then self:MakeBoneLayer(moho) end
		return
	end
	self.mouseIsDown = true
	moho = self:Wrap(moho)
	if self.wfEdit then
		-- F-2: buttons act on the selection; a click on a bone selects it; a joint can be dragged
		local x, y = e.pt.x, e.pt.y
		local h = self.hits or {}
		local wf = self:WireSettings(moho)
		self.wfDrag = nil
		self.wfSel = self.wfSel or {}
		local pressed = nil
		for _, b in ipairs(h.wfBtns or {}) do if inRect(b, x, y) then pressed = b.id end end
		if pressed then
			self:WireButton(moho, pressed)
		else
			local hit = self:WireHit(x, y)
			if hit then
				if e.shiftKey then
					if self.wfSel[hit.name] then self.wfSel[hit.name] = nil else self.wfSel[hit.name] = true end
				else
					self.wfSel = { [hit.name] = true }
				end
				if hit.joint then
					local n = wf.nudge[hit.joint] or { 0, 0 }
					self.wfDrag = { name = hit.joint, x0 = x, y0 = y, n0 = { n[1], n[2] }, moved = false }
				end
			elseif inRect(h.wfArea, x, y) and not e.shiftKey then
				self.wfSel = {}
			end
		end
		self.segCache = {}
		e.view:DrawMe()
		return
	end
	local x, y = e.pt.x, e.pt.y
	local h = self.hits
	self.drag = nil
	self.canvasTool = nil   -- v7.7
	self.tip = nil   -- F-2.16
	if h and self.interpPick then
		-- F-2.16: the interpolation popup is open: an item applies, anything else just closes it
		local pick = nil
		for _, c in ipairs(h.interpCells or {}) do if inRect(c, x, y) then pick = c.msg end end
		self.interpPick = nil
		if pick then
			local rm = self.realMoho
			pcall(function() self:HandleMessage(rm, e.view, pick) end)
			self:BuildInterpMenu()
		end
		e.view:DrawMe(); return
	end
	if h and h.interp and inRect(h.interp, x, y) then   -- F-2.16: opens the Interpolation window
		self.mouseIsDown = false
		self:InterpDialog(moho)
		e.view:DrawMe(); return
	end
	if h and self.schemePick then
		-- F-2.12: the colour popup is open: a cell picks, anything else just closes it
		for i, r in pairs(h.schemeCells or {}) do
			if inRect(r, x, y) then
				self.scheme = i
				self.note = "COLOURS: " .. self.SCHEMES[i].name:upper()
				self.noteFrame = moho.frame
				break
			end
		end
		self.schemePick = nil
		e.view:DrawMe(); return
	end
	if h then
		-- F-2.16: click a mark in the heading to go to its layer; click again for the next layer
		-- it lists (bone marks go to the bone layer). Hovering still shows the list.
		for _, m in ipairs(h.marks or {}) do
			if inRect(m, x, y) then
				self:GoToMarkLayer(moho, m.kind, m.frame)
				e.view:DrawMe(); return
			end
		end
		if self.markInfo then
			local wasBox = inRect(h.markBox, x, y)
			self.markInfo = nil
			if wasBox then e.view:DrawMe(); return end
		end
		if inRect(h.size, x, y) then
			-- F-2.16: maximize / restore down (from minimized, it opens again at full size)
			if self.mini then self.mini = false; self.large = true else self.large = not self.large end
			e.view:DrawMe(); return
		end
		if h.mini and inRect(h.mini, x, y) then   -- F-2.16: minimize / restore
			self.mini = not self.mini
			self.tip = nil
			e.view:DrawMe(); return
		end
		if h.scheme and inRect(h.scheme, x, y) and not e.shiftKey then   -- F-2.12: open the picker
			self.schemePick = true
			e.view:DrawMe(); return
		end
		if h.scheme and inRect(h.scheme, x, y) then   -- GZ-2: Shift-click steps through the schemes
			local n = #self.SCHEMES
			self.scheme = ((self.scheme or 1) - 1 + (e.shiftKey and -1 or 1)) % n + 1
			self.note = "COLOURS: " .. self.SCHEMES[self.scheme].name:upper() .. "  (" .. self.scheme .. " OF " .. n .. ")"
			self.noteFrame = moho.frame
			e.view:DrawMe(); return
		end
		if h.addHold and inRect(h.addHold, x, y) then self:AddHoldToFabs(moho, 1); e.view:DrawMe(); return end
		if h.subHold and inRect(h.subHold, x, y) then self:AddHoldToFabs(moho, -1); e.view:DrawMe(); return end
		if h.holdChip and inRect(h.holdChip, x, y) then
			if self:AskHold() then self.holdOn = not self.holdOn end   -- F-2.16: explains itself first
			moho:UpdateUI(); e.view:DrawMe(); return
		end
		if h.jumpChip and inRect(h.jumpChip, x, y) then
			if self:AskJump() then self.jump = (self.jump == false) end   -- 26 Nov: explains itself first
			moho:UpdateUI(); e.view:DrawMe(); return
		end
		-- v5.4: number buttons step through the presets (Shift = back)
		local function cycle(list, cur, back)
			cur = cur or 0
			if back then
				for i = #list, 1, -1 do if list[i] < cur then return list[i] end end
				return list[#list]
			end
			for _, v in ipairs(list) do if v > cur then return v end end
			return list[1]
		end
		-- v5.8: double click on a number to type a value (the first click's step is undone)
		local function numClick(which, field, list)
			local now = os.clock()
			local lc = self.lastNumClick
			local dbl = e.doubleClick or (lc and lc.which == which and (now - lc.t) < 0.45)
			if dbl then
				self.lastNumClick = nil
				if lc and lc.which == which then self[field] = lc.before end
				local v
				if which == "pauseS" then
					v = self:AskSeconds("Pause: seconds to rest (e.g. 0.25)", self[field])   -- F-2.16
				else
					v = self:AskNumber(which == "jump" and "Jump after capture: frames" or
						(which == "hold" and "Hold: frames each new fage holds" or "Pause: frames to rest"), self[field])
				end
				if v then self[field] = v end
			else
				self.lastNumClick = { which = which, t = now, before = self[field] }
				self[field] = cycle(list, self[field], e.shiftKey)
			end
			self:BuildSettings(); moho:UpdateUI(); e.view:DrawMe()
		end
		if h.jumpNum and inRect(h.jumpNum, x, y) then numClick("jump", "step", self.STEPS); return end
		if h.holdNum and inRect(h.holdNum, x, y) then self.holdOn = true; numClick("hold", "holdDefault", self.HOLDS); return end
		if h.pauseChip and inRect(h.pauseChip, x, y) then self:InsertPause(moho); e.view:DrawMe(); return end
		if h.poseTest and inRect(h.poseTest, x, y) then   -- F-2.16
			self:SetRough(moho, not self.rough); self:BuildInterpMenu()
			e.view:DrawMe(); return
		end
		if h.pauseNum and inRect(h.pauseNum, x, y) then
			if self.pauseUnits == "seconds" then numClick("pauseS", "pauseSecs", self.PAUSE_SECS)   -- F-2.16
			else numClick("pause", "pauseLen", self.PAUSES) end
			return
		end
		if h.claim and inRect(h.claim, x, y) then   -- 26 Nov: hazard-tape fage = Claim Hand-Keyed Fages
			self.mouseIsDown = false
			self:ConvertWhite(moho)
			moho:UpdateUI(); e.view:DrawMe(); return
		end
		if h.repair and inRect(h.repair, x, y) then   -- 26 Nov: dotted-red fage = Repair Broken Fages
			self.mouseIsDown = false
			self:RepairFlow(moho, e.view)
			moho:UpdateUI(); e.view:DrawMe(); return
		end
		if h.rename and inRect(h.rename, x, y) then   -- 26 Nov: T = Rename This Fage
			-- the fage under the playhead; if the playhead is between fages and one fage is selected, that one
			local onFage = false
			pcall(function() self:ReadPages(moho); onFage = self:IndexOfFrame(moho.frame) ~= nil end)
			if not onFage then
				local only, count = nil, 0
				for f, v in pairs(self.sel or {}) do if v then only = f; count = count + 1 end end
				if count == 1 then moho:SetCurFrame(only) end
			end
			self:RenameFage(moho); moho:UpdateUI(); e.view:DrawMe(); return
		end
		if h.refresh and inRect(h.refresh, x, y) then   -- 26 Nov: Refresh Preview Images (title bar, top-left)
			self:RefreshPreviewImages(moho); moho:UpdateUI(); e.view:DrawMe(); return
		end
		if h.zero and inRect(h.zero, x, y) then   -- F-2.16: like Moho's button - to frame 0, then back
			local f = moho.frame
			if f ~= 0 then self.zeroBack = f; moho:SetCurFrame(0)
			elseif self.zeroBack then moho:SetCurFrame(self.zeroBack); self.zeroBack = nil end   -- 26 Nov: back once, then forget
			moho:UpdateUI(); e.view:DrawMe(); return
		end
		if h.del and inRect(h.del, x, y) then self:DeletePage(moho); moho:UpdateUI(); e.view:DrawMe(); return end   -- v7.0
		-- v7.9: Shift-click jumps to the first / last fab
		if h.prev and inRect(h.prev, x, y) then self:GoPage(moho, e.shiftKey and -100000 or -1); e.view:DrawMe(); return end
		if h.next and inRect(h.next, x, y) then self:GoPage(moho, e.shiftKey and 100000 or 1); e.view:DrawMe(); return end
		if h.modeS and inRect(h.modeS, x, y) then self.snapType = "key"; moho:UpdateUI(); e.view:DrawMe(); return end
		if h.modeB and inRect(h.modeB, x, y) then self.snapType = "breakdown"; moho:UpdateUI(); e.view:DrawMe(); return end
		if inRect(h.cam, x, y) and self:SelectedRun() then
			self:MakeRiffleAsk(moho)
			moho:UpdateUI(); e.view:DrawMe(); return
		end
		if inRect(h.cam, x, y) then
			self:Flash(e.view)
			local f0 = moho.frame
			local had = self:NameAt(moho, f0)
			if self:Snapshot(moho, e.shiftKey) ~= false then self:AfterCapture(moho, f0, had) end
			moho:UpdateUI()
			e.view:DrawMe(); return
		end
		for _, c in ipairs(h.caps or {}) do
			if inRect(c, x, y) then
				-- grab the riffle: its fabs become the selection; drag slides them (click just selects)
				self.sel = {}
				local firstI
				for i, p in ipairs(self.pages) do
					if p.frame >= c.a and p.frame <= c.b then self.sel[p.frame] = true; firstI = firstI or i end
				end
				if firstI then
					self.drag = { mode = "move", tilePage = firstI, grab = self.pages[firstI].frame, delta = 0, startX = x,
						pending = true, capsule = c.a }
				end
				e.view:DrawMe(); return
			end
		end
		for i, r in pairs(h.tiles) do
			if inRect(r, x, y) and self.pages[i] then
				-- decided on release (click = select/go) or on movement (drag = move)
				self.drag = { mode = "move", tilePage = i, grab = self.pages[i].frame, delta = 0, startX = x,
					pending = true, ctrl = e.ctrlKey, shift = e.shiftKey, alt = e.altKey }
				return
			end
		end
		if h.playhead and inRect(h.playhead, x, y) then
			-- F-2.4: the pin always scrubs, whatever white line is under it
			self.drag = "scrub"
			local f = self:FrameFromX(x)
			if f then moho:SetCurFrame(f); moho:UpdateUI() end
			e.view:DrawMe(); return
		end
		if inRect(h.ruler, x, y) then
			-- hold tick first (it sits inside the block), then page starts
			-- F-2.11: the fage whose line was pressed becomes the selection (Ctrl adds)
			local function pick(i)
				pcall(function()
					local f = self.pages[i].frame
					if not e.ctrlKey then self.sel = {} end
					self.sel[f] = true
					self.anchor = f
					self:ApplySelColours(moho)
					-- F-2.16: the playhead goes to the fage you picked
					self.followFrame = f
					if f ~= moho.frame then moho:SetCurFrame(f); moho:UpdateUI() end
				end)
			end
			for i, hh in pairs(h.holds) do
				if math.abs(x - hh.x) <= 4 and x > hh.a + 2 and self.pages[i] then
					pick(i)
					self.drag = { mode = "hold", page = i, startX = x, value = self.pages[i].hold, start = self.pages[i].hold, delta = 0 }
					e.view:DrawMe(); return
				end
			end
			for i, ex in pairs(h.edges) do
				if i > 1 and x >= ex - 8 and x <= ex + 2 then
					if self.pages[i] then pick(i) end
					self.drag = { mode = "ripple", page = i, delta = 0, startX = x }
					e.view:DrawMe(); return
				end
			end
			self.drag = "scrub"
			local f = self:FrameFromX(x)
			if f then moho:SetCurFrame(f); moho:UpdateUI() end
			e.view:DrawMe(); return
		end
	end
	-- 26 Nov (Doug): a click on a blank part of the Fimeline clears the selection, and never
	-- reaches Moho's bone tool underneath (Ctrl-click leaves the selection as it is)
	if h and h.panel and inRect(h.panel, x, y) then
		if not e.ctrlKey then
			self.sel = {}
			self.followFrame = moho.frame   -- following must not re-select the fage under the playhead
			pcall(function() self:ApplySelColours(moho) end)
			moho:UpdateUI()
		end
		self.mouseIsDown = false
		e.view:DrawMe(); return
	end
	-- posing: remember if we're on a page with an Extra-key hold, to keep it in step
	self.editPage = nil
	pcall(function()
		self:ReadPages(moho)
		local idx, exact = self:CurrentIndex(moho.frame)
		local p = exact and self.pages[idx]
		if p and p.hold > 0 and p.native == 0 then self.editPage = { frame = p.frame, hold = p.hold } end
	end)
	local tool, onPts = self:CanvasTool()
	self.canvasPts = onPts
	-- v7.7: remember which Moho tool got the press, so only it gets the drag and release
	self.canvasTool = tool
	if tool then tool:OnMouseDown(onPts and self.realMoho or moho, e) end
end

function T:NonDragMouseMove() return true end   -- v10.0: hover over heading marks

function T:OnMouseMoved(moho, e)
	if not self:HasBones(moho) then return end   -- F-2.16
	moho = self:Wrap(moho)
	if self.wfEdit then
		local x, y = e.pt.x, e.pt.y
		if self.wfDrag and self.mouseIsDown and self.wfXf then
			local wf = self:WireSettings(moho)
			local d = self.wfDrag
			if math.abs(x - d.x0) + math.abs(y - d.y0) > 3 then d.moved = true end
			if d.moved then
				-- screen drag -> figure space; undo the whole-figure turn / flip so the joint follows the pointer
				local dx, dy = (x - d.x0) / self.wfXf.sc, -(y - d.y0) / self.wfXf.sc
				local fr = math.rad(-(wf.figRot or 0))
				dx, dy = math.cos(fr) * dx - math.sin(fr) * dy, math.sin(fr) * dx + math.cos(fr) * dy
				if wf.figFlip then dx = -dx end
				wf.nudge[d.name] = { d.n0[1] + dx, d.n0[2] + dy }
				self.segCache = {}
				e.view:DrawMe()
			end
		else
			local hit = self:WireHit(x, y)
			local nm = hit and (hit.joint or hit.bone) or nil
			if nm ~= self.wfHover then self.wfHover = nm; e.view:DrawMe() end
		end
		return
	end
	-- v10.0: no button down = hovering. Resting on a heading mark opens its list of layers;
	-- moving off closes it (unless it was opened by a click).
	-- (v10.1: also counts as hovering when a press started nothing - e.g. a dialog box swallowed
	-- the button release, which would otherwise switch hover off until the next click)
	if not self.mouseIsDown or (self.drag == nil and self.canvasTool == nil) then
		local h = self.hits
		local over = nil
		for _, m in ipairs((h and h.marks) or {}) do if inRect(m, e.pt.x, e.pt.y) then over = m end end
		local mi = self.markInfo
		if over then
			if not (mi and mi.kind == over.kind and mi.frame == over.frame) then
				self.markInfo = { kind = over.kind, frame = over.frame, x = (over[1] + over[3]) / 2, hover = true }
				e.view:DrawMe()
			end
		elseif mi and mi.hover and not inRect(h and h.markBox, e.pt.x, e.pt.y) then
			self.markInfo = nil
			e.view:DrawMe()
		end
		-- F-2.10: resting on a bar grip / hold tick (same hit rules as a press; pin head excluded)
		local bh = nil
		local x, y = e.pt.x, e.pt.y
		if h and h.ruler and inRect(h.ruler, x, y) and not (h.playhead and inRect(h.playhead, x, y)) then
			for i, hh in pairs(h.holds or {}) do
				if math.abs(x - hh.x) <= 4 and x > hh.a + 2 then bh = { kind = "hold", i = i } end
			end
			if bh == nil then
				for i, ex in pairs(h.edges or {}) do
					if i > 1 and x >= ex - 8 and x <= ex + 2 then bh = { kind = "edge", i = i } end
				end
			end
		end
		local old = self.barHover
		local redraw = false
		if (bh == nil) ~= (old == nil) or (bh and old and (bh.kind ~= old.kind or bh.i ~= old.i)) then
			self.barHover = bh
			redraw = true
		end
		-- F-2.16: tooltips
		local tipTxt = nil
		if self.showTips ~= false and h then
			local hardOnly = self.tipLevel == "hard"   -- 26 Nov: leave out the obvious ones
			for name, txt in pairs(self.TIPS) do
				if h[name] and inRect(h[name], x, y) and not (hardOnly and self.TIPS_EASY[name]) then tipTxt = txt end
			end
			if not tipTxt then
				for i, r in pairs(h.tiles or {}) do
					if inRect(r, x, y) then
						local p = self.pages and self.pages[i] or nil
						if p and p.ref then tipTxt = "RIFFLE REFERENCE"
						elseif p and p.broken then tipTxt = "BROKEN: ALT-CLICK TO REPAIR"   -- 26 Nov (Doug)
						elseif p and not p.star and not p.breakdown then tipTxt = "UNCLAIMED: ALT-CLICK TO CLAIM"   -- 26 Nov (Doug)
						elseif hardOnly then tipTxt = nil   -- plain key poses and breakdowns are obvious
						elseif p and p.breakdown then tipTxt = "ALT-CLICK: MAKE POSE"
						else tipTxt = "ALT-CLICK: MAKE BREAKDOWN" end
					end
				end
				for _, c in ipairs(h.caps or {}) do
					if inRect(c, x, y) then tipTxt = "RIFFLE" end
				end
			end
			if not tipTxt and bh then
				tipTxt = (bh.kind == "hold") and "HOLD END"
					or "FAGE START (RIPPLES LATER FAGES)"
			elseif not tipTxt and not hardOnly and h.ruler and inRect(h.ruler, x, y) then
				tipTxt = "TIMING BAR"
			end
		end
		local ot = self.tip and self.tip.text or nil
		if tipTxt ~= ot then
			self.tip = tipTxt and { text = tipTxt, x = x, y = y } or nil
			redraw = true
		end
		if redraw then e.view:DrawMe() end
		return
	end
	if self.drag == "scrub" then
		local f = self:FrameFromX(e.pt.x)
		if f and f ~= moho.frame then moho:SetCurFrame(f); moho:UpdateUI() end
		e.view:DrawMe(); return
	elseif type(self.drag) == "table" then
		local d = self.drag
		if d.pending then
			if math.abs(e.pt.x - d.startX) < 5 then return end
			d.pending = false
			-- dragging an unselected tile: it becomes the selection (Ctrl/Shift keep adding)
			local f = self.pages[d.tilePage].frame
			if not self.sel[f] then
				if not (d.ctrl or d.shift) then self.sel = {} end
				self.sel[f] = true
			end
		end
		local raw = math.floor((e.pt.x - d.startX) * self:FramesPerPixel() + 0.5)
		-- 26 Nov (Doug): Alt-drag no longer snaps to 4 frames; modifier drags are kept for drag-and-drop (next version)
		if d.mode == "move" then
			local lo, hi = self:MoveLimits()
			d.delta = math.max(lo, math.min(hi, raw))
		elseif d.mode == "ripple" then
			local p = self.pages[d.page]
			local prev = self.pages[d.page - 1]
			local minDelta = prev and ((prev.frame + T.extent(prev) + 1) - p.frame) or (1 - p.frame)
			d.delta = math.max(minDelta, raw)
		elseif d.mode == "hold" then
			local p = self.pages[d.page]
			d.value = math.max(0, math.min(p.span - 1, d.start + raw))
		end
		e.view:DrawMe(); return
	end
	-- v7.7: only pass the drag on if Moho's tool got the press (a click on a strip button
	-- used to hand Moho's bone tool a drag/release with no press: "local 'bone' nil")
	local tool, onPts = self.canvasTool, self.canvasPts
	if tool then tool:OnMouseMoved(onPts and self.realMoho or moho, e) end
end

function T:Click(moho, d)
	local f = self.pages[d.tilePage].frame
	if d.ctrl then
		self.sel[f] = (not self.sel[f]) or nil
	elseif d.shift and self.anchor then
		local a, b = math.min(self.anchor, f), math.max(self.anchor, f)
		for _, p in ipairs(self.pages) do if p.frame >= a and p.frame <= b then self.sel[p.frame] = true end end
	else
		self.sel = { [f] = true }
		self.anchor = f
	end
	self:ApplySelColours(moho)
	self.followFrame = f   -- F-2.16: a click decided the selection; following must not undo it (Ctrl-click off)
	moho:SetCurFrame(f)
	local p = self.pages[d.tilePage]
	if p and p.stale and p.holdFrame and p.native == 0 then
		pcall(function() moho.document:PrepUndo(moho.layer) end)
		self:RefreshHoldCopy(moho, p.frame, p.hold)
		moho.document:SetDirty()
		self:ReadPages(moho)
	end
	moho:UpdateUI()
end

function T:OnMouseUp(moho, e)
	self.mouseIsDown = false
	if not self:HasBones(moho) then return end   -- F-2.16
	if self.wfEdit then
		local d = self.wfDrag
		if d then
			local m2 = self:Wrap(moho)
			self.wfDrag = nil
			if d.moved then self:SaveWire(m2) end
			self.segCache = {}
			pcall(function() e.view:DrawMe() end)
		end
		return
	end
	self:OnMouseUpInner(moho, e)
	-- v7.1: bring the pose drawings up to date with Moho's own bone positions
	-- v7.4: OFF for now - suspected of starting playback (it steps through frames after each click)
	if self.exactPoses and self.poseNeed then
		self.poseNeed = false
		pcall(function()
			local w = self:Wrap(moho)
			self:RefreshPoseCache(w, 40)
			w:UpdateUI()
		end)
		pcall(function() e.view:DrawMe() end)
	end
end
function T:OnMouseUpInner(moho, e)
	moho = self:Wrap(moho)
	if self.drag == "scrub" then
		-- F-2.16 fix: scrubbing in the Fimeline ended without Moho updating the tool, so the
		-- selection didn't follow the playhead (a fage stayed blue while the + showed)
		self.drag = nil
		self.mouseIsDown = false
		pcall(function() self:FollowPlayhead(moho) end)
		moho:UpdateUI()
		e.view:DrawMe(); return
	elseif type(self.drag) == "table" then
		local d = self.drag
		self.drag = nil
		if d.mode == "move" and d.pending and d.capsule then
			moho:SetCurFrame(d.capsule); moho:UpdateUI()
		elseif d.mode == "move" and d.pending then
			self:Click(moho, d)
			if d.alt and not d.ctrl and not d.shift then pcall(function() self:AltClickFage(moho, d.tilePage) end) end
		elseif d.mode == "move" and d.delta ~= 0 then
			self:MoveSelected(moho, d.delta)
			-- 26 Nov (Doug): the playhead goes with the dragged fage, so the selection and the
			-- playhead agree (a timeline click straight after a drag left the fage blue)
			local nf = d.grab + d.delta
			self.followFrame = nf
			moho:SetCurFrame(nf); moho:UpdateUI()
		elseif d.mode == "ripple" and d.delta ~= 0 then
			self:Ripple(moho, d.page, d.delta)
		elseif d.mode == "hold" and d.value ~= d.start then
			pcall(function() moho.document:PrepUndo(moho.layer) end)
			self:SetHold(moho, d.page, d.value)
			moho.document:SetDirty()
			self:ReadPages(moho)
			moho:UpdateUI()
		end
		e.view:DrawMe(); return
	end
	local tool, onPts = self.canvasTool, self.canvasPts
	self.canvasTool = nil
	if tool then tool:OnMouseUp(onPts and self.realMoho or moho, e) end
	-- v5.0: points pushed on a fab stay on that fab
	if onPts then
		self:ReadPages(moho)
		local idx, exact = self:CurrentIndex(moho.frame)
		if exact and self.pages[idx] and not self.pages[idx].ref then
			self:PinExtras(moho, moho.frame)
			local p = self.pages[idx]
			if p.hold > 0 and p.native == 0 then self:CopyExtras(moho, p.frame, p.frame + p.hold) end
		end
	end
	if self.editPage and self.editPage.frame == moho.frame then
		self:RefreshHoldCopy(moho, self.editPage.frame, self.editPage.hold)
	end
	self.editPage = nil
	self:ReadPages(moho)
	moho:UpdateUI()
end

function T:OnKeyDown(moho, k)
	if not self:HasBones(moho) then return end   -- F-2.16
	moho = self:Wrap(moho)
	local tool, onPts = self:CanvasTool()
	if tool and tool.OnKeyDown then return tool:OnKeyDown(onPts and self.realMoho or moho, k) end
end

-- ---------------- options bar ----------------
-- ---------------- options bar ----------------
function T:DoLayout(moho, layout)
	if not self:HasBones(moho) then   -- F-2.16 (Doug): no bar until there is a bone layer; just the status box
		self.setPopup = nil; self.noBar = true
		pcall(function()   -- 26 Nov (Doug): always shown; the Show welcome setting was removed
			layout:AddChild(LM.GUI.StaticText("|"), LM.GUI.ALIGN_CENTER)
			layout:AddPadding(4)
			layout:AddChild(LM.GUI.StaticText(self.NOBONES), LM.GUI.ALIGN_CENTER)
		end)
		return
	end
	self.noBar = nil
	moho = self:Wrap(moho)
	-- GZ-2: laid out like the Fimeline, left to right:
	--   Pose | Riffle | Pause  - Hold +  P B  Jump | Delete  <  camera  > | Rough  Interp  Repair | Settings
	local function divider()
		-- F-2.16: Moho's own Divider drew too faintly to see; a text bar shows in the text colour
		local ok = pcall(function() layout:AddChild(LM.GUI.StaticText("|"), LM.GUI.ALIGN_CENTER) end)
		if not ok then pcall(function() layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL) end) end
	end
	-- F-2.16: the options bar, condensed with Doug (25 Nov). Groups, split by dividers:
	--   Pose Name [Pose v] | Riffle Name [Riffle v] | Pause [n] | Hold [n] -n +n | Jump [n] |
	--   P B | X < camera > | Interpolation v | Repair  Settings v
	-- Nested: Place as Reference is a tick item in the Riffle menu; Duplicate and Ripple is in the
	-- Pose menu (it acts on the fage you're on). Everything on the Fimeline is here too.
	-- 26 Nov (Doug): easy = an obvious control, left out with Tooltips: Show hard stuff only
	local function showTip(easy) return self.showTips ~= false end   -- 26 Nov (Doug): the bar keeps all its tooltips; "hard stuff only" is for the Fimeline
	local function tip(w, t, easy) if showTip(easy) then pcall(function() w:SetToolTip(t) end) end end
	local function itip(t, easy) return showTip(easy) and t or "" end   -- text for picture buttons
	local function gap() layout:AddPadding(4) end
	-- F-2.16: a line between Moho's tool icon and the first group
	divider(); layout:AddPadding(2)
	-- 28 Nov (Doug): at 150% Windows scaling the full bar ran off the right edge (Fix and Settings lost).
	-- Compact bar: Settings and Fix first so they are never cut off; no Pose/Riffle Name labels (tooltips);
	-- P B, X, < >, refresh left out (they are on the Fimeline); the camera stays; shorter labels.
	local compact = true   -- 28 Nov (Doug): the marked-up bar is now the Full bar; the older wide bar below is no longer used
	local minimal = self.barMinimal == true
	local function addFixAndSettings()
		-- F-2.16: Fix menu (was the Repair button): Repair Broken Fages, Claim Hand-Keyed Fages
		self.fixMenu = LM.GUI.Menu("Fix")
		-- 28 Nov (Doug): same order as the Fimeline title bar: refresh, then repair, then claim
		self.fixMenu:AddItem("Refresh Preview Images", 0, self.MSG_SETBASE + 98)   -- 26 Nov (Doug): also in Settings and on the bar
		self.fixMenu:AddItem("Repair Broken Fages...", 0, self.MSG_INTERP + 99)
		self.fixMenu:AddItem("Claim Hand-Keyed Fages...", 0, self.MSG_CONVERT)
		local fp = LM.GUI.PopupMenu(56, false)
		fp:SetMenu(self.fixMenu)
		tip(fp, "Repair broken fages, claim unclaimed fages")
		-- set-once items
		-- F-2.16 (Doug, 25 Nov): Settings shown as three dots, by convention, to save room on the bar
		self.setMenu = LM.GUI.Menu(self.GEAR)
		self.setPopup = LM.GUI.PopupMenu(36, false)
		self.setPopup:SetMenu(self.setMenu)
		tip(self.setPopup, "Settings", true)
		if compact then
			-- 28 Nov (Doug): mirrors the Fimeline title bar: Settings, Refresh Preview Images, T (Rename This Fage), Fix
			layout:AddChild(self.setPopup)
			if self._barSep then self._barSep() end   -- 28 Nov (Doug): icon | settings | recycle T repair claim | pose riffle | ...
			local rf
			pcall(function() rf = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_refresh", itip("Refresh preview images"), false, self.MSG_SETBASE + 98, false) end)
			if not rf then rf = LM.GUI.Button("Refresh Images", self.MSG_SETBASE + 98); tip(rf, "Refresh preview images") end
			layout:AddChild(rf)
			local tb = LM.GUI.Button("T", self.MSG_RENAME)
			tip(tb, "Rename this fage")
			layout:AddChild(tb)
			-- 28 Nov (Doug): Fix drop-down replaced by the Fimeline's pictures: a fage ringed with red dots =
			-- Repair Broken Fages; hazard tape = Claim Hand-Keyed Fages. (Refresh is the recycle button.)
			-- The bar can't show or hide them while the tool is in use, so they are always there.
			local rb, cb
			pcall(function() rb = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_repair", itip("Repair broken fages"), false, self.MSG_INTERP + 99, false) end)
			pcall(function() cb = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_claim", itip("Claim hand-keyed fages"), false, self.MSG_CONVERT, false) end)
			if rb and cb then
				layout:AddChild(rb); layout:AddChild(cb)
			else
				layout:AddChild(fp)   -- pictures missing: fall back to the Fix menu
			end
		else
			layout:AddChild(fp); layout:AddChild(self.setPopup)
		end
	end
	if compact then
		-- 28 Nov (Doug, marked-up screenshot): tight spacing; a line between Pose and Riffle; no Ref box
		-- (Place as Reference is in the Riffle menu); Hold as  [] Hold [-] n [+];  P B before the camera;
		-- Interp as the Fimeline's picture (an empty key dot with a line through it).
		-- 28 Nov (Doug, 175%): tighter still. Moho's own gap between controls is replaced by a 4 px one (2 was too tight)
		-- (LM_LayoutView:PushH(alignment, padding)); if this Moho refuses, the bar is built as before.
		local pushed = pcall(function() layout:PushH(LM.GUI.ALIGN_CENTER, 4) end)
		local function sep()
			if pushed then layout:AddPadding(4); divider(); layout:AddPadding(4)
			else layout:AddPadding(2); divider(); layout:AddPadding(2) end
		end
		self._barSep = sep
		addFixAndSettings()
		self._barSep = nil
		sep()
		-- POSE  (28 Nov, Doug: name boxes removed; name with the camera's name box, T, or Ask for a name)
		self.nameBox, self.riffBox = nil, nil
		self.poseMenu = LM.GUI.Menu("Pose")
		self.posePopup = LM.GUI.PopupMenu(64, false)
		self.posePopup:SetMenu(self.poseMenu)
		tip(self.posePopup, "Saved poses")
		layout:AddChild(self.posePopup)
		layout:AddPadding(4)   -- 28 Nov (Doug): Pose and Riffle are one group again (no line)
		-- RIFFLE
		self.riffMenu = LM.GUI.Menu("Riffle")
		self.riffPopup = LM.GUI.PopupMenu(64, false)
		self.riffPopup:SetMenu(self.riffMenu)
		tip(self.riffPopup, "Riffles (Place as Reference is in this menu)")
		layout:AddChild(self.riffPopup)
		self.linkBox = nil
		sep()
		self.pauseBox, self.holdTog, self.holdBox, self.subHoldBtn, self.addHoldBtn, self.jumpTog, self.stepBox = nil, nil, nil, nil, nil, nil, nil
		if not minimal then   -- Minimal bar: no Pause, Hold, Jump (they are on the Fimeline)
		-- PAUSE
		local pb = LM.GUI.Button("Pause", self.MSG_PAUSE)
		tip(pb, "Insert a pause after the fage")
		layout:AddChild(pb)
		self.pauseBox = LM.GUI.TextControl(32, "", self.MSG_PAUSEBOX, LM.GUI.FIELD_TEXT)
		tip(self.pauseBox, "Pause length")
		layout:AddChild(self.pauseBox)
		sep()
		-- HOLD:  [] Hold  [-]  n  [+]
		self.holdTog = LM.GUI.CheckBox("Hold", self.MSG_HTOG)
		tip(self.holdTog, "Hold new fages")
		layout:AddChild(self.holdTog)
		self.subHoldBtn = LM.GUI.Button("-", self.MSG_SUBH)
		tip(self.subHoldBtn, "Shorten selected holds")
		layout:AddChild(self.subHoldBtn)
		self.holdBox = LM.GUI.TextControl(24, "", self.MSG_HOLD, LM.GUI.FIELD_UINT)
		tip(self.holdBox, "Hold length")
		layout:AddChild(self.holdBox)
		self.addHoldBtn = LM.GUI.Button("+", self.MSG_ADDH)
		tip(self.addHoldBtn, "Lengthen selected holds")
		layout:AddChild(self.addHoldBtn)
		sep()
		-- JUMP
		self.jumpTog = LM.GUI.CheckBox("Jump", self.MSG_JTOG)
		tip(self.jumpTog, "Jump after capture")
		layout:AddChild(self.jumpTog)
		self.stepBox = LM.GUI.TextControl(24, "", self.MSG_STEP, LM.GUI.FIELD_UINT)
		tip(self.stepBox, "Jump length")
		layout:AddChild(self.stepBox)
		sep()
		end
		-- INTERPOLATION (28 Nov, Doug: left of P; picture button, falls back to text if the picture is missing)
		self.roughBox, self.interpPopup = nil, nil
		local ib
		pcall(function() ib = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_interp", itip("Interpolation and Pose Test"), false, self.MSG_INTERPDLG, false) end)
		if not ib then ib = LM.GUI.Button("Interp...", self.MSG_INTERPDLG); tip(ib, "Interpolation and Pose Test") end
		layout:AddChild(ib)
		layout:AddPadding(8)   -- 28 Nov (Doug): space between interp and P B (no line)
		-- P B camera
		self.swS, self.swB = nil, nil
		pcall(function()
			self.swS = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_mode_p", itip("Mode: Pose (key pose)", true), true, self.MSG_MODES, false)
			self.swB = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_mode_b", itip("Mode: Breakdown", true), true, self.MSG_MODEB, false)
		end)
		if self.swS and self.swB then
			layout:AddChild(self.swS); layout:AddChild(self.swB)
		else
			self.swS, self.swB = nil, nil
		end
		local cam
		pcall(function() cam = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_camera", itip("Capture the pose", true), false, self.MSG_SNAP, false) end)
		layout:AddChild(cam or LM.GUI.Button("Camera", self.MSG_SNAP))
		if pushed then pcall(function() layout:Pop() end) end
		self:BuildSettings()
		return
	end
	-- POSE
	if compact then
		self.nameBox = LM.GUI.TextControl(64, "", self.MSG_NAME, LM.GUI.FIELD_TEXT)
		tip(self.nameBox, "Pose name: name the fage")
	else
		self.nameBox = LM.GUI.TextControl(80, "", self.MSG_NAME, LM.GUI.FIELD_TEXT, "Pose Name")
		tip(self.nameBox, "Name the fage")
	end
	layout:AddChild(self.nameBox)
	self.poseMenu = LM.GUI.Menu("Pose")
	self.posePopup = LM.GUI.PopupMenu(64, false)
	self.posePopup:SetMenu(self.poseMenu)
	tip(self.posePopup, "Saved poses")
	layout:AddChild(self.posePopup)
	layout:AddPadding(8)   -- F-2.16: Pose and Riffle are one group (no line between them)
	-- RIFFLE
	if compact then
		self.riffBox = LM.GUI.TextControl(64, "", self.MSG_RIFF, LM.GUI.FIELD_TEXT)
		tip(self.riffBox, "Riffle name")
	else
		self.riffBox = LM.GUI.TextControl(80, "", self.MSG_RIFF, LM.GUI.FIELD_TEXT, "Riffle Name")
	end
	layout:AddChild(self.riffBox)
	self.riffMenu = LM.GUI.Menu("Riffle")
	self.riffPopup = LM.GUI.PopupMenu(64, false)
	self.riffPopup:SetMenu(self.riffMenu)
	tip(self.riffPopup, "Riffles")
	layout:AddChild(self.riffPopup)
	-- 27 Nov (Doug): Place as Reference back on the bar as a tick box right of Riffle (also in the Riffle menu)
	self.linkBox = nil
	pcall(function()
		self.linkBox = LM.GUI.CheckBox(compact and "Ref" or "As reference", self.MSG_LINK)
		tip(self.linkBox, "Place riffles as linked references")
		layout:AddChild(self.linkBox)
		self.linkBox:SetValue(self.linked and true or false)
	end)
	gap(); divider(); gap()
	-- PAUSE: the button inserts, the box sets how long (frames, or seconds)
	do
		local b = LM.GUI.Button("Pause", self.MSG_PAUSE)
		tip(b, "Insert a pause after the fage")
		layout:AddChild(b)
		self.pauseBox = LM.GUI.TextControl(36, "", self.MSG_PAUSEBOX, LM.GUI.FIELD_TEXT)
		tip(self.pauseBox, "Pause length")
		layout:AddChild(self.pauseBox)
	end
	gap(); divider(); gap()
	-- HOLD
	self.holdTog = LM.GUI.CheckBox("Hold", self.MSG_HTOG)
	tip(self.holdTog, "Hold new fages")
	layout:AddChild(self.holdTog)
	self.holdBox = LM.GUI.TextControl(28, "", self.MSG_HOLD, LM.GUI.FIELD_UINT)
	layout:AddChild(self.holdBox)
	self.subHoldBtn = LM.GUI.Button("-", self.MSG_SUBH)
	tip(self.subHoldBtn, "Shorten selected holds")
	layout:AddChild(self.subHoldBtn)
	self.addHoldBtn = LM.GUI.Button("+", self.MSG_ADDH)
	tip(self.addHoldBtn, "Lengthen selected holds")
	layout:AddChild(self.addHoldBtn)
	gap(); divider(); gap()
	-- JUMP (after capture)
	self.jumpTog = LM.GUI.CheckBox("Jump", self.MSG_JTOG)
	tip(self.jumpTog, "Jump after capture")
	layout:AddChild(self.jumpTog)
	self.stepBox = LM.GUI.TextControl(28, "", self.MSG_STEP, LM.GUI.FIELD_UINT)
	layout:AddChild(self.stepBox)
	self.swS, self.swB = nil, nil
	if compact then
		-- 28 Nov: compact bar keeps only the camera here (P B, X, < >, refresh are on the Fimeline)
		gap()
		local cam
		pcall(function() cam = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_camera", itip("Capture the pose", true), false, self.MSG_SNAP, false) end)
		layout:AddChild(cam or LM.GUI.Button("Camera", self.MSG_SNAP))
	else
	gap(); divider(); gap()
	-- P | B
	pcall(function()
		self.swS = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_mode_p", itip("Mode: Pose (key pose)", true), true, self.MSG_MODES, false)
		self.swB = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_mode_b", itip("Mode: Breakdown", true), true, self.MSG_MODEB, false)
	end)
	if self.swS and self.swB then
		layout:AddChild(self.swS); layout:AddChild(self.swB)
	else
		self.swS, self.swB = nil, nil
		layout:AddChild(LM.GUI.Button("Snapshot", self.MSG_KEY))
		layout:AddChild(LM.GUI.Button("Breakdown", self.MSG_BRK))
	end
	layout:AddPadding(6)   -- F-2.16: P B, X and the camera stay one group (no divider)
	-- X  <  camera  >  refresh
	do
		local xb = LM.GUI.Button("X", self.MSG_DEL)
		tip(xb, "Delete the fage", true)
		layout:AddChild(xb)
		local pv = LM.GUI.Button("<", self.MSG_PREV); tip(pv, "Previous fage", true); layout:AddChild(pv)
		local cam
		pcall(function() cam = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_camera", itip("Capture the pose", true), false, self.MSG_SNAP, false) end)
		layout:AddChild(cam or LM.GUI.Button("Camera", self.MSG_SNAP))
		local nx = LM.GUI.Button(">", self.MSG_NEXT); tip(nx, "Next fage", true); layout:AddChild(nx)
		-- 26 Nov (Doug): recycle icon right of the camera cluster = Refresh Preview Images (also in Fix and Settings)
		local rf
		pcall(function() rf = LM.GUI.ImageButton("ScriptResources/chz_moho_flipbook/chz_refresh", itip("Refresh preview images"), false, self.MSG_SETBASE + 98, false) end)
		if not rf then rf = LM.GUI.Button("Refresh Images", self.MSG_SETBASE + 98); tip(rf, "Refresh preview images") end
		layout:AddChild(rf)
	end
	end   -- full bar only (28 Nov)
	gap(); divider(); gap()
	-- INTERPOLATION (Pose Test at the top of its menu)
	self.roughBox = nil
	-- F-2.16: a button that opens the Interpolation window (same window as the Fimeline's button)
	self.interpPopup = nil
	do
		local ib = LM.GUI.Button(compact and "Interp..." or "Interpolation...", self.MSG_INTERPDLG)
		tip(ib, "Interpolation and Pose Test")
		layout:AddChild(ib)
	end
	-- far right (full bar only): Fix, Settings
	if not compact then gap(); divider(); gap(); addFixAndSettings() end
	self:BuildSettings()
end

-- GZ-2: remember the colour scheme between sessions
function T:LoadPrefs(prefs)
	pcall(function()
		local nm = prefs:GetString("CHZ_MohoFlipbook.scheme", "Default")
		if nm == "High Contrast" then nm = "Default" end   -- 26 Nov: renamed
		for i, sc in ipairs(self.SCHEMES) do if sc.name == nm then self.scheme = i end end
	end)
	pcall(function() self.picMode = (prefs:GetString("CHZ_MohoFlipbook.pics", "art") == "sticks") and "sticks" or "art" end)
	pcall(function() self.pauseUnits = (prefs:GetString("CHZ_MohoFlipbook.pauseUnits", "frames") == "seconds") and "seconds" or "frames" end)
	pcall(function() self.rulerHalf = (prefs:GetString("CHZ_MohoFlipbook.rulerHalf", "off") == "on") end)
	pcall(function() self.dupInfo = (prefs:GetString("CHZ_MohoFlipbook.dupInfo", "on") ~= "off") end)
	pcall(function() self.showPlayhead = (prefs:GetString("CHZ_MohoFlipbook.playhead", "on") ~= "off") end)
	pcall(function() self.repInfo = (prefs:GetString("CHZ_MohoFlipbook.repInfo", "on") ~= "off") end)
	pcall(function() self.holdInfo = (prefs:GetString("CHZ_MohoFlipbook.holdInfo", "on") ~= "off") end)
	pcall(function() self.jumpInfo = (prefs:GetString("CHZ_MohoFlipbook.jumpInfo", "on") ~= "off") end)
	pcall(function() self.linkInfo = (prefs:GetString("CHZ_MohoFlipbook.linkInfo", "on") ~= "off") end)
	pcall(function() self.boneInfo = (prefs:GetString("CHZ_MohoFlipbook.boneInfo", "on") ~= "off") end)
	pcall(function() self.claimInfo = (prefs:GetString("CHZ_MohoFlipbook.claimInfo", "on") ~= "off") end)
	pcall(function() self.showTips = (prefs:GetString("CHZ_MohoFlipbook.tips", "on") ~= "off") end)
	pcall(function()
		local lv = prefs:GetString("CHZ_MohoFlipbook.tipLevel", "")
		if lv == "all" or lv == "hard" or lv == "off" then self.tipLevel = lv
		else self.tipLevel = (self.showTips == false) and "off" or "all" end   -- carried over from the old on/off
		self.showTips = self.tipLevel ~= "off"
	end)
	pcall(function() self.tutorial = (prefs:GetString("CHZ_MohoFlipbook.tutorial", "on") ~= "off") end)
	pcall(function() self.pinMode = (prefs:GetString("CHZ_MohoFlipbook.captureKeys", "all") == "bones") and "changed" or "pin" end)
	pcall(function()
		local v = tonumber(prefs:GetString("CHZ_MohoFlipbook.pauseSecs", "0.25"))
		if v and v > 0 then self.pauseSecs = v end
	end)
	-- 26 Nov (Doug): every other Settings and options-bar choice is remembered too
	for _, k in ipairs(self.PREF_BOOLS) do
		pcall(function()
			local v = prefs:GetString("CHZ_MohoFlipbook." .. k, "")
			if v == "on" then self[k] = true elseif v == "off" then self[k] = false end
		end)
	end
	for _, k in ipairs(self.PREF_NUMS) do
		pcall(function()
			local v = tonumber(prefs:GetString("CHZ_MohoFlipbook." .. k, ""))
			if v and v >= 0 then self[k] = v end
		end)
	end
	pcall(function()
		local v = prefs:GetString("CHZ_MohoFlipbook.holdMode", "")
		if v == "keys" or v == "native" then self.holdMode = v end
	end)
end
function T:SavePrefs(prefs)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.scheme", self.SCHEMES[self.scheme or 1].name) end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.pics", self.picMode or "art") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.pauseUnits", self.pauseUnits or "frames") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.rulerHalf", self.rulerHalf and "on" or "off") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.dupInfo", self.dupInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.playhead", self.showPlayhead == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.repInfo", self.repInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.holdInfo", self.holdInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.jumpInfo", self.jumpInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.linkInfo", self.linkInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.boneInfo", self.boneInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.claimInfo", self.claimInfo == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.tips", self.showTips == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.tipLevel", self.tipLevel or "all") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.tutorial", self.tutorial == false and "off" or "on") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.captureKeys", self.pinMode == "changed" and "bones" or "all") end)
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.pauseSecs", tostring(self.pauseSecs or 0.25)) end)
	for _, k in ipairs(self.PREF_BOOLS) do
		pcall(function() prefs:SetString("CHZ_MohoFlipbook." .. k, self[k] and "on" or "off") end)
	end
	for _, k in ipairs(self.PREF_NUMS) do
		pcall(function() if self[k] then prefs:SetString("CHZ_MohoFlipbook." .. k, tostring(self[k])) end end)
	end
	pcall(function() prefs:SetString("CHZ_MohoFlipbook.holdMode", self.holdMode or "native") end)
end

-- add (dir = 1) or remove (dir = -1) one default-hold step on the selected fabs (or the one you're on)
function T:AddHoldToFabs(moho, dir)
	dir = dir or 1
	self:ReadPages(moho)
	local list = {}
	for f in pairs(self.sel) do table.insert(list, f) end
	local idx, exact = self:CurrentIndex(moho.frame)
	if #list == 0 and exact then list = { moho.frame } end
	if #list == 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Go to a fage, or select some, first.", "Then press +n or -n beside Hold.", nil, "OK", nil, nil)
		return
	end
	local n = math.max(1, self.holdDefault or 4)
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	table.sort(list)
	for _, f in ipairs(list) do
		self:ReadPages(moho)
		local i = self:IndexOfFrame(f)
		local p = i and self.pages[i]
		if p and not p.ref then
			local want = math.max(0, (p.hold or 0) + dir * n)
			self:SetHold(moho, i, math.min(want, math.max(0, (p.span or want + 1) - 1)))
		end
	end
	moho.document:SetDirty()
	self:ReadPages(moho)
	moho:UpdateUI()
end

-- small "Name this pose" box, opened from the strip's NAME chip
local NameDlg = {}
function NameDlg:new(start, title)
	local d = LM.GUI.SimpleDialog(title or "Name this pose", NameDlg)
	local l = d:GetLayout()
	d.start = start or ""
	d.box = LM.GUI.TextControl(220, "", 0, LM.GUI.FIELD_TEXT)
	l:AddChild(d.box)
	return d
end
function NameDlg:UpdateWidgets() self.box:SetValue(self.start) end
function NameDlg:OnOK() NameDlg.result = self.box:Value() end

-- ============ F-2.16 (Doug, 25 Nov): rename (#3), convert white fages (#5) ============

-- #3: rename the fage you're on (also offered when capturing over a fage that has copies)
function T:RenameFage(moho)
	self:ReadPages(moho)
	local i = self:IndexOfFrame(moho.frame)
	local p = i and self.pages[i] or nil
	if not p or p.ref or not (p.star or p.breakdown) then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Go to a fage first.", "Rename works on the fage under the playhead.", nil, "OK", nil, nil)
		return
	end
	NameDlg.result = nil
	local d = NameDlg:new(p.name or "", "Rename this fage")
	if d:DoModal() == LM.GUI.MSG_CANCEL then return end
	local nm = clean(NameDlg.result or "")
	if nm == "" or nm == p.name then return end
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	self:NameFab(moho, p.frame, nm)
	self.note = "RENAMED " .. nm:upper(); self.noteFrame = moho.frame
	moho:UpdateUI()
end

-- #3: the window shown when the camera updates a fage that has copies (was a three-button alert).
-- Pick what to update, or type a new name to make this fage its own pose.
local CopiesDlg = {}
function CopiesDlg:new(name, choices, lines)
	local d = LM.GUI.SimpleDialog("Update '" .. name .. "'? It has copies.", CopiesDlg)
	local l = d:GetLayout()
	local B = MOHO.MSG_BASE + 960
	l:PushV(LM.GUI.ALIGN_LEFT)
	for _, t in ipairs(lines) do pcall(function() l:AddChild(LM.GUI.StaticText(t), LM.GUI.ALIGN_LEFT) end) end
	l:AddPadding(4)
	d.menu = LM.GUI.Menu("Update")
	for i, c in ipairs(choices) do d.menu:AddItem(c, 0, B + i) end
	d.menu:SetChecked(B + 1, true)
	local pp = LM.GUI.PopupMenu(260, true)
	pp:SetMenu(d.menu)
	l:AddChild(pp, LM.GUI.ALIGN_LEFT)
	l:AddPadding(4)
	l:PushH(LM.GUI.ALIGN_LEFT)
	l:AddChild(LM.GUI.StaticText("Or rename this one:"), LM.GUI.ALIGN_LEFT)
	d.box = LM.GUI.TextControl(160, "", 0, LM.GUI.FIELD_TEXT)
	l:AddChild(d.box, LM.GUI.ALIGN_LEFT)
	l:Pop()
	pcall(function() l:AddChild(LM.GUI.StaticText("(a new name makes it its own pose; the copies stay as they are)"), LM.GUI.ALIGN_LEFT) end)
	l:Pop()
	return d
end
function CopiesDlg:HandleMessage(msg)
	local B = MOHO.MSG_BASE + 960
	if msg > B and msg < B + 10 then
		self.pick = msg - B
		pcall(function() self.menu:UncheckAll(); self.menu:SetChecked(msg, true) end)
	end
end
function CopiesDlg:OnOK()
	local B = MOHO.MSG_BASE + 960
	local r = { pick = self.pick or 1, name = "" }
	if not self.pick then pcall(function() r.pick = self.menu:FirstCheckedMsg() - B end) end
	pcall(function() r.name = self.box:Value() or "" end)
	CopiesDlg.result = r
end
function T:AskCopies(name, choices, lines)
	CopiesDlg.result = nil
	local d = CopiesDlg:new(name, choices, lines)
	if d:DoModal() == LM.GUI.MSG_CANCEL then return nil end
	return CopiesDlg.result
end

-- #5: Claim Hand-Keyed Fages (Fix menu): keys made in Moho, not with the camera, become P or B, all at once
local ConvertDlg = {}
function ConvertDlg:new(nAll, nSel)
	local d = LM.GUI.SimpleDialog("Claim hand-keyed fages", ConvertDlg)
	local l = d:GetLayout()
	local B = MOHO.MSG_BASE + 980
	l:PushV(LM.GUI.ALIGN_LEFT)
	pcall(function() l:AddChild(LM.GUI.StaticText("Hand-keyed fages: keys you made in Moho, not with the camera (grey tiles)."), LM.GUI.ALIGN_LEFT) end)
	l:AddPadding(4)
	l:PushH(LM.GUI.ALIGN_LEFT)
	l:AddChild(LM.GUI.StaticText("Claim them as:"), LM.GUI.ALIGN_LEFT)
	d.kind = LM.GUI.Menu("Kind")
	d.kind:AddItem("P (key poses)", 0, B + 1)
	d.kind:AddItem("B (breakdowns)", 0, B + 2)
	d.kind:SetChecked(B + 1, true)
	local p1 = LM.GUI.PopupMenu(200, true); p1:SetMenu(d.kind); l:AddChild(p1, LM.GUI.ALIGN_LEFT)
	l:Pop()
	l:PushH(LM.GUI.ALIGN_LEFT)
	l:AddChild(LM.GUI.StaticText("Which:"), LM.GUI.ALIGN_LEFT)
	d.which = LM.GUI.Menu("Which")
	d.which:AddItem("All hand-keyed fages (" .. nAll .. ")", 0, B + 11)
	if nSel > 0 then d.which:AddItem("Only the selected ones (" .. nSel .. ")", 0, B + 12) end
	d.which:SetChecked(nSel > 0 and (B + 12) or (B + 11), true)
	local p2 = LM.GUI.PopupMenu(200, true); p2:SetMenu(d.which); l:AddChild(p2, LM.GUI.ALIGN_LEFT)
	l:Pop()
	pcall(function() l:AddChild(LM.GUI.StaticText("Their timing and poses stay the same. Ctrl+Z undoes it."), LM.GUI.ALIGN_LEFT) end)
	l:Pop()
	return d
end
function ConvertDlg:HandleMessage(msg)
	local B = MOHO.MSG_BASE + 980
	if msg == B + 1 or msg == B + 2 then
		self.pickKind = msg - B
		pcall(function() self.kind:UncheckAll(); self.kind:SetChecked(msg, true) end)
	elseif msg == B + 11 or msg == B + 12 then
		self.pickWhich = msg - B
		pcall(function() self.which:UncheckAll(); self.which:SetChecked(msg, true) end)
	end
end
function ConvertDlg:OnOK()
	local B = MOHO.MSG_BASE + 980
	local r = { kind = self.pickKind or 1, which = self.pickWhich or 11 }
	if not self.pickKind then pcall(function() r.kind = self.kind:FirstCheckedMsg() - B end) end
	if not self.pickWhich then pcall(function() r.which = self.which:FirstCheckedMsg() - B end) end
	ConvertDlg.result = r
end
function T:ConvertWhite(moho)
	self:ReadPages(moho)
	local all, sel = {}, {}
	for _, p in ipairs(self.pages) do
		if not p.ref and not p.star and not p.breakdown and p.frame > 0 then
			table.insert(all, p.frame)
			if self.sel[p.frame] then table.insert(sel, p.frame) end
		end
	end
	if #all == 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "There are no hand-keyed fages.", "Every fage is already P or B.", nil, "OK", nil, nil)
		return
	end
	-- 26 Nov (Doug): explains itself first (Tutorial Mode; "Show this each time")
	if not self:Explain("claimInfo", "Claim Hand-Keyed Fages", {
		{ image = "ScriptResources/chz_moho_flipbook/chz_unclaimed_fage", text = {   -- 26 Nov (Doug): a picture, like Repair
			"An unclaimed (hand-keyed) fage looks like this.",
			"Its keys were made in Moho's timeline, not with the camera.",
		} },
		"Claim makes it a P (key pose) or B (breakdown) fage. Its keys stay as they are.",
		"Hand-keyed fages now: " .. string.format("%d", #all) .. ".",
	}) then return end
	ConvertDlg.result = nil
	local d = ConvertDlg:new(#all, #sel)
	if d:DoModal() == LM.GUI.MSG_CANCEL then return end
	local r = ConvertDlg.result or { kind = 1, which = 11 }
	local list = (r.which == 12) and sel or all
	local tag = (r.kind == 2) and BLUE or RED
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	-- F-2.16 fix: existing keys keep their values (WritePose could re-wind a big rotation the
	-- short way round); bones with no key here get one at the value they already show.
	local skel = moho:Skeleton()
	for _, f in ipairs(list) do
		for b = 0, skel:CountBones() - 1 do
			for _, ch in ipairs(channels(skel:Bone(b))) do
				pcall(function()
					if not ch:HasKey(f) then ch:SetValue(f, toVec(copyv(ch:GetValue(f)))) end
					setTag(ch, f, tag)
				end)
			end
		end
		self:PinExtras(moho, f)             -- its artwork belongs to it, like any captured fage
	end
	moho.document:SetDirty()
	self.flagCache = nil
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	self.note = "CLAIMED " .. #list .. ((r.kind == 2) and " AS B" or " AS P"); self.noteFrame = moho.frame
	moho:UpdateUI()
end


-- 26 Nov (Doug): give one fage's keys a new tag (RED = key pose, BLUE = breakdown). Keys it has keep
-- their values; bones with no key there get one at the value they show (as Claim does). One undo.
function T:RetagFage(moho, f, tag, note)
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	local skel = moho:Skeleton()
	for b = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(b))) do
			pcall(function()
				if not ch:HasKey(f) then ch:SetValue(f, toVec(copyv(ch:GetValue(f)))) end
				setTag(ch, f, tag)
			end)
		end
	end
	self:PinExtras(moho, f)
	moho.document:SetDirty()
	self.flagCache = nil
	self:ReadPages(moho)
	self:ApplySelColours(moho)
	self.note = note; self.noteFrame = moho.frame
	moho:UpdateUI()
end
-- 26 Nov (Doug): Alt-click on a fage
--   key pose -> breakdown, breakdown -> key pose, broken -> repaired, unclaimed -> claimed as P
-- (riffle references and frame 0 are left alone; Alt-drag still snaps to 4 frames)
function T:AltClickFage(moho, i)
	self:ReadPages(moho)
	local p = self.pages and self.pages[i]
	if not p or p.ref or p.frame <= 0 then return end
	if p.broken then
		self:RepairBroken(moho, p.frame)
		self:RefreshShots(moho, { p.frame })
		self.note = "FAGE REPAIRED"; self.noteFrame = moho.frame
	elseif p.star then
		self:RetagFage(moho, p.frame, BLUE, "NOW A BREAKDOWN")
	else
		self:RetagFage(moho, p.frame, RED, p.breakdown and "NOW A KEY POSE" or "CLAIMED AS P")
		-- 26 Nov (Doug): a new key pose with no name gets the name box, as a capture does
		if self.askName and not p.name then
			pcall(function() moho:SetCurFrame(p.frame) end)
			self:AskNameFor(moho, p.frame)
		end
	end
end

-- v5.8: small box to type a whole number (1..999); returns nil on Cancel
local NumDlg = {}
function NumDlg:new(title, start)
	local d = LM.GUI.SimpleDialog(title, NumDlg)
	local l = d:GetLayout()
	d.start = start or 1
	d.box = LM.GUI.TextControl(60, "", 0, LM.GUI.FIELD_UINT)
	l:AddChild(d.box)
	return d
end
function NumDlg:UpdateWidgets() self.box:SetValue(self.start) end
function NumDlg:OnOK() NumDlg.result = self.box:IntValue() end
function T:AskNumber(title, start)
	NumDlg.result = nil
	local d = NumDlg:new(title, start)
	if d:DoModal() == LM.GUI.MSG_CANCEL then return nil end
	local v = tonumber(NumDlg.result)
	if v == nil then return nil end
	return math.max(1, math.min(999, math.floor(v)))
end

-- F-2.16: a box for a decimal number of seconds
local SecDlg = {}
function SecDlg:new(title, start)
	local d = LM.GUI.SimpleDialog(title, SecDlg)
	local l = d:GetLayout()
	d.start = start or 0.25
	local kind = LM.GUI.FIELD_UFLOAT or LM.GUI.FIELD_FLOAT or LM.GUI.FIELD_TEXT
	d.box = LM.GUI.TextControl(60, "", 0, kind)
	l:AddChild(d.box)
	return d
end
function SecDlg:UpdateWidgets() pcall(function() self.box:SetValue(self.start) end) end
function SecDlg:OnOK()
	local v = nil
	pcall(function() v = self.box:FloatValue() end)
	if type(v) ~= "number" then pcall(function() v = tonumber(self.box:Value()) end) end
	SecDlg.result = v
end
function T:AskSeconds(title, start)
	SecDlg.result = nil
	local d = SecDlg:new(title, start)
	if d:DoModal() == LM.GUI.MSG_CANCEL then return nil end
	local v = tonumber(SecDlg.result)
	if v == nil or v <= 0 then return nil end
	return math.min(60, math.floor(v * 1000 + 0.5) / 1000)
end

-- F-2.16: buttons that change many keys explain what they are about to do first, with
-- OK / Cancel and a "Show this each time" box (ticked). Unticked, that button goes straight
-- ahead from then on; Settings > TUTORIAL MODE turns the explanations back on.
local ExplainDlg = {}
function ExplainDlg:new(title, lines)
	local d = LM.GUI.SimpleDialog(title, ExplainDlg)
	local l = d:GetLayout()
	l:PushV(LM.GUI.ALIGN_LEFT)
	for _, t in ipairs(lines) do
		if type(t) == "table" then
			-- 26 Nov (Doug): a picture beside the text (e.g. the Flipbook tool icon). An image
			-- button that does nothing is the only way a script can show a picture in a Moho window.
			pcall(function()
				l:PushH(LM.GUI.ALIGN_LEFT)
				local ok = pcall(function() l:AddChild(LM.GUI.ImageButton(t.image, "", false, 0, false), LM.GUI.ALIGN_CENTER) end)
				if ok then l:AddPadding(4) end
				l:PushV(LM.GUI.ALIGN_LEFT)
				for _, tt in ipairs(t.text) do l:AddChild(LM.GUI.StaticText(tt), LM.GUI.ALIGN_LEFT) end
				l:Pop()
				l:Pop()
			end)
		else
			pcall(function() l:AddChild(LM.GUI.StaticText(t), LM.GUI.ALIGN_LEFT) end)
		end
	end
	l:AddPadding(6)
	d.showBox = LM.GUI.CheckBox("Show this each time")
	l:AddChild(d.showBox, LM.GUI.ALIGN_LEFT)
	l:Pop()
	return d
end
function ExplainDlg:UpdateWidgets() pcall(function() self.showBox:SetValue(true) end) end
function ExplainDlg:OnOK() pcall(function() ExplainDlg.show = self.showBox:Value() end) end
-- field = the setting that says whether to explain (true / false); returns true = go ahead
function T:Explain(field, title, lines)
	if self.tutorial == false or self[field] == false then return true end
	ExplainDlg.show = true
	local d = ExplainDlg:new(title, lines)
	if d:DoModal() == LM.GUI.MSG_CANCEL then return false end
	if ExplainDlg.show == false then self[field] = false end
	return true
end
function T:AskDuplicate()
	local jump = math.max(1, self.step or 1)
	return self:Explain("dupInfo", "Duplicate and Insert", {   -- 26 Nov (Doug): was Duplicate and Ripple
		"Copies the fage you're on and puts the copy right after it.",
		"Every later fage moves along " .. string.format("%d", jump) .. (jump == 1 and " frame" or " frames") .. " (your Jump amount) to make room.",
		"Use it when fages sit on neighbouring frames, with no gap for the camera's +.",
	})
end
function T:AskHold()
	local n = string.format("%d", math.max(1, self.holdDefault or 4))
	return self:Explain("holdInfo", "Hold", {
		"Hold ON: each new fage holds still for " .. n .. " frames before it starts moving to the next.",
		"The number (" .. n .. ") is that hold, in frames. Click it to change it.",
		"-" .. n .. " and +" .. n .. " make the holds of the fages you've selected " .. n .. " frames shorter or longer.",
		"To set one fage's hold exactly, drag its white hold tick in the timing bar.",
	})
end
function T:AskJump()
	local n = string.format("%d", math.max(1, self.step or 1))
	return self:Explain("jumpInfo", "Jump", {
		"Jump ON: after each capture, the playhead moves on " .. n .. (n == "1" and " frame" or " frames") .. ", ready for the next pose.",
		"The number (" .. n .. ") is how far it moves, in frames. Click it to change it.",
		"Jump OFF: the playhead stays on the fage you just captured.",
	})
end
function T:AskLink()
	return self:Explain("linkInfo", "As reference", {
		"As reference ON: a riffle you place stays linked to the riffle.",
		"Change the riffle later and every place it's used changes too.",
		"As reference OFF: the riffle's keys are copied in. Each copy can then be changed on its own.",
	})
end
-- F-2.16: Interpolation as a Moho window (Doug: a real popup, not drawn on the canvas).
-- Three drop-downs: every fage (Pose test), this fage / selected, new fages. OK applies.
local InterpDlg = {}
function InterpDlg:new(t, moho)
	local d = LM.GUI.SimpleDialog("Interpolation", InterpDlg)
	local l = d:GetLayout()
	d.t = t
	local B = MOHO.MSG_BASE + 900
	local function row(label, menu, w)
		l:PushH(LM.GUI.ALIGN_LEFT)
		l:AddChild(LM.GUI.StaticText(label), LM.GUI.ALIGN_LEFT)
		local pp = LM.GUI.PopupMenu(w or 170, true)
		pp:SetMenu(menu)
		l:AddChild(pp, LM.GUI.ALIGN_LEFT)
		l:Pop()
	end
	-- current state
	local cur = nil
	pcall(function()
		local idx, exact = t:CurrentIndex(moho.frame)
		if exact then local fi = t:FabInterp(moho, moho.frame); cur = fi and fi[1] or nil end
	end)
	l:PushV(LM.GUI.ALIGN_LEFT)
	-- every fage
	d.mEvery = LM.GUI.Menu("Every fage")
	d.mEvery:AddItem("Each fage's own interpolation", 0, B + 1)
	d.mEvery:AddItem("Pose test: all Step (no inbetweens)", 0, B + 2)
	d.mEvery:SetChecked(t.rough and (B + 2) or (B + 1), true)
	row("Every fage:", d.mEvery, 230)
	-- this fage / selected
	d.mThis = LM.GUI.Menu("This fage")
	d.mThis:AddItem("Leave as it is", 0, B + 10)
	for i, it in ipairs(t.INTERPS) do d.mThis:AddItem(it.label, 0, B + 10 + i) end
	d.mThis:SetChecked(B + 10, true)
	row("This fage / selected:", d.mThis)
	if cur then
		local nm = nil
		for _, it in ipairs(t.INTERPS) do if it.mode == cur then nm = it.label end end
		if nm then l:AddChild(LM.GUI.StaticText("   (now: " .. nm .. ")"), LM.GUI.ALIGN_LEFT) end
	end
	-- new fages
	d.mNew = LM.GUI.Menu("New fages")
	d.mNew:AddItem("Moho's default", 0, B + 30)
	for i, it in ipairs(t.INTERPS) do d.mNew:AddItem(it.label, 0, B + 30 + i) end
	local chk = B + 30
	for i, it in ipairs(t.INTERPS) do if t.newInterp == it.mode then chk = B + 30 + i end end
	d.mNew:SetChecked(chk, true)
	row("New fages get:", d.mNew)
	l:Pop()
	return d
end
function InterpDlg:HandleMessage(msg)
	local B = MOHO.MSG_BASE + 900
	local function pick(menu, field)
		self[field] = msg
		pcall(function() menu:UncheckAll(); menu:SetChecked(msg, true) end)
	end
	if msg == B + 1 or msg == B + 2 then pick(self.mEvery, "pEvery")
	elseif msg >= B + 10 and msg < B + 30 then pick(self.mThis, "pThis")
	elseif msg >= B + 30 and msg < B + 50 then pick(self.mNew, "pNew") end
end
function InterpDlg:OnOK()
	local B = MOHO.MSG_BASE + 900
	local r = {}
	pcall(function() r.every = (self.pEvery or self.mEvery:FirstCheckedMsg()) - B end)
	pcall(function() r.this = (self.pThis or self.mThis:FirstCheckedMsg()) - B - 10 end)
	pcall(function() r.new = (self.pNew or self.mNew:FirstCheckedMsg()) - B - 30 end)
	InterpDlg.result = r
end
function T:InterpDialog(moho)
	-- 26 Nov: read this file's Pose Test state first, so the window shows it correctly after a reopen
	pcall(function() self:LoadPoseTestMemo(moho); self.rough = readReg(moho, PTREG)[1] == true end)
	InterpDlg.result = nil
	local d = InterpDlg:new(self, moho)
	if d:DoModal() == LM.GUI.MSG_CANCEL then return end
	local r = InterpDlg.result
	if not r then return end
	if r.every == 2 and not self.rough then self:SetRough(moho, true)
	elseif r.every == 1 and self.rough then self:SetRough(moho, false) end
	if r.this and r.this > 0 then self:InterpPick(moho, self.MSG_INTERP + r.this) end
	if r.new then
		if r.new == 0 then self:InterpPick(moho, self.MSG_INTERP + 49)
		else self:InterpPick(moho, self.MSG_INTERP + 50 + r.new) end
	end
	self:BuildInterpMenu()
	moho:UpdateUI()
end
-- F-2.16: go to the layer behind a heading mark. b / f (bones) = the bone layer; the others go
-- to the layers that change at that fage, one per click, round and round.
function T:GoToMarkLayer(moho, kind, frame)
	local rm = self.realMoho or moho
	local targets = {}
	if kind == "b" or kind == "f" then
		targets = { { layer = moho.layer, name = "" } }
		pcall(function() targets[1].name = moho.layer:Name() end)
	else
		local fl = nil
		pcall(function() fl = self:FabFlags(moho) end)
		if fl and fl[frame] and not fl[frame].lu then   -- made before layer ids were kept: redo
			self.flagCache = nil
			pcall(function() fl = self:FabFlags(moho) end)
		end
		local ids = fl and fl[frame] and fl[frame].lu and fl[frame].lu[kind] or {}
		local byId = {}
		for _, it in ipairs(self:InnerLayers(moho)) do byId[layerUID(it.layer)] = it.layer end
		for _, id in ipairs(ids) do
			if byId[id] then
				local nm = "?"
				pcall(function() nm = byId[id]:Name() end)
				table.insert(targets, { layer = byId[id], name = nm })
			end
		end
	end
	if #targets == 0 then return end
	local c = self.markCycle
	local i = 1
	if c and c.kind == kind and c.frame == frame then i = c.i % #targets + 1 end
	self.markCycle = { kind = kind, frame = frame, i = i }
	local ok = pcall(function() rm:SetSelLayer(targets[i].layer) end)
	-- (parked, Doug 25 Nov: scrolling the Layers window to it - moho:ShowLayerInLayersPalette(layer),
	--  undocumented. Not used.)
	if ok then
		self.note = "LAYER: " .. tostring(targets[i].name):upper() .. (#targets > 1 and ("  (" .. i .. " OF " .. #targets .. ")") or "")
		self.noteFrame = moho.frame
		self.markInfo = nil
	end
end
function T:AskRepair(moho) return true end   -- 26 Nov: the box now comes after the repair (RepairFlow)
-- 26 Nov (Doug): retake the pictures of just these fages (after a repair or a claim)
function T:RefreshShots(moho, frames)
	local here = moho.frame
	for _, f in ipairs(frames) do
		pcall(function()
			moho:SetCurFrame(f)
			self:StoreShot(moho, f, self:GrabShot(moho))
		end)
	end
	pcall(function() moho:SetCurFrame(here) end)
	pcall(function() self:SavePics(moho) end)
	self.segCache = {}
end
-- 26 Nov (Doug): order is repair, redo the fage pictures, then the explanation box
function T:RepairFlow(moho, view)
	self:ReadPages(moho)
	local frames = {}
	for _, p in ipairs(self.pages or {}) do if p.broken then frames[#frames + 1] = p.frame end end
	if #frames == 0 then
		self.note = "NO BROKEN FAGES"; self.noteFrame = moho.frame
		moho:UpdateUI(); return
	end
	self:RepairBroken(moho)
	self:RefreshShots(moho, frames)
	self:ReadPages(moho)
	self.note = #frames .. (#frames == 1 and " FAGE REPAIRED" or " FAGES REPAIRED"); self.noteFrame = moho.frame
	moho:UpdateUI()
	pcall(function() if view then view:DrawMe() end end)
	pcall(function() MOHO.Redraw() end)
	self:Explain("repInfo", "Repair Broken Fages", {
		{ image = "ScriptResources/chz_moho_flipbook/chz_broken_fage", text = {
			"A broken fage looks like this.",
			"Some of its bone keys were missing.",
		} },
		"Repair put them back, using the pose each fage showed.",
		"Fages repaired: " .. string.format("%d", #frames) .. ".",
	})
end

-- 2+ selected fabs with no unselected fab between them -> true
function T:SelectedRun()
	local n, first, last = 0, nil, nil
	for i, p in ipairs(self.pages or {}) do
		if self.sel[p.frame] then
			n = n + 1
			first = first or i
			last = i
		end
	end
	return n >= 2 and (last - first + 1) == n
end

-- name box, then make the riffle from the selected fabs
function T:MakeRiffleAsk(moho)
	-- HS: the selection is (inside) a pasted copy of a riffle -> offer to update that riffle
	local copyName = nil
	pcall(function()
		self:ReadPages(moho)
		local fs = {}
		for f in pairs(self.sel) do table.insert(fs, f) end
		table.sort(fs)
		if #fs == 0 then return end
		for _, c in ipairs(self.copies or {}) do
			if fs[1] >= c.frame and fs[#fs] <= c.frame + c.len - 1 then copyName = c.name end
		end
	end)
	if copyName then
		local r = LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "These fages are a copy of the riffle '" .. copyName .. "'.",
			"Update '" .. copyName .. "' to match them?", nil, "Update '" .. copyName .. "'", "New name...", "Cancel")
		if r == 0 then
			self.skipReplaceAsk = true
			pcall(function() self:MakeRiffle(moho, copyName) end)
			self.skipReplaceAsk = nil
			return
		elseif r ~= 1 then
			return
		end
	end
	if not self:RiffleFrames(moho) then return end   -- 3 Dec: check the selection before asking for a name
	NameDlg.result = nil
	local ok, err = pcall(function()
		local d = NameDlg:new("", "Name this riffle")
		if d:DoModal() == LM.GUI.MSG_CANCEL then NameDlg.result = nil end
	end)
	if not ok then
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Flipbook couldn't open the name box.", tostring(err), nil, "OK", nil, nil)
	elseif NameDlg.result and clean(NameDlg.result) ~= "" then
		self:MakeRiffle(moho, NameDlg.result)
	end
end

-- ask for a name for the fab at frame f (after a capture); blank / Cancel = no name
-- v4.8: next name in a numbered run: the nearest named fab before f ends in a
-- number (Wave1) -> Wave2, skipping numbers already used
function T:SuggestName(moho, f)
	local names = {}
	pcall(function() names = self:ReadNames(moho) or {} end)
	local used, bestF, base = {}, nil, nil
	for fr, nm in pairs(names) do
		used[nm:lower()] = true
		if fr < f and (bestF == nil or fr > bestF) then bestF, base = fr, nm end
	end
	base = base or self.lastName
	if base == nil then return "" end
	-- v5.4: Wave1 -> Wave2 at the end; inserted between Wave1 and Wave2 -> Wave1.1, Wave1.2
	local stem, main, sub = base:match("^(.-)(%d+)%.(%d+)$")
	if not stem then stem, main = base:match("^(.-)(%d+)$") end
	if not stem then return "" end
	main = tonumber(main); sub = sub and tonumber(sub) or 0
	local laterSame = false
	for fr, nm in pairs(names) do
		if fr > f then
			local st2 = nm:match("^(.-)%d+%.?%d*$")
			if st2 and st2:lower() == stem:lower() then laterSame = true end
		end
	end
	if laterSame then
		local s2 = sub + 1
		while used[(stem .. main .. "." .. s2):lower()] do s2 = s2 + 1 end
		return stem .. main .. "." .. s2
	end
	local n = main + 1
	while used[(stem .. n):lower()] do n = n + 1 end
	return stem .. n
end

-- v4.10: after the camera: a fab that already had a name keeps it (no name box) and
-- its change can ripple to every fab of that name; a new fab asks for a name
function T:NameAt(moho, f)
	self:ReadPages(moho)
	local i = self:IndexOfFrame(f)
	return i and self.pages[i].name or nil
end

-- ===== HS: one interpolation per fab =====
-- Moho's interpolation setting only changes the keys selected in the timeline, so a fab's
-- drawing keys could keep a different interpolation from its bone keys. These keep them together.
T.INTERPS = {}
for _, it in ipairs({ { "Step", "INTERP_STEP" }, { "Linear", "INTERP_LINEAR" }, { "Smooth", "INTERP_SMOOTH" },
	{ "Ease in/out", "INTERP_EASE" }, { "Ease in", "INTERP_EASE_IN" }, { "Ease out", "INTERP_EASE_OUT" } }) do
	if MOHO[it[2]] ~= nil then table.insert(T.INTERPS, { label = it[1], mode = MOHO[it[2]] }) end
end
T.newInterp = nil     -- nil = leave Moho's default; else an interpMode for new fabs
T.MSG_INTERP = MOHO.MSG_BASE + 700   -- +i: set the fab(s); +50+i: new fabs; +49: new fabs = default

local function setMode(ch, f, mode, v1, v2)
	pcall(function()
		if not ch:HasKey(f) then return end
		local it = MOHO.InterpSetting:new_local()
		ch:GetKeyInterp(f, it)
		if it.interpMode == POSE_MODE then return end   -- never touch linked-riffle keys
		it.interpMode = mode
		if v1 ~= nil then it.val1 = v1 end
		if v2 ~= nil then it.val2 = v2 end
		ch:SetKeyInterp(f, it)
	end)
end
-- the fab's interpolation, read from its bone keys
function T:FabInterp(moho, f)
	local skel = moho:Skeleton()
	if skel == nil then return nil end
	for i = 0, skel:CountBones() - 1 do
		for _, ch in ipairs(channels(skel:Bone(i))) do
			local r = nil
			pcall(function()
				if ch:HasKey(f) then
					local it = MOHO.InterpSetting:new_local(); ch:GetKeyInterp(f, it)
					if it.interpMode ~= POSE_MODE then r = { it.interpMode, it.val1, it.val2 } end
				end
			end)
			if r then return r end
		end
	end
	return nil
end
-- give every key of fab f (bones and drawing) one interpolation; bonesToo=false = drawing only
function T:SetFabInterp(moho, f, mode, v1, v2, bonesToo)
	local skel = moho:Skeleton()
	if bonesToo ~= false and skel then
		for i = 0, skel:CountBones() - 1 do
			for _, ch in ipairs(channels(skel:Bone(i))) do setMode(ch, f, mode, v1, v2) end
		end
	end
	for _, e in ipairs(self:Extras(moho)) do setMode(e.ch, f, mode, v1, v2) end
end
-- after Flipbook writes a fab: the drawing keys follow the bone keys (or the New-fabs setting)
function T:ApplyInterpTo(moho, f)
	if f == nil or f < 1 then return end
	if self.newInterp ~= nil then
		self:SetFabInterp(moho, f, self.newInterp, nil, nil, true)
	else
		local fi = self:FabInterp(moho, f)
		if fi then self:SetFabInterp(moho, f, fi[1], fi[2], fi[3], false) end
	end
end
-- the menu: set the selected fabs (or the one you're on), or choose what new fabs get
function T:InterpPick(moho, msg)
	local n = msg - self.MSG_INTERP
	if n == 49 then self.newInterp = nil; self:BuildInterpMenu(); return end
	if n > 50 then
		local it = self.INTERPS[n - 50]
		if it then self.newInterp = it.mode end
		self:BuildInterpMenu(); return
	end
	local it = self.INTERPS[n]
	if not it then return end
	self:ReadPages(moho)
	local list = {}
	for f in pairs(self.sel) do table.insert(list, f) end
	local idx, exact = self:CurrentIndex(moho.frame)
	if #list == 0 and exact then list = { moho.frame } end
	if #list == 0 then
		LM.GUI.Alert(LM.GUI.ALERT_INFO, "Go to a fage, or select some, first.", "Then pick the interpolation.", nil, "OK", nil, nil)
		return
	end
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	for _, f in ipairs(list) do self:SetFabInterp(moho, f, it.mode, nil, nil, true) end
	moho.document:SetDirty()
	moho:UpdateUI()
	self.note = string.upper(it.label) .. " ON " .. #list .. (#list == 1 and " FAGE" or " FAGES"); self.noteFrame = moho.frame
end
function T:BuildInterpMenu()
	if self.interpPopup == nil then return end
	pcall(function()
		local m = LM.GUI.Menu("Interpolation")
		-- F-2.16: Pose Test (was the Rough tick box) lives here now: a switch for every fage at once
		m:AddItem("Every fage:", 0, self.MSG_INTERP + 92); m:SetEnabled(self.MSG_INTERP + 92, false)
		m:AddItem("   Pose test: all Step (no inbetweens)", 0, self.MSG_ROUGH)
		m:SetChecked(self.MSG_ROUGH, self.rough and true or false)
		m:AddItem("   Back to each fage's own interpolation", 0, self.MSG_SMOOTH)
		m:SetChecked(self.MSG_SMOOTH, not self.rough)
		m:AddItem("", 0, 0)
		m:AddItem("This fage / selected fages:", 0, self.MSG_INTERP + 90); m:SetEnabled(self.MSG_INTERP + 90, false)
		for i, it in ipairs(self.INTERPS) do m:AddItem("   " .. it.label, 0, self.MSG_INTERP + i) end
		m:AddItem("", 0, 0)
		m:AddItem("New fages get:", 0, self.MSG_INTERP + 91); m:SetEnabled(self.MSG_INTERP + 91, false)
		m:AddItem("   Moho's default", 0, self.MSG_INTERP + 49)
		m:SetChecked(self.MSG_INTERP + 49, self.newInterp == nil)
		for i, it in ipairs(self.INTERPS) do
			m:AddItem("   " .. it.label, 0, self.MSG_INTERP + 50 + i)
			m:SetChecked(self.MSG_INTERP + 50 + i, self.newInterp == it.mode)
		end
		self.interpMenu = m
		self.interpPopup:SetMenu(m)
	end)
end

-- ===== HS: broken fabs (some of a fab's bone keys deleted by hand) =====
function T:RepairBroken(moho, onlyFrame)   -- 26 Nov: onlyFrame = repair just that fage (Alt-click)
	self:ReadPages(moho)
	local skel = moho:Skeleton()
	if skel == nil then return end
	local n = 0
	pcall(function() moho.document:PrepUndo(moho.layer) end)
	for _, p in ipairs(self.pages) do
		if p.broken and (onlyFrame == nil or p.frame == onlyFrame) then
			local tag = nil
			for i = 0, skel:CountBones() - 1 do
				for _, ch in ipairs(channels(skel:Bone(i))) do
					if tag == nil then pcall(function() if ch:HasKey(p.frame) then tag = getTag(ch, p.frame) end end) end
				end
			end
			for i = 0, skel:CountBones() - 1 do
				for _, ch in ipairs(channels(skel:Bone(i))) do
					pcall(function()
						if not ch:HasKey(p.frame) then
							ch:SetValue(p.frame, ch:GetValue(p.frame))
							if tag then setTag(ch, p.frame, tag) end
						end
					end)
				end
			end
			self:ApplyInterpTo(moho, p.frame)
			n = n + 1
		end
	end
	moho.document:SetDirty()
	self:ReadPages(moho)
	moho:UpdateUI()
	LM.GUI.Alert(LM.GUI.ALERT_INFO, n == 0 and "No Broken fages." or ("Repaired " .. n .. (n == 1 and " Broken fage." or " Broken fages.")),
		"Missing bone keys were put back at the pose each fage shows now.", nil, "OK", nil, nil)
end

function T:AfterCapture(moho, f, hadName)
	if f < 1 then return end
	pcall(function() self:ApplyInterpTo(moho, f) end)   -- HS
	local here = moho.frame
	if hadName then
		self:UpdateEverywhere(moho, hadName, f, true)
	elseif self.askName then
		self:AskNameFor(moho, f)
	end
	pcall(function() moho:SetCurFrame(here) end)
end

function T:AskNameFor(moho, f)
	-- v4.8: breakdowns aren't named (Settings)
	if self.noBrkNames then
		self:ReadPages(moho)
		local i = self:IndexOfFrame(f)
		if i and self.pages[i].breakdown then return end
	end
	local start = self.autoNum and self:SuggestName(moho, f) or ""
	NameDlg.result = nil
	local ok, err = pcall(function()
		local d = NameDlg:new(start)
		if d:DoModal() == LM.GUI.MSG_CANCEL then NameDlg.result = nil end
	end)
	if not ok then
		-- the box couldn't open: say why instead of failing silently
		LM.GUI.Alert(LM.GUI.ALERT_WARNING, "Flipbook couldn't open the name box.", tostring(err), nil, "OK", nil, nil)
		return
	end
	if NameDlg.result == nil or clean(NameDlg.result) == "" then return end
	self.lastName = clean(NameDlg.result)
	self:NameFab(moho, f, NameDlg.result)
end

-- name the fab at frame f and save its pose (same as the Name box)
function T:NameFab(moho, f, name)
	self:SetName(moho, f, name)
	local nm = clean(name)
	if nm ~= "" then
		local save = true
		if self:HasSavedPose(moho, nm) then
			save = (LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "A saved pose called '" .. nm .. "' already exists.",
				"Replace it with this fage's pose?", nil, "Replace", "Keep old", nil) == 0)
		end
		if save then self:SavePose(moho, nm, f) end
	end
	moho.document:SetDirty()
	self:ReadPages(moho)
	self:CleanNames(moho)
end

T.STEPS = { 1, 2, 4, 6, 8, 12, 16, 24 }
T.HOLDS = { 2, 4, 6, 8, 12, 16 }
T.PAUSES = { 2, 4, 6, 8, 12, 16, 24 }
function T:BuildSettings()
	if not self.setPopup then return end
	pcall(function()
		-- GZ-2: short and grouped. Jump, Hold and Pause lengths are set on the Fimeline pills
		-- (click the number to step it, Shift-click to step back, double-click to type one).
		local m = LM.GUI.Menu(self.GEAR)
		local function head(txt, id) m:AddItem(txt, 0, id); m:SetEnabled(id, false) end
		local function tick(txt, id, on, enabled)
			m:AddItem("      " .. txt, 0, id); m:SetChecked(id, on and true or false)
			if enabled == false then m:SetEnabled(id, false) end
		end
		head("NAMING", self.MSG_SETBASE + 20)
		tick("Ask for a name on each capture", self.MSG_SETBASE + 60, self.askName)
		tick("Don't name breakdowns", self.MSG_SETBASE + 61, self.noBrkNames)
		tick("Auto-number (Wave1, Wave2...)", self.MSG_SETBASE + 62, self.autoNum)
		m:AddItem("", 0, 0)
		head("FAGE PICTURES", self.MSG_SETBASE + 40)
		tick("Show pictures in the fages", self.MSG_SETBASE + 64, self.showPoses)
		tick("Artwork (stick figure until a picture is taken)", self.MSG_SETBASE + 96, self.picMode ~= "sticks", self.showPoses)
		tick("Stick figures only", self.MSG_SETBASE + 97, self.picMode == "sticks", self.showPoses)
		-- F-2.16 (Doug, 25 Nov): only for Stick figures only (greyed while Artwork is chosen)
		tick("Show control bones", self.MSG_SETBASE + 63, self.showCtrl, self.showPoses and self.picMode == "sticks")
		m:AddItem("      Refresh Preview Images", 0, self.MSG_SETBASE + 98)
		m:SetEnabled(self.MSG_SETBASE + 98, self.showPoses)
		-- F-2.16: only offered while Stick figures only is ticked (it only tunes stick figures)
		if self.picMode == "sticks" then
			m:AddItem("      Stick figure setup...", 0, self.MSG_SETBASE + 95)
			m:SetEnabled(self.MSG_SETBASE + 95, self.showPoses)
		end
		m:AddItem("", 0, 0)
		head("DISPLAY UNITS", self.MSG_SETBASE + 90)   -- F-2.16 (Doug, 26 Nov: was PAUSE, then PAUSE DISPLAY UNITS; covers the ruler too)
		tick("Pause in frames", self.MSG_SETBASE + 91, self.pauseUnits ~= "seconds")
		tick("Pause in seconds (worked out from the frame rate)", self.MSG_SETBASE + 92, self.pauseUnits == "seconds")
		-- 26 Nov (Doug): the time ruler uses the same units; half-second marks only when counting frames
		tick("Ruler: marks every half second", self.MSG_SETBASE + 77, self.rulerHalf == true, self.pauseUnits ~= "seconds")
		-- 28 Nov (Doug): compact bar for laptop screens (125-150% Windows scaling), full bar for big screens
		m:AddItem("", 0, 0)
		head("OPTIONS BAR", self.MSG_SETBASE + 65)
		tick("Full bar", self.MSG_SETBASE + 66, self.barMinimal ~= true)
		tick("Minimal bar", self.MSG_SETBASE + 67, self.barMinimal == true)
		-- F-2.16 (Doug, 25 Nov): Hold and Key Capture Method grouped under ADVANCED. Menu text can't be made
		-- bigger, so ADVANCED is in capitals and its parts are indented under it. 27 Nov (Doug): the double
		-- line showed a gap between its lines; one line now (Moho's menu lines can't be recoloured)
		m:AddItem("", 0, 0)
		head("ADVANCED", self.MSG_SETBASE + 69)
		head("      Hold", self.MSG_SETBASE + 78)
		tick("      Built-in (fewer keys)", self.MSG_HNAT, self.holdMode == "native")
		tick("      Extra key at hold end", self.MSG_HKEYS, self.holdMode == "keys")
		-- one global choice, named for what the camera keys ("Lock everything" was dropped)
		head("      Key Capture Method", self.MSG_SETBASE + 74)
		tick("      Bones and artwork (recommended)", self.MSG_SETBASE + 70, self.pinMode ~= "changed")
		tick("      Bones only (you key the artwork yourself)", self.MSG_SETBASE + 72, self.pinMode == "changed")
		tick("Show playhead on Fimeline", self.MSG_SETBASE + 79, self.showPlayhead ~= false)
		-- F-2.16 (Doug, 25 Nov): tooltips and tutorial mode under HELP, at the bottom
		m:AddItem("", 0, 0)
		head("HELP", self.MSG_SETBASE + 93)
		-- 26 Nov (Doug): two levels of tooltips (and off)
		tick("Tooltips: Show all", self.MSG_SETBASE + 73, self.tipLevel == "all")
		tick("Tooltips: Show hard stuff only", self.MSG_SETBASE + 76, self.tipLevel == "hard")
		tick("Tooltips: Off", self.MSG_SETBASE + 75, self.tipLevel == "off")
		tick("Tutorial Mode", self.MSG_SETBASE + 94, self.tutorial ~= false)
		m:AddItem("", 0, 0)
		head("Moho Flipbook " .. self:Version(), self.MSG_SETBASE + 99)
		self.setMenu = m
		self.setPopup:SetMenu(m)
		self.setPopup:Redraw()
	end)
end

-- F-2.16: the Fimeline follows Moho's playhead. Called when Moho updates the tool (frame
-- change, click, button), never from the drawing routine, because it recolours keys.
--   on a fage   : that fage becomes the selection (kept as is if it is already selected)
--   between     : a single selection is dropped; several selected fages stay selected
-- While the playhead is being stepped fast, only the Fimeline's selection changes; the key
-- colours in Moho's timeline catch up on the next update that isn't part of a fast run.
function T:FollowPlayhead(moho)
	if self.wfEdit or self.mouseIsDown or self.drag ~= nil then return end
	local playing = false
	pcall(function() playing = moho:IsPlaying() end)
	if playing then return end
	local f = moho.frame
	if f ~= 0 then self.zeroBack = nil end   -- 26 Nov (Doug): frame 0 reached any other way: the button doesn't jump back
	local now = os.clock()
	local rapid = self.followT ~= nil and (now - self.followT) < 0.25 and self.followFrame ~= f
	self.followT = now
	if self.followFrame == f and not self.followColours then return end
	self.followFrame = f
	local idx, exact = self:CurrentIndex(f)
	local n = 0
	for _ in pairs(self.sel) do n = n + 1 end
	local changed = false
	if exact and self.pages[idx] then
		if not self.sel[f] then
			self.sel = { [f] = true }
			self.anchor = f
			changed = true
		end
	elseif n == 1 then
		self.sel = {}
		changed = true
	end
	if changed or self.followColours then
		if rapid then
			self.followColours = true
		else
			self.followColours = nil
			self.quietSel = true
			pcall(function() self:ApplySelColours(moho) end)
			self.quietSel = nil
		end
	end
end

function T:UpdateWidgets(moho)
	if not self:HasBones(moho) then return end   -- F-2.16
	if self.noBar then return end   -- F-2.16: the bar was built empty (no bone layer then); it fills when the tool is next picked
	moho = self:Wrap(moho)
	self:ReportPrev(moho)
	self.lenCache = {}          -- riffles may have been edited in the Actions window
	self:ReadPages(moho)
	pcall(function() self:LoadPoseTestMemo(moho) end)   -- F-2.16: Pose Test state from the file
	pcall(function()   -- F-2.16 fix: Pose Test switched on before the file was first saved
		local fn = self.rough and self:PoseTestPath(moho) or nil
		if fn and self.ptWritten ~= fn then self:SavePoseTestMemo(moho); self.ptWritten = fn end
	end)
	pcall(function() self:FollowPlayhead(moho) end)   -- F-2.16
	self:TryShoot(moho)
	self:CleanNames(moho)
	self:BuildSettings()
	pcall(function() self.swS:SetValue(self.snapType ~= "breakdown"); self.swB:SetValue(self.snapType == "breakdown") end)
	pcall(function() self.holdTog:SetValue(self.holdOn and true or false); self.jumpTog:SetValue(self.jump ~= false) end)
	pcall(function() self.roughBox:SetValue(self.rough) end)
	-- F-2.16: the bar's number boxes and the -n / +n hold buttons
	pcall(function() self.holdBox:SetValue(self.holdDefault or 0) end)
	pcall(function() self.stepBox:SetValue(self.step or 1) end)
	pcall(function()
		local n = string.format("%d", math.max(1, self.holdDefault or 4))
		self.subHoldBtn:SetLabel("-" .. n, false); self.addHoldBtn:SetLabel("+" .. n, false)
	end)
	pcall(function()
		if self.pauseUnits == "seconds" then self.pauseBox:SetValue(secsText(self.pauseSecs) .. "s")
		else self.pauseBox:SetValue(string.format("%d", self.pauseLen or 6)) end
	end)
	local idx, exact = self:CurrentIndex(moho.frame)
	if self.nameBox then
		local nm = ""
		if exact and self.pages[idx] then nm = self.pages[idx].name or "" end
		pcall(function() self.nameBox:SetValue(nm) end)
	end
	if self.poseMenu then
		self.namedList = {}
		pcall(function()
			self.poseMenu = LM.GUI.Menu("Pose")
			self.posePopup:SetMenu(self.poseMenu)
			local allSaved = self:SavedPoseNames(moho)
			local saved = self:ShownNames(moho, "p", allSaved)   -- 3 Dec: deleted (hidden) poses left off
			local savedSet = {}
			for _, n in ipairs(allSaved) do savedSet[n] = true end
			for _, n in ipairs(saved) do
				table.insert(self.namedList, { kind = "saved", name = n })
				self.poseMenu:AddItem(n, 0, self.MSG_POSE + #self.namedList)
			end
			-- named fabs whose pose isn't saved yet (older names) - copied from the fab
			for _, p in ipairs(self.pages) do
				if p.name and not savedSet[p.name] then
					table.insert(self.namedList, { kind = "fab", frame = p.frame, name = p.name })
					self.poseMenu:AddItem(p.name .. "  (fage " .. string.format("%d", p.frame) .. ", not saved)", 0, self.MSG_POSE + #self.namedList)
				end
			end
			-- v4.9: on a named fab that has namesakes: update them all to match
			pcall(function()
				local here = self:IndexOfFrame(moho.frame)
				local hp = here and self.pages[here]
				if hp and hp.name then
					local n = 0
					for _, p in ipairs(self.pages) do if p.name == hp.name and p.frame ~= hp.frame and not p.ref then n = n + 1 end end
					if n > 0 then
						self.poseMenu:AddItem("", 0, 0)
						table.insert(self.namedList, { kind = "update", name = hp.name })
						self.poseMenu:AddItem("Update every '" .. hp.name .. "' to match this fage (" .. n .. ")", 0, self.MSG_POSE + #self.namedList)
					end
				end
			end)
			if #self.namedList == 0 then
				self.poseMenu:AddItem("(name a fage to save its pose)", 0, self.MSG_POSE)
				self.poseMenu:SetEnabled(self.MSG_POSE, false)
			end
			-- F-2.16: Duplicate and Ripple (was a button on the bar) acts on the fage you're on
			self.poseMenu:AddItem("", 0, 0)
			self.poseMenu:AddItem("Duplicate and Insert (copy this fage, push later ones)...", 0, self.MSG_INS)
			self.poseMenu:AddItem("Rename This Fage...", 0, self.MSG_RENAME)
			if #saved > 0 then
				self.poseMenu:AddItem("", 0, 0)
				for _, n in ipairs(saved) do
					table.insert(self.namedList, { kind = "forget", name = n })
					self.poseMenu:AddItem("Forget: " .. n, 0, self.MSG_POSE + #self.namedList)
				end
				self.poseMenu:AddItem("", 0, 0)
				self.poseMenu:AddItem("Delete All Poses...", 0, self.MSG_DELPOSES)
			end
			self.posePopup:Redraw()
		end)
	end
	if self.riffMenu then
		pcall(function()
			self.riffMenu = LM.GUI.Menu("Riffle")
			self.riffPopup:SetMenu(self.riffMenu)
			self.riffList = self:ShownNames(moho, "r", self:RiffleNames(moho))   -- 3 Dec: deleted (hidden) riffles left off
			self.riffMenu:AddItem("Make riffle from selected fages...", 0, self.MSG_RNEW)
			if #self.riffList > 0 then self.riffMenu:AddItem("", 0, 0) end
			for i, n in ipairs(self.riffList) do self.riffMenu:AddItem(n, 0, self.MSG_RPICK + i) end
			-- F-2.16: how a picked riffle is placed (was a tick box on the bar)
			self.riffMenu:AddItem("", 0, 0)
			self.riffMenu:AddItem("Place as Reference (stays linked)", 0, self.MSG_LINK)
			self.riffMenu:SetChecked(self.MSG_LINK, self.linked and true or false)
			if #self.riffList > 0 then
				self.riffMenu:AddItem("", 0, 0)
				self.riffMenu:AddItem("Delete All Riffles...", 0, self.MSG_DELRIFFS)
			end
			self.riffPopup:Redraw()
		end)
	end
	pcall(function() self.linkBox:SetValue(self.linked) end)
	if false then
		local n = #self.pages
		local s
		if n == 0 then s = "No pages yet"
		elseif idx == 0 then s = "Before page 1 · frame " .. moho.frame
		else
			local p = self.pages[idx]
			s = (exact and "Page " or "After page ") .. idx .. "/" .. n .. " · f" .. moho.frame ..
				" · hold " .. p.hold .. " · next in " .. p.span
		end
		local ns = 0
		for _ in pairs(self.sel) do ns = ns + 1 end
		if ns > 1 then s = s .. " · " .. ns .. " selected" end
		if self.rough then s = s .. " · ROUGH" end
		pcall(function() self.status:SetValue(s) end)
	end
end

function T:HandleMessage(moho, view, msg)
	if not self:HasBones(moho) then return end   -- F-2.16: no bone layer: nothing to do
	-- HS
	if msg == self.MSG_INTERP + 99 then   -- 26 Nov: repair, pictures, then the box
		self:RepairFlow(self:Wrap(moho), view)
		return
	end
	if msg > self.MSG_INTERP and msg < self.MSG_INTERP + 90 then
		self:InterpPick(self:Wrap(moho), msg)
		pcall(function() view:DrawMe() end)
		return
	end
	moho = self:Wrap(moho)
	if msg == self.MSG_INTERPDLG then self:InterpDialog(moho)   -- F-2.16
	elseif msg == self.MSG_RENAME then self:RenameFage(moho)
	elseif msg == self.MSG_CONVERT then self:ConvertWhite(moho)

	elseif msg == self.MSG_PREV then self:GoPage(moho, -1)
	elseif msg == self.MSG_NEXT then self:GoPage(moho, 1)
	elseif msg == self.MSG_SNAP and (function() self:ReadPages(moho); return self:SelectedRun() end)() then
		self:MakeRiffleAsk(moho)
	elseif msg == self.MSG_SNAP or msg == self.MSG_KEY or msg == self.MSG_BRK then
		if msg == self.MSG_KEY then self.snapType = "key" elseif msg == self.MSG_BRK then self.snapType = "breakdown" end
		local f = moho.frame
		local had = self:NameAt(moho, f)
		if self:Snapshot(moho, false) ~= false then self:AfterCapture(moho, f, had) end
	elseif msg == self.MSG_STEP then self.step = math.max(1, self.stepBox:IntValue()); moho:UpdateUI()
	elseif msg == self.MSG_HOLD then
		-- F-2.16: the box only sets the hold for new fages (it no longer changes the fage you're on
		-- as a side effect; -n / +n and the hold ticks change existing fages)
		self.holdDefault = math.max(0, self.holdBox:IntValue())
		moho:UpdateUI()
	elseif msg == self.MSG_PAUSEBOX then   -- F-2.16
		local txt = ""
		pcall(function() txt = self.pauseBox:Value() end)
		local v = tonumber((tostring(txt):gsub("[sS%s]", "")))
		if v and v > 0 then
			if self.pauseUnits == "seconds" then self.pauseSecs = math.min(60, v)
			else self.pauseLen = math.max(1, math.min(999, math.floor(v + 0.5))) end
		end
		moho:UpdateUI()
	elseif msg == self.MSG_HOFF then self.holdOn = false
	elseif msg == self.MSG_HKEYS then self.holdMode = "keys"
	elseif msg == self.MSG_HNAT then self.holdMode = "native"
	elseif msg == self.MSG_SETBASE + 61 then self.noBrkNames = not self.noBrkNames; self:BuildSettings()
	elseif msg == self.MSG_SETBASE + 62 then self.autoNum = not self.autoNum; self:BuildSettings()
	elseif msg == self.MSG_SETBASE + 63 then self.showCtrl = not self.showCtrl; self:BuildSettings(); moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 95 then
		self.wfEdit = true; self.wfDrag = nil; self.wfSel = {}
		self.wfArt = nil
		pcall(function() self.wfArt = self:GrabShot(moho) end)   -- this frame's artwork, shown faintly in the editor
		moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 94 then
		-- F-2.16: tutorial mode on / off. Switching it on brings back every explanation box,
		-- including any whose "Show this each time" was unticked.
		self.tutorial = (self.tutorial == false)
		if self.tutorial then self.dupInfo, self.repInfo, self.holdInfo, self.jumpInfo, self.boneInfo, self.claimInfo, self.linkInfo = true, true, true, true, true, true, true end
		self:BuildSettings()
	elseif msg == self.MSG_SETBASE + 79 then self.showPlayhead = (self.showPlayhead == false); self:BuildSettings(); pcall(function() view:DrawMe() end)
	elseif msg == self.MSG_SETBASE + 73 or msg == self.MSG_SETBASE + 76 or msg == self.MSG_SETBASE + 75 then
		-- 26 Nov (Doug): Tooltips: Show all / Show hard stuff only / Off (options bar: when the tool is next picked)
		self.tipLevel = (msg == self.MSG_SETBASE + 73) and "all" or (msg == self.MSG_SETBASE + 76) and "hard" or "off"
		self.showTips = self.tipLevel ~= "off"
		self.tip = nil; self:BuildSettings(); pcall(function() view:DrawMe() end)
	elseif msg == self.MSG_SETBASE + 91 then self.pauseUnits = "frames"; self:BuildSettings(); moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 92 then self.pauseUnits = "seconds"; self:BuildSettings(); moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 66 or msg == self.MSG_SETBASE + 67 then
		-- 28 Nov (Doug): the bar is only rebuilt when the tool is picked, so say so
		local want = (msg == self.MSG_SETBASE + 67)
		if want ~= (self.barMinimal == true) then
			self.barMinimal = want
			self:BuildSettings()
			pcall(function() LM.GUI.Alert(LM.GUI.ALERT_INFO, "Options bar: " .. (want and "Minimal" or "Full") .. ".",
				"To see it: click any other tool, then click Flipbook again.", nil, "OK", nil, nil) end)
		end
	elseif msg == self.MSG_SETBASE + 77 then self.rulerHalf = not self.rulerHalf; self:BuildSettings(); pcall(function() view:DrawMe() end)
	elseif msg == self.MSG_SETBASE + 96 then self.picMode = "art"; self:BuildSettings(); moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 97 then self.picMode = "sticks"; self:BuildSettings(); moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 98 then self:RefreshPreviewImages(moho); pcall(function() view:DrawMe() end)
	elseif msg == self.MSG_SETBASE + 64 then self.showPoses = not self.showPoses; self:BuildSettings(); moho:UpdateUI()
	elseif msg == self.MSG_SETBASE + 70 then self.pinMode = "pin"; self:BuildSettings()
	elseif msg == self.MSG_SETBASE + 71 then self.pinMode = "pin"; self:BuildSettings()   -- (Lock everything: retired)
	elseif msg == self.MSG_SETBASE + 72 then self.pinMode = "changed"; self:BuildSettings()
	elseif msg == self.MSG_SETBASE + 60 then self.askName = not self.askName
	elseif msg == self.MSG_ADDH then self:AddHoldToFabs(moho, 1)
	elseif msg == self.MSG_SUBH then self:AddHoldToFabs(moho, -1)
	elseif msg == self.MSG_HTOG then
		-- F-2.16: explains itself first; Cancel leaves the switch as it was
		local want = self.holdTog:Value() and true or false
		if self:AskHold() then self.holdOn = want else pcall(function() self.holdTog:SetValue(self.holdOn and true or false) end) end
	elseif msg == self.MSG_JTOG then
		-- 26 Nov: explains itself first; Cancel leaves the switch as it was
		local want = self.jumpTog:Value() and true or false
		if self:AskJump() then self.jump = want else pcall(function() self.jumpTog:SetValue(self.jump ~= false) end) end
	elseif msg == self.MSG_MODES then self.snapType = "key"
	elseif msg == self.MSG_MODEB then self.snapType = "breakdown"
	elseif msg == self.MSG_RTOG then self:SetRough(moho, self.roughBox:Value() and true or false)
	elseif msg > self.MSG_SETBASE and msg <= self.MSG_SETBASE + #self.STEPS then
		self.step = self.STEPS[msg - self.MSG_SETBASE]
	elseif msg > self.MSG_SETBASE + 20 and msg <= self.MSG_SETBASE + 20 + #self.HOLDS then
		self.holdOn = true; self.holdDefault = self.HOLDS[msg - self.MSG_SETBASE - 20]
	elseif msg == self.MSG_INS then if self:AskDuplicate() then self:InsertFab(moho) end   -- F-2.16
	elseif msg == self.MSG_PAUSE then self:InsertPause(moho)
	elseif msg > self.MSG_SETBASE + 80 and msg <= self.MSG_SETBASE + 80 + #self.PAUSES then
		self.pauseLen = self.PAUSES[msg - self.MSG_SETBASE - 80]; self:BuildSettings()
	elseif msg == self.MSG_DEL then self:DeletePage(moho)
	elseif msg == self.MSG_RNEW then self:MakeRiffleAsk(moho)
	elseif msg == self.MSG_DELPOSES or msg == self.MSG_DELRIFFS then
		-- 3 Dec (Doug): warn, then take every saved pose (or riffle) off its menu. The actions stay.
		local poses = (msg == self.MSG_DELPOSES)
		local kind = poses and "p" or "r"
		local shown = self:ShownNames(moho, kind, poses and self:SavedPoseNames(moho) or self:RiffleNames(moho))
		if #shown > 0 then
			local what = poses and "pose" or "riffle"
			local n = #shown
			if LM.GUI.Alert(LM.GUI.ALERT_WARNING,
				"Delete all " .. n .. " saved " .. what .. (n > 1 and "s" or "") .. " from the " .. (poses and "Pose" or "Riffle") .. " menu?",
				"Their Moho actions stay in the Actions window, and fages already placed don't change. " ..
				"This can't be undone from the menu.", nil, "Delete All", "Cancel", nil) == 0 then
				local set = self:HiddenNames(moho, kind)
				for _, nm in ipairs(shown) do set[nm] = true end
				self:SetHiddenNames(moho, kind, set)
				moho.document:SetDirty()
			end
		end
	elseif msg == self.MSG_RIFF then
		if self:MakeRiffle(moho, self.riffBox:Value()) then pcall(function() self.riffBox:SetValue("") end) end
	elseif msg == self.MSG_ROUGH then if not self.rough then self:SetRough(moho, true) end; self:BuildInterpMenu()
	elseif msg == self.MSG_SMOOTH then if self.rough then self:SetRough(moho, false) end; self:BuildInterpMenu()
	elseif msg == self.MSG_NAME then
		self:ReadPages(moho)
		local idx, exact = self:CurrentIndex(moho.frame)
		local f = moho.frame
		if f >= 1 then
			-- 28 Nov (Doug): typing a name in a gap made an unclaimed fage. Posing on a new frame makes Moho
			-- key the bones itself, so the frame already had an (unclaimed) page and only the name was set.
			-- Now a gap or an unclaimed page is captured first, exactly like the camera (P or B mode, picture,
			-- default hold, no jump); a riffle reference is never captured over.
			local pg = exact and idx > 0 and self.pages[idx] or nil
			local real = pg and (pg.star or pg.breakdown or pg.ref)
			if clean(self.nameBox:Value()) ~= "" and not real then
				if not self:Snapshot(moho, true) then return end
			else
				pcall(function() moho.document:PrepUndo(moho.layer) end)
			end
			self:SetName(moho, f, self.nameBox:Value())
			local nm = clean(self.nameBox:Value())
			if nm ~= "" then
				local save = true
				if self:HasSavedPose(moho, nm) then
					save = (LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "A saved pose called '" .. nm .. "' already exists.",
						"Replace it with this fage's pose?", nil, "Replace", "Keep old", nil) == 0)
				end
				if save then self:SavePose(moho, nm, f) end
			end
			moho.document:SetDirty()
			self:ReadPages(moho)
			self:CleanNames(moho)
		end
	elseif msg == self.MSG_LINK then
		-- 27 Nov (Doug): switching it on explains itself first (Tutorial Mode); Cancel leaves it off
		local want = not self.linked
		if want and not self:AskLink() then want = false end
		self.linked = want
		pcall(function() self.linkBox:SetValue(self.linked) end)
		moho:UpdateUI()   -- F-2.16: tick item in the Riffle menu
	elseif msg > self.MSG_RPICK and msg <= self.MSG_RPICK + 399 then
		local n = self.riffList and self.riffList[msg - self.MSG_RPICK]
		if n then
			if self.linked then self:PasteRiffleRef(moho, n) else self:PasteRiffleCopy(moho, n) end
		end
	elseif msg > self.MSG_POSE and msg <= self.MSG_POSE + 199 then
		local it = self.namedList and self.namedList[msg - self.MSG_POSE]
		if it then
			if it.kind == "saved" then self:PlaceSavedPose(moho, it.name)
			elseif it.kind == "fab" then self:CopyPoseHere(moho, it.frame)
			elseif it.kind == "update" then self:UpdateEverywhere(moho, it.name, moho.frame, false)
			elseif it.kind == "forget" then
				if LM.GUI.Alert(LM.GUI.ALERT_QUESTION, "Forget the saved pose '" .. it.name .. "'?",
					"Fages already placed are not affected.", nil, "Forget", "Cancel", nil) == 0 then
					pcall(function() moho.document:PrepUndo(moho.layer) end)
					self:ForgetPose(moho, it.name)
					moho.document:SetDirty()
				end
			end
		end
	end
	self:UpdateWidgets(moho)
	if view then pcall(function() view:DrawMe() end) end
	moho:UpdateUI()
end

-- F-2.3: speed log wrappers (inner work first, then the entry points)
do
	local f = T.GrabShot
	T.GrabShot = function(self, ...)
		local shot = f(self, ...)
		pcall(function()
			local pts = 0
			for _, it in ipairs(shot.items) do pts = pts + math.floor(#(it.pts or {}) / 2) end
			PERF.n.pieces = #shot.items; PERF.n.points = pts
		end)
		return shot
	end
end
-- F-2.4: Flipbook edits clear the fage-marks cache (button/menu actions, captures, drags)
do
	-- F-2.6: after an edit, work the marks out again straight away, while the channel list is
	-- still at hand, instead of on the next redraw (which stalled the playhead)
	local function remark(self, moho)
		self.flagCache = nil
		pcall(function() self:FabFlags(self:Wrap(moho)) end)
	end
	local hm = T.HandleMessage
	T.HandleMessage = function(self, moho, ...)
		self.flagCache = nil
		local r = table.pack(hm(self, moho, ...))
		remark(self, moho)
		return table.unpack(r, 1, r.n)
	end
	local snap = T.Snapshot
	T.Snapshot = function(self, moho, ...)
		self.flagCache = nil
		local r = table.pack(snap(self, moho, ...))
		pcall(function() self:ReadPages(self:Wrap(moho)) end)
		remark(self, moho)
		return table.unpack(r, 1, r.n)
	end
	local up = T.OnMouseUp
	T.OnMouseUp = function(self, moho, e)
		local edited = type(self.drag) == "table"
		local r = table.pack(up(self, moho, e))
		if edited then pcall(function() self:ReadPages(self:Wrap(moho)) end); remark(self, moho) end
		return table.unpack(r, 1, r.n)
	end
end
if DEV then for _, nm in ipairs({ "ReadPages", "ReadNames", "HoldFrames", "CleanNames", "BuildSettings", "TryShoot",
		"GrabShot", "SavePics", "DrawStrip", "UpdateWidgets", "Extras", "FabFlags", "PoseSig", "SigKey",
		"Snapshot", "LayerChans", "PinSavedPoses", "PinExtras", "AfterCapture", "SavePose" }) do
	PERF.wrap(T, nm)
end end
if DEV then
	local f = T.DrawMe
	T.DrawMe = function(self, moho, view)
		PERF.tick(moho)
		local t = os.clock()
		local r = table.pack(f(self, moho, view))
		PERF.add("DrawMe (whole redraw)", os.clock() - t)
		pcall(function() PERF.n.pages = #(self.pages or {}) end)
		return table.unpack(r, 1, r.n)
	end
end

-- F-2.1: note every entry into the tool for the crash trace (see "trace" near the top)
for _, nm in ipairs({ "DrawMe", "OnMouseDown", "OnMouseMoved", "OnMouseUp", "HandleMessage", "UpdateWidgets", "OnKeyDown", "DoLayout" }) do
	local f = T[nm]
	if type(f) == "function" then
		T[nm] = function(self, ...)
			trace(nm)
			-- F-2.6/2.7: the channel list is reused within one outermost call (a click, a menu
			-- pick, a redraw); redraws that happen while a name box is open don't clear it
			self._depth = (self._depth or 0) + 1
			if self._depth == 1 then self._exCache = nil end
			local r = table.pack(pcall(f, self, ...))
			self._depth = self._depth - 1
			if self._depth == 0 then self._exCache = nil end
			trace("idle")
			if not r[1] then error(r[2], 0) end
			return table.unpack(r, 2, r.n)
		end
	end
end