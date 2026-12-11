-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_CreateReference"

-- **************************************************
-- General information about this script
-- **************************************************

SS_CreateReference = {}

function SS_CreateReference:Name()
    return 'Create Reference Layer'
end

function SS_CreateReference:Version()
    return '1.00 #5501'
end

function SS_CreateReference:UILabel()
    return 'Create Reference Layer'
end

function SS_CreateReference:Creator()
    return 'SimplSam'
end

function SS_CreateReference:Description()
    return 'Create Reference Layer with custom settings'
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_CreateReference:IsRelevant(moho)
    return true
end

function SS_CreateReference:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_CreateReference:Run(moho)
    moho.document:PrepUndo(nil)
    local thisLayer = moho.layer
    local refLayer  = moho:DuplicateLayer(thisLayer, true)
    refLayer:SetName("REF " .. thisLayer:Name())
    refLayer:SetIgnoredByLayerPicker(true)
    refLayer:SetLabelColor(01)
    moho:UpdateUI()
end
