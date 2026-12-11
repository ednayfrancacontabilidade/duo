-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************
ScriptName = "SS_FBFClearCopy"

-- **************************************************
-- General information about this script
-- **************************************************

SS_FBFClearCopy = {}

function SS_FBFClearCopy:Name()
    return 'FBF Clear Copy'
end

function SS_FBFClearCopy:Version()
    return '1.01 #5309'
end

function SS_FBFClearCopy:UILabel()
    return 'Clear Copy FBF Layer'
end

function SS_FBFClearCopy:Creator()
    return 'SimplSam'
end

function SS_FBFClearCopy:Description()
    return 'Clear Copy FBF Layer'
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_FBFClearCopy:IsRelevant(moho)
    return (moho.layer:LayerType() == MOHO.LT_SWITCH)
end

function SS_FBFClearCopy:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_FBFClearCopy:Run(moho)
    local fbfLayer = moho:LayerAsSwitch(moho.layer)
    local newFBFLayer = moho:DuplicateLayer(fbfLayer, true)
    for i = 0, newFBFLayer:CountLayers() - 1 do
        local subLayer = newFBFLayer:Layer(i)
        newFBFLayer.fAlpha:SetValue(0, 1)
        if (subLayer:LayerType() == MOHO.LT_VECTOR) then
            -- subLayer:BreakLayerReference()
            moho:LayerAsVector(subLayer):Mesh():Clear()
        end
    end
end
