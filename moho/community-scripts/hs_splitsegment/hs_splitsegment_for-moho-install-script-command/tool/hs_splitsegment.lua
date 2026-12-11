-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_SplitSegment"

-- **************************************************
-- General information about this script
-- **************************************************

HS_SplitSegment = {}


function HS_SplitSegment:Name()
	return "Split Segement"
end

function HS_SplitSegment:Version()
	return "0.10"
end

function HS_SplitSegment:Description()
	return "Split a segment at the mouse click"
end

function HS_SplitSegment:Creator()
	return "Hayasidist"
end

function HS_SplitSegment:UILabel()
	return "Split Segment vers " .. HS_SplitSegment:Version()
end

function HS_SplitSegment:ColorizeIcon()
    return true
end


-- **************************************************
-- Recurring values
-- **************************************************

local thisUUT = "D"



-- **************************************************
-- The guts of this script
-- **************************************************

function HS_SplitSegment:IsEnabled(moho)
	if (moho.layer:LayerType() ~= MOHO.LT_VECTOR) then
		return false
	end
	if (moho.layer:CurrentAction() ~= "") then
		return false -- creating new objects in the middle of an action can lead to unexpected results
	end
	return true
end


function HS_SplitSegment:OnMouseDown(moho, mouseEvent)

--	HS_Test_harness:tracePrint (thisUUT, self:Name(), self:Version(), "mouse down") 	-- identify


	local mesh = moho:Mesh()
	if (mesh == nil) then
		return
	end


	local curveID = -1
	local segID = -1
	curveID, segID = mouseEvent.view:PickEdge(mouseEvent.pt, curveID, segID)
	if (curveID >= 0) then
--		HS_Test_harness:diagnosePrint (thisUUT, "got curve", curveID, segID) -- got it.
		moho.document:PrepUndo(moho.layer)
		moho.document:SetDirty()
		mesh:SelectNone()
		
		local closestPoint = mesh:Curve(curveID):ClosestPointOnSegment(segID, mouseEvent.drawingVec, true, true)

--		HS_Test_harness:diagnosePrint (thisUUT, {"mouse at", mouseEvent.drawingVec}, {"split point at", closestPoint}) 

		mesh:AddPoint(closestPoint, curveID, segID, 0)
	end

    
end

function HS_SplitSegment:OnMouseMoved(moho, mouseEvent)
    
end

function HS_SplitSegment:OnMouseUp(moho, mouseEvent)
 
end