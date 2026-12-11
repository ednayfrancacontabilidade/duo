-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SS_ShapeShiftUp"

-- **************************************************
-- Move selected Shapes up under highest selected Shape
-- **************************************************

SS_ShapeShiftUp = {}

function SS_ShapeShiftUp:Name()
    return 'Shift Shapes Up'
end

function SS_ShapeShiftUp:Version()
    return '1.01 #5501.03'
end

function SS_ShapeShiftUp:UILabel()
    return 'Shift Shapes Up'
end

function SS_ShapeShiftUp:Creator()
    return 'SimplSam'
end

function SS_ShapeShiftUp:Description()
    return 'Shift Shapes Up'
end

function SS_ShapeShiftUp:ColorizeIcon()
    return false
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_ShapeShiftUp:IsRelevant(moho)
    return moho:Mesh() ~= nil
end

function SS_ShapeShiftUp:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_ShapeShiftUp:Run(moho)
    local function printf(...)
        -- print("[SS-ShapeShiftUp]", string.format(...))
    end

    local mesh = moho:Mesh()
    if mesh then
        local selectedShape
        local selectedShapeID = -1

        if moho:CountSelectedShapes(true) > 1 then
            moho.document:SetDirty()
            moho.document:PrepUndo(moho.layer, true)

            -- Get last (top) selected Shape
            for shapeID = moho:CountShapes() - 1, 0, -1 do
                selectedShape = mesh:Shape(shapeID)
                if (selectedShape.fSelected) then
                    selectedShapeID = shapeID
                    break
                end
            end

            -- Move selected Shapes up under the highest selected Shape --- keeping order
            for shapeID = selectedShapeID - 1, 0, -1 do
                local shape = mesh:Shape(shapeID)
                if (shape.fSelected) then
                    if (shapeID ~= selectedShapeID - 1) then -- already there?
                        printf("Moving Shape: %s (%d) up under: %s (%d)", shape:Name(), shapeID, mesh:Shape(selectedShapeID):Name(), selectedShapeID)
                        mesh:PlaceShapeBehind(shapeID, selectedShapeID)
                    else
                        printf("Not moving Shape: %s (%d) up under: %s (%d)", shape:Name(), shapeID, mesh:Shape(selectedShapeID):Name(), selectedShapeID)
                    end
                    selectedShapeID = selectedShapeID - 1
                end
            end

            moho:UpdateUI()
            MOHO.Redraw()
        else
            printf("Select more than one Shape. Got #%d", moho:CountSelectedShapes())
        end
    end
end
