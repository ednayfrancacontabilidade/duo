-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_TopLayersToPngs"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_TopLayersToPngs = {}

function SZ_TopLayersToPngs:Name()
    return self:Localize('UILabel')
end

function SZ_TopLayersToPngs:Version()
    return '1.1'
end

function SZ_TopLayersToPngs:UILabel()
    return self:Localize('UILabel')
end

function SZ_TopLayersToPngs:Creator()
    return 'Stan'
end

function SZ_TopLayersToPngs:Description()
    return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_TopLayersToPngs:IsRelevant(moho)
    return true
end

function SZ_TopLayersToPngs:IsEnabled(moho)
    return true
end

-- **************************************************
-- Recurring Values
-- **************************************************

SZ_TopLayersToPngs.selectedLayersOnly = false

-- **************************************************
-- Prefs
-- **************************************************

function SZ_TopLayersToPngs:LoadPrefs(prefs)
    self.selectedLayersOnly = prefs:GetBool("SZ_TopLayersToPngs.selectedLayersOnly", false)
end

function SZ_TopLayersToPngs:SavePrefs(prefs)
    prefs:SetBool("SZ_TopLayersToPngs.selectedLayersOnly", self.selectedLayersOnly)
end

function SZ_TopLayersToPngs:ResetPrefs()
    self.selectedLayersOnly = false
end

-- **************************************************
-- SZ_TopLayersToPngsDialog
-- **************************************************

local SZ_TopLayersToPngsDialog = {}

function SZ_TopLayersToPngsDialog:new()
    local d = LM.GUI.SimpleDialog(SZ_TopLayersToPngs:Localize('UILabel'), SZ_TopLayersToPngsDialog)
    local l = d:GetLayout()

    d.text1 = LM.GUI.DynamicText(SZ_TopLayersToPngs:Localize('text1'), 0)
    l:AddChild(d.text1, LM.GUI.ALIGN_LEFT, 0)

    d.text2 = LM.GUI.DynamicText(SZ_TopLayersToPngs:Localize('text2'), 0)
    l:AddChild(d.text2, LM.GUI.ALIGN_LEFT, 0)

    d.selectedLayersOnlyCheckbox = LM.GUI.CheckBox(SZ_TopLayersToPngs:Localize('Selected Layers Only'), 0)
    l:AddChild(d.selectedLayersOnlyCheckbox, LM.GUI.ALIGN_LEFT, 0)
    return d
end

function SZ_TopLayersToPngsDialog:UpdateWidgets(moho)
    self.selectedLayersOnlyCheckbox:SetValue(SZ_TopLayersToPngs.selectedLayersOnly)
end

function SZ_TopLayersToPngsDialog:OnOK(moho)
    SZ_TopLayersToPngs.selectedLayersOnly = self.selectedLayersOnlyCheckbox:Value()
end



-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_TopLayersToPngs:Run(moho)
    local dlog = SZ_TopLayersToPngsDialog:new(moho)
    if (dlog:DoModal() == LM.GUI.MSG_CANCEL) then return end

    local selectedLayersOnly = self.selectedLayersOnly
    local layers = {}
    if selectedLayersOnly then
        local selectedLayerCount = moho.document:CountSelectedLayers()
        for i = selectedLayerCount - 1, 0, -1 do
            table.insert(layers, moho.document:GetSelectedLayer(i))
        end
    else
        for i = moho.document:CountLayers() - 1, 0, -1 do
            table.insert(layers, moho.document:Layer(i))
        end
    end
    
    local folder = LM.GUI.SaveFile(SZ_TopLayersToPngs:Localize('saveFile'))
    
    if (folder == "") then return end
    
    if not os.execute('mkdir "' .. folder .. '"') then return end
    
    local originalVisibility
    if selectedLayersOnly then
        originalVisibility = self:SaveLayerTreeVisibility(moho)
    end

    local length = string.len(tostring(#layers))
    for i, layer in ipairs(layers) do
        if selectedLayersOnly then
            self:SetAllLayerTreesVisible(moho, false)
            self:SetSelectedLayerTreeVisible(layer)
        else
            -- turn off all top-level layers:
            self:SetAllLayersVisible(moho, false)
            -- turn on current layer:
            layer:SetVisible(true)
        end
        local layerName = layer:Name()
        local ordinal = i
        moho:FileRender(folder .. '\\' .. string.format('%0'..length..'d - %s.png', ordinal, layerName))
    end
    if selectedLayersOnly then
        self:RestoreLayerTreeVisibility(originalVisibility)
    else
        -- turn on all top-level layers:
        self:SetAllLayersVisible(moho, true)
    end
end

function SZ_TopLayersToPngs:SetAllLayersVisible(moho, b)
    for n = 0, moho.document:CountLayers()-1 do
        local layer = moho.document:Layer(n)
        layer:SetVisible(b)
    end
end

function SZ_TopLayersToPngs:SaveLayerTreeVisibility(moho)
    local visibility = {}
    for i = 0, moho.document:CountLayers() - 1 do
        self:SaveLayerVisibility(moho.document:Layer(i), visibility)
    end
    return visibility
end

function SZ_TopLayersToPngs:SaveLayerVisibility(layer, visibility)
    visibility[layer] = layer.fVisibility.value
    if layer:IsGroupType() then
        for i = 0, layer:CountLayers() - 1 do
            self:SaveLayerVisibility(layer:Layer(i), visibility)
        end
    end
end

function SZ_TopLayersToPngs:RestoreLayerTreeVisibility(visibility)
    for layer, visible in pairs(visibility) do
        layer:SetVisible(visible)
    end
end

function SZ_TopLayersToPngs:SetAllLayerTreesVisible(moho, visible)
    for i = 0, moho.document:CountLayers() - 1 do
        self:SetLayerTreeVisible(moho.document:Layer(i), visible)
    end
end

function SZ_TopLayersToPngs:SetLayerTreeVisible(layer, visible)
    layer:SetVisible(visible)
    if layer:IsGroupType() then
        for i = 0, layer:CountLayers() - 1 do
            self:SetLayerTreeVisible(layer:Layer(i), visible)
        end
    end
end

function SZ_TopLayersToPngs:SetSelectedLayerTreeVisible(layer)
    self:SetLayerTreeVisible(layer, true)
    local parent = layer:Parent()
    while parent do
        parent:SetVisible(true)
        parent = parent:Parent()
    end
end

-- **************************************************
-- Localization
-- **************************************************

function SZ_TopLayersToPngs:Localize(text)
    local phrase = {}

    phrase['Description'] = 'Export top-level layers as separate PNG files'
    phrase['UILabel'] = 'Export Top Layers to PNGs'
    
    phrase['saveFile'] = 'Select where to save files'

    phrase['text1'] = 'This will render the top-level layers or selected layers as separate PNG files.'
    phrase['text2'] = 'Click OK to continue'
    phrase['Selected Layers Only'] = 'Selected Layers Only'

    local fileWord = MOHO.Localize("/Menus/File/File=File")
    if fileWord == "Файл" then
        phrase['Description'] = 'Экспортирует верхние слои проекта в виде отдельных PNG'
        phrase['UILabel'] = 'Экспорт верхних слоев в PNG'
        
        phrase['saveFile'] = 'Укажите папку для сохранения'

        phrase['text1'] = 'Верхние или выделенные слои проекта будут экспортированы в виде PNG файлов.'
        phrase['text2'] = 'Нажмите OK чтобы продолжить.'
        phrase['Selected Layers Only'] = 'Только выделенные слои'
    end

    return phrase[text]
end