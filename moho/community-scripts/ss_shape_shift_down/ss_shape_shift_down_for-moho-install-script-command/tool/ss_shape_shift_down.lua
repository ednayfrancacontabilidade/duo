-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_ShapeShiftDown"

-- **************************************************
-- Move selected Shapes down over lowest selected Shape
-- **************************************************

SS_ShapeShiftDown = {}

function SS_ShapeShiftDown:Name()
    return 'Shift Shapes Down'
end

function SS_ShapeShiftDown:Version()
    return '1.01 #5501.03'
end

function SS_ShapeShiftDown:UILabel()
    return 'Shift Shapes Down'
end

function SS_ShapeShiftDown:Creator()
    return 'SimplSam'
end

function SS_ShapeShiftDown:Description()
    return 'Shift Shapes Down'
end

function SS_ShapeShiftDown:ColorizeIcon()
    return false
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_ShapeShiftDown:IsRelevant(moho)
    return moho:Mesh() ~= nil
end

function SS_ShapeShiftDown:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_ShapeShiftDown:Run(moho)
    local function printf(...)
        -- print("[SS-ShapeShiftDown]", string.format(...))
    end

    local mesh = moho:Mesh()
    if mesh then
        local selectedShape   = moho:SelectedShape() -- First (bottom) selected Shape
        local selectedShapeID = mesh:ShapeID(selectedShape)

        if moho:CountSelectedShapes() > 1 then
            moho.document:SetDirty()
            moho.document:PrepUndo(moho.layer, true)

            -- Move selected Shapes down over the lowest selected Shape --- keeping order
            for shapeID = selectedShapeID + 1, moho:CountShapes() - 1 do
                local shape = mesh:Shape(shapeID)
                if (shape.fSelected) then
                    if (shapeID ~= selectedShapeID + 1) then -- already there?
                        printf("Moving Shape: %s (%d) down over: %s (%d)", shape:Name(), shapeID, mesh:Shape(selectedShapeID):Name(), selectedShapeID)
                        mesh:PlaceShapeBehind(shapeID, selectedShapeID + 1)
                    else
                        printf("Not moving Shape: %s (%d) down over: %s (%d)", shape:Name(), shapeID, mesh:Shape(selectedShapeID):Name(), selectedShapeID)
                    end
                    selectedShapeID = selectedShapeID + 1
                end
            end

            moho:UpdateUI()
            MOHO.Redraw()
        else
            printf("Select more than one Shape. Got #%d", moho:CountSelectedShapes())
        end
    end
end
