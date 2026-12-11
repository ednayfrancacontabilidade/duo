-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************
ScriptName = "SS_Solo"

-- **************************************************
-- General information about this script
--
--   Allows the isolation of Bones, Shapes and Points
-- **************************************************

SS_Solo = {}

function SS_Solo:Name()
    return "SS Solo"
end

function SS_Solo:Version()
    return "1.0 #5603"
end

function SS_Solo:Description()
    return "Toggle the isolation of selected Bones, Shapes and Points"
end

function SS_Solo:Creator()
    return "Sam Cogheil (SimplSam)"
end

function SS_Solo:UILabel()
    return "Solo/Toggle Bone, Shape and Point isolation"
end

function SS_Solo:ColorizeIcon()
    return false
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_Solo:IsRelevant(moho)
    return true
end

function SS_Solo:IsEnabled(moho)
    local thisLayer = moho.drawingLayer
    return thisLayer:IsBoneType() or (thisLayer:LayerType() == MOHO.LT_VECTOR)
end

-- **************************************************
-- The guts of this script
-- **************************************************

local function printf(...)
    print("SS Solo:", string.format(...))
end

function SS_Solo:Run(moho)
    moho = moho ---@type MOHO.ScriptInterface
    local thisLayer = moho.drawingLayer
    local layerType = thisLayer:LayerType()

    local function CountVisibleShapes(_mesh)
        local count = 0
        if _mesh then
            for i = 0, _mesh:CountShapes() - 1 do
                local shape = _mesh:Shape(i)
                if not shape.fHidden then
                    count = count + 1
                end
            end
        end
        return count
    end

    local function SetDirty()
        moho.document:PrepUndo(thisLayer, true)
        moho.document:SetDirty()
    end

    if thisLayer:IsBoneType() then
        local boneLayer = moho:LayerAsBone(thisLayer)
        local skel = boneLayer and boneLayer:Skeleton()
        local boneCount = skel and skel:CountBones() or -1
        local selBoneCount = skel and moho:CountSelectedBones() or -1
        -- printf("Bone Layer has %d bones, %d selected", boneCount, selBoneCount)
        if (boneCount > 0) then
            SetDirty()
            local hide = (selBoneCount > 0) and (selBoneCount ~= skel:CountVisibleBones())
            for i = 0, skel:CountBones() - 1 do
                local bone = skel:Bone(i)
                if not bone.fSelected then
                    bone.fHidden = hide
                end
            end
            moho:UpdateUI()
        end

    elseif layerType == MOHO.LT_VECTOR then
        local vecLayer = moho:LayerAsVector(thisLayer)
        local mesh = vecLayer and vecLayer:Mesh()
        if mesh then
            local currentTool = moho:CurrentTool()
            if currentTool == "LM_SelectShape" then
                local shapeCount = moho:CountShapes()
                local selShapeCount = moho:CountSelectedShapes()
                -- printf("Vector Layer has %d shapes, %d selected", shapeCount, selShapeCount)
                if (shapeCount > 0) then
                    SetDirty()
                    local hide = (selShapeCount > 0) and (selShapeCount ~= CountVisibleShapes(mesh))
                    for i = 0, mesh:CountShapes() - 1 do
                        local shape = mesh:Shape(i)
                        if (not shape.fSelected) then
                            shape.fHidden = hide
                        end
                    end
                    moho:UpdateUI()
                end

            else
                local pointCount = moho:CountPoints()
                local selPointCount = moho:CountSelectedPoints()
                -- printf("Vector Layer has %d points, %d selected", pointCount, selPointCount)
                if (pointCount > 0) then
                    SetDirty()
                    local hide = (selPointCount > 0) and (selPointCount ~= mesh:CountVisiblePoints())
                    for i = 0, mesh:CountPoints() - 1 do
                        local pt = mesh:Point(i)
                        if (not pt.fSelected) then
                            pt.fHidden = hide
                        end
                    end
                    moho:UpdateUI()
                end
            end
        end
    end
end