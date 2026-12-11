-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_PointsUnbound"

-- **************************************************
-- General information about this script
-- **************************************************

SS_PointsUnbound = {}

function SS_PointsUnbound:Name()
    return 'Select UnBinded Vector Points'
end

function SS_PointsUnbound:Version()
    return '1.0 #5411'
end

function SS_PointsUnbound:UILabel()
    return 'Select UnBinded Vector Points'
end

function SS_PointsUnbound:Creator()
    return 'SimplSam'
end

function SS_PointsUnbound:Description()
    return 'Select UnBinded Vector Points'
end

function SS_PointsUnbound:ColorizeIcon()
    return false
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_PointsUnbound:IsRelevant(moho)
    return (moho.layer:LayerType() == MOHO.LT_VECTOR)
end

function SS_PointsUnbound:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_PointsUnbound:Run(moho)
    -- moho.document:PrepUndo(moho.layer, true)
    local mesh = moho:Mesh()
    if (mesh) then
        mesh:SelectNone()
        for i = 0, mesh:CountPoints() - 1 do
            local pt = mesh:Point(i)
            pt.fSelected = (pt.fParent < 0)
        end
        MOHO:Redraw()
    end
end
