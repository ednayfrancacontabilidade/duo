-- **************************************************
-- ANM Frame Counter v1.0
-- Created by Animative
-- Stable modeless frame-range calculator for Moho Pro 14.x
--
-- Important stability note:
-- This version intentionally does NOT use TextList/ListBox/Table widgets.
-- On some macOS ARM builds of Moho 14.4, attaching an LM_Table to a
-- modeless dialog can cause a native EXC_BAD_ACCESS crash.
-- **************************************************

ScriptName = "ANM_FrameCounter"

ANM_FrameCounter = ANM_FrameCounter or {}

function ANM_FrameCounter:Name()
    return "ANM Frame Counter"
end

function ANM_FrameCounter:Version()
    return "1.0"
end

function ANM_FrameCounter:Description()
    return "Calculates multiple frame ranges, total frames and duration in a persistent floating panel."
end

function ANM_FrameCounter:Creator()
    return "Animative"
end

function ANM_FrameCounter:UILabel()
    return "ANM Frame Counter"
end

function ANM_FrameCounter:ColorizeIcon()
    return false
end

function ANM_FrameCounter:IsRelevant(moho)
    return true
end

function ANM_FrameCounter:IsEnabled(moho)
    return true
end

-- A modeless dialog cannot safely rebuild its layout while it is open.
-- For stability, row slots are created once. The action icon on each active row
-- is + while the row is empty and - as soon as either field contains a value.
ANM_FrameCounter.MAX_ROWS = 10
ANM_FrameCounter.activeRows = ANM_FrameCounter.activeRows or 1
ANM_FrameCounter.rows = ANM_FrameCounter.rows or {}
ANM_FrameCounter.fps = ANM_FrameCounter.fps or 25
ANM_FrameCounter.dlog = nil
ANM_FrameCounter.dlogBypass = nil
ANM_FrameCounter.resources = "ScriptResources/anm_frame_counter/"

local function ANMFC_EnsureRows()
    for i = 1, ANM_FrameCounter.MAX_ROWS do
        if ANM_FrameCounter.rows[i] == nil then
            ANM_FrameCounter.rows[i] = {first = "", last = ""}
        end
    end

    if ANM_FrameCounter.activeRows < 1 then
        ANM_FrameCounter.activeRows = 1
    elseif ANM_FrameCounter.activeRows > ANM_FrameCounter.MAX_ROWS then
        ANM_FrameCounter.activeRows = ANM_FrameCounter.MAX_ROWS
    end
end

function ANM_FrameCounter:LoadPrefs(prefs)
    self.fps = prefs:GetFloat("ANM_FrameCounter.fps", 25)
    if self.fps == nil or self.fps <= 0 then
        self.fps = 25
    end
end

function ANM_FrameCounter:SavePrefs(prefs)
    prefs:SetFloat("ANM_FrameCounter.fps", self.fps or 25)
end

function ANM_FrameCounter:ResetPrefs()
    self.fps = 25
end

-- --------------------------------------------------
-- Helpers
-- --------------------------------------------------

local function ANMFC_NormalizeNumber(value)
    if value == nil then
        return nil
    end

    local text = tostring(value)
    text = text:gsub("%s+", "")
    text = text:gsub(",", ".")

    if text == "" or text == "-" or text == "." or text == "-." then
        return nil
    end

    return tonumber(text)
end

local function ANMFC_FrameNumber(value)
    local number = ANMFC_NormalizeNumber(value)
    if number == nil then
        return nil
    end

    -- Frame numbers are integers. Truncate decimals rather than rounding.
    if number >= 0 then
        return math.floor(number)
    end
    return math.ceil(number)
end

local function ANMFC_FormatSeconds(value)
    if value == nil or value ~= value or value == math.huge then
        return "0"
    end

    local text = string.format("%.3f", value)
    text = text:gsub("0+$", "")
    text = text:gsub("%.$", "")
    if text == "" then
        return "0"
    end
    return text
end

-- --------------------------------------------------
-- Dialog
-- --------------------------------------------------

ANM_FrameCounterDialog = {}

ANM_FrameCounterDialog.MSG_CLEAR        = MOHO.MSG_BASE + 1
ANM_FrameCounterDialog.MSG_FPS          = MOHO.MSG_BASE + 2
ANM_FrameCounterDialog.MSG_FIRST_BASE   = MOHO.MSG_BASE + 100
ANM_FrameCounterDialog.MSG_LAST_BASE    = MOHO.MSG_BASE + 200
ANM_FrameCounterDialog.MSG_ACTION_BASE  = MOHO.MSG_BASE + 300

function ANM_FrameCounterDialog:new(moho, isGuard)
    local d = LM.GUI.SimpleDialog("ANM Frame Counter", ANM_FrameCounterDialog)
    local l = d:GetLayout()

    d.moho = moho
    d.isGuard = isGuard == true
    d.rowWidgets = {}

    -- A tiny second dialog instance is created but never displayed. This is a
    -- known guard against modeless message-handler detachment in Moho 14.
    if d.isGuard then
        l:PushV(LM.GUI.ALIGN_LEFT)
            l:AddChild(LM.GUI.StaticText(""), LM.GUI.ALIGN_LEFT)
        l:Pop()
        return d
    end

    ANMFC_EnsureRows()

    l:PushV(LM.GUI.ALIGN_LEFT)
        l:PushH()
            l:AddPadding(18)
            l:AddChild(LM.GUI.StaticText("First Frame"), LM.GUI.ALIGN_LEFT)
            l:AddPadding(18)
            l:AddChild(LM.GUI.StaticText("Last Frame"), LM.GUI.ALIGN_LEFT)
            l:AddPadding(24)
            l:AddChild(LM.GUI.StaticText("Frames"), LM.GUI.ALIGN_LEFT)
        l:Pop()

        l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

        for i = 1, ANM_FrameCounter.MAX_ROWS do
            l:PushH()
                local widgets = {}

                widgets.number = LM.GUI.DynamicText(tostring(i) .. ".", 16)
                l:AddChild(widgets.number, LM.GUI.ALIGN_RIGHT)

                -- FIELD_TEXT is intentional. Empty FIELD_INT controls have
                -- caused native crashes in some Moho 14.x builds.
                widgets.first = LM.GUI.TextControl(
                    72,
                    "000000",
                    self.MSG_FIRST_BASE + i,
                    LM.GUI.FIELD_TEXT
                )
                widgets.first:SetValue(ANM_FrameCounter.rows[i].first or "")
                widgets.first:SetToolTip("First frame")
                l:AddChild(widgets.first, LM.GUI.ALIGN_LEFT)

                widgets.last = LM.GUI.TextControl(
                    72,
                    "000000",
                    self.MSG_LAST_BASE + i,
                    LM.GUI.FIELD_TEXT
                )
                widgets.last:SetValue(ANM_FrameCounter.rows[i].last or "")
                widgets.last:SetToolTip("Last frame")
                l:AddChild(widgets.last, LM.GUI.ALIGN_LEFT)

                widgets.frames = LM.GUI.DynamicText("", 58)
                l:AddChild(widgets.frames, LM.GUI.ALIGN_RIGHT)

                widgets.delete = LM.GUI.ImageButton(
                    ANM_FrameCounter.resources .. "anmfc_plus",
                    "Add another row",
                    false,
                    self.MSG_ACTION_BASE + i,
                    true
                )
                widgets.actionImage = "plus"
                l:AddChild(widgets.delete, LM.GUI.ALIGN_LEFT)

                d.rowWidgets[i] = widgets
            l:Pop()
        end

        l:AddPadding(4)

        l:PushH()
            d.clearButton = LM.GUI.Button("Clear All", self.MSG_CLEAR)
            d.clearButton:SetToolTip("Delete all frame ranges")
            l:AddChild(d.clearButton, LM.GUI.ALIGN_FILL)
        l:Pop()

        l:AddPadding(4)
        l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)
        l:AddPadding(2)

        l:PushH()
            l:AddChild(LM.GUI.StaticText("Total Frame:"), LM.GUI.ALIGN_LEFT)
            d.totalFrames = LM.GUI.DynamicText("0", 100)
            l:AddChild(d.totalFrames, LM.GUI.ALIGN_RIGHT)
        l:Pop()

        l:PushH()
            l:AddChild(LM.GUI.StaticText("FPS:"), LM.GUI.ALIGN_LEFT)
            d.fps = LM.GUI.TextControl(72, "00.000", self.MSG_FPS, LM.GUI.FIELD_TEXT)
            d.fps:SetValue(tostring(ANM_FrameCounter.fps or 25))
            d.fps:SetToolTip("Frames per second")
            l:AddChild(d.fps, LM.GUI.ALIGN_LEFT)
        l:Pop()

        l:PushH()
            l:AddChild(LM.GUI.StaticText("Duration:"), LM.GUI.ALIGN_LEFT)
            d.duration = LM.GUI.DynamicText("0 sec   0 min 0 sec", 230)
            l:AddChild(d.duration, LM.GUI.ALIGN_RIGHT)
        l:Pop()
    l:Pop()

    d:_RefreshRows()
    d:_Recalculate()
    return d
end

function ANM_FrameCounterDialog:_CaptureState()
    if self.isGuard then
        return
    end

    for i = 1, ANM_FrameCounter.MAX_ROWS do
        local widgets = self.rowWidgets[i]
        if widgets ~= nil then
            ANM_FrameCounter.rows[i].first = widgets.first:Value() or ""
            ANM_FrameCounter.rows[i].last = widgets.last:Value() or ""
        end
    end

    local fps = ANMFC_NormalizeNumber(self.fps:Value())
    if fps ~= nil and fps > 0 then
        ANM_FrameCounter.fps = fps
    end
end

function ANM_FrameCounterDialog:_RowHasValue(index)
    local widgets = self.rowWidgets[index]
    if widgets == nil then
        return false
    end

    local first = tostring(widgets.first:Value() or ""):gsub("%s+", "")
    local last = tostring(widgets.last:Value() or ""):gsub("%s+", "")
    return first ~= "" or last ~= ""
end

function ANM_FrameCounterDialog:_SetRowActionIcon(index, hasValue)
    local widgets = self.rowWidgets[index]
    if widgets == nil or widgets.delete == nil then
        return
    end

    local desired = hasValue and "minus" or "plus"
    if widgets.actionImage == desired then
        return
    end

    local imagePath = ANM_FrameCounter.resources .. (hasValue and "anmfc_minus" or "anmfc_plus")
    -- ReplaceImage was added in Moho 14.4. pcall prevents a GUI error from
    -- taking down the modeless panel if a platform build behaves differently.
    local ok = pcall(function()
        widgets.delete:ReplaceImage(imagePath, false)
    end)

    if ok then
        widgets.actionImage = desired
        widgets.delete:SetToolTip(hasValue and "Delete this row" or "Add another row")
        widgets.delete:Redraw()
    end
end

function ANM_FrameCounterDialog:_RefreshRows()
    if self.isGuard then
        return
    end

    for i = 1, ANM_FrameCounter.MAX_ROWS do
        local enabled = i <= ANM_FrameCounter.activeRows
        local widgets = self.rowWidgets[i]

        widgets.number:Enable(enabled)
        widgets.first:Enable(enabled)
        widgets.last:Enable(enabled)
        widgets.frames:Enable(enabled)
        widgets.delete:Enable(enabled)

        if not enabled then
            widgets.first:SetValue("")
            widgets.last:SetValue("")
            widgets.frames:SetValue("")
            self:_SetRowActionIcon(i, false)
        else
            self:_SetRowActionIcon(i, self:_RowHasValue(i))
        end
    end
end

function ANM_FrameCounterDialog:_Recalculate()
    if self.isGuard then
        return
    end

    local total = 0
    local shouldOpenNextRow = false

    for i = 1, ANM_FrameCounter.MAX_ROWS do
        local widgets = self.rowWidgets[i]
        local count = nil

        if i <= ANM_FrameCounter.activeRows then
            local hasValue = self:_RowHasValue(i)
            self:_SetRowActionIcon(i, hasValue)

            local first = ANMFC_FrameNumber(widgets.first:Value())
            local last = ANMFC_FrameNumber(widgets.last:Value())

            if first ~= nil and last ~= nil then
                count = math.abs(last - first)
                total = total + count
            end

            -- As soon as the final visible row receives a value, reveal one
            -- fresh empty row below it. This keeps a + row available without
            -- needing a separate add button at the bottom.
            if i == ANM_FrameCounter.activeRows and hasValue and i < ANM_FrameCounter.MAX_ROWS then
                shouldOpenNextRow = true
            end
        end

        widgets.frames:SetValue(count ~= nil and tostring(count) or "")
        widgets.frames:Redraw()
    end

    if shouldOpenNextRow then
        ANM_FrameCounter.activeRows = ANM_FrameCounter.activeRows + 1
        self:_ClearWidgetRow(ANM_FrameCounter.activeRows)
        self:_RefreshRows()
    end

    local fps = ANMFC_NormalizeNumber(self.fps:Value())
    if fps == nil or fps <= 0 then
        fps = ANM_FrameCounter.fps or 25
    else
        ANM_FrameCounter.fps = fps
    end

    self.totalFrames:SetValue(tostring(total))
    self.totalFrames:Redraw()

    local seconds = 0
    if fps > 0 then
        seconds = total / fps
    end

    local minutes = math.floor(seconds / 60)
    local remainingSeconds = seconds - (minutes * 60)

    self.duration:SetValue(
        ANMFC_FormatSeconds(seconds) .. " sec   " ..
        tostring(minutes) .. " min " ..
        ANMFC_FormatSeconds(remainingSeconds) .. " sec"
    )
    self.duration:Redraw()
end

function ANM_FrameCounterDialog:_ClearWidgetRow(index)
    local widgets = self.rowWidgets[index]
    if widgets == nil then
        return
    end

    widgets.first:SetValue("")
    widgets.last:SetValue("")
    widgets.frames:SetValue("")

    ANM_FrameCounter.rows[index].first = ""
    ANM_FrameCounter.rows[index].last = ""
    self:_SetRowActionIcon(index, false)
end

function ANM_FrameCounterDialog:_DeleteRow(index)
    self:_CaptureState()

    if ANM_FrameCounter.activeRows <= 1 then
        self:_ClearWidgetRow(1)
        return
    end

    if index < 1 or index > ANM_FrameCounter.activeRows then
        return
    end

    for i = index, ANM_FrameCounter.activeRows - 1 do
        local nextFirst = ANM_FrameCounter.rows[i + 1].first or ""
        local nextLast = ANM_FrameCounter.rows[i + 1].last or ""

        ANM_FrameCounter.rows[i].first = nextFirst
        ANM_FrameCounter.rows[i].last = nextLast
        self.rowWidgets[i].first:SetValue(nextFirst)
        self.rowWidgets[i].last:SetValue(nextLast)
    end

    self:_ClearWidgetRow(ANM_FrameCounter.activeRows)
    ANM_FrameCounter.activeRows = ANM_FrameCounter.activeRows - 1
end

function ANM_FrameCounterDialog:UpdateWidgets()
    -- This keeps totals responsive while the user types, before focus changes.
    if not self.isGuard then
        self:_Recalculate()
    end
end

function ANM_FrameCounterDialog:HandleMessage(msg)
    if self.isGuard then
        return
    end

    if msg == self.MSG_CLEAR then
        for i = 1, ANM_FrameCounter.MAX_ROWS do
            self:_ClearWidgetRow(i)
        end
        ANM_FrameCounter.activeRows = 1
        self:_RefreshRows()
        self:_Recalculate()
        return
    end

    if msg == self.MSG_FPS then
        self:_CaptureState()
        self:_Recalculate()
        return
    end

    if msg > self.MSG_FIRST_BASE and msg <= self.MSG_FIRST_BASE + ANM_FrameCounter.MAX_ROWS then
        self:_CaptureState()
        self:_Recalculate()
        return
    end

    if msg > self.MSG_LAST_BASE and msg <= self.MSG_LAST_BASE + ANM_FrameCounter.MAX_ROWS then
        self:_CaptureState()
        self:_Recalculate()
        return
    end

    if msg > self.MSG_ACTION_BASE and msg <= self.MSG_ACTION_BASE + ANM_FrameCounter.MAX_ROWS then
        local rowIndex = msg - self.MSG_ACTION_BASE

        if self:_RowHasValue(rowIndex) then
            self:_DeleteRow(rowIndex)
        elseif rowIndex <= ANM_FrameCounter.activeRows then
            if ANM_FrameCounter.activeRows < ANM_FrameCounter.MAX_ROWS then
                ANM_FrameCounter.activeRows = ANM_FrameCounter.activeRows + 1
                self:_ClearWidgetRow(ANM_FrameCounter.activeRows)
            else
                LM.Beep()
            end
        end

        self:_RefreshRows()
        self:_Recalculate()
        return
    end
end

local function ANMFC_CloseDialogState(self)
    if self ~= nil and not self.isGuard then
        self:_CaptureState()
    end
    ANM_FrameCounter.dlog = nil
end

function ANM_FrameCounterDialog:OnOK()
    ANMFC_CloseDialogState(self)
end

function ANM_FrameCounterDialog:OnCancel()
    ANMFC_CloseDialogState(self)
end

-- --------------------------------------------------
-- Tool entry point
-- --------------------------------------------------

function ANM_FrameCounter:Run(moho)
    if self.dlog ~= nil then
        LM.Beep()
        return
    end

    ANMFC_EnsureRows()

    self.dlog = ANM_FrameCounterDialog:new(moho, false)

    -- Guard instance: constructed after the real dialog and discarded before
    -- DoModeless. It never contains a table/list widget and is never displayed.
    self.dlogBypass = ANM_FrameCounterDialog:new(moho, true)
    self.dlogBypass = nil

    self.dlog:DoModeless()
end