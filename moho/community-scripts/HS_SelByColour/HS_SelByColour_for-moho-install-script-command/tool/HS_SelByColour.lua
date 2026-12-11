-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_SelByColour"

-- **************************************************
-- General information about this script
-- **************************************************

HS_SelByColour = {}

local thisUUT = "C"


function HS_SelByColour:Test()
--	return true
	return false
end


function HS_SelByColour:Name()
	return "Select by colour"
end

function HS_SelByColour:Version()
	return "0.15"
end


function HS_SelByColour:UILabel()
	return "Select Shapes by Colour"
end

function HS_SelByColour:Creator()
	return "hayasidist"
end

function HS_SelByColour:Description()
	return "Select Shapes by Colour. Version " .. HS_SelByColour:Version()
end

function HS_SelByColour:ColorizeIcon()
	return true
end
	

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function HS_SelByColour:IsRelevant(moho)
	local mesh = moho:DrawingMesh()
	if (mesh == nil) then
		return false
	end
	return true
end

function HS_SelByColour:IsEnabled(moho)
	return (moho:CountShapes() > 0)
end


-->> Live run **** vvv
local HS_Test_harness = {}
HS_Test_harness.tracePrint = function () end
HS_Test_harness.diagnosePrint = function () end
HS_Test_harness.ifDiagnosePrint = function () end
HS_Test_harness.diagnoseModifierKeys = function () end
--<< ***** ^^^^^^
--[[]]



-- **************************************************
-- Recurring Values
-- **************************************************



-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

--[[
function HS_SelByColour:OnMouseDown(moho, mouseEvent)

end

function HS_SelByColour:OnMouseMoved(moho, mouseEvent)

end

function HS_SelByColour:OnMouseUp(moho, mouseEvent)

end
]]



function HS_SelByColour:Run(moho, view)


	local i, s, q

	HS_Test_harness:tracePrint (thisUUT, self:Name(), self:Version())
	

--	moho.document:PrepUndo(moho.layer)
--	moho.document:SetDirty()
	
	local mesh = moho:DrawingMesh()
	local when = moho.frame
	local shape

	local colour



--
-- >>>>>> MAINLINE RUN Starts here...
--

--
-- ** 	Scan the shapes ...
--
	local ct = mesh:CountShapes()
	HS_Test_harness:tracePrint (thisUUT, "mesh has", ct, "shapes") -- shape 0 is at the bottom; shape (ct-1) is at the top

	local style = moho:CurrentEditStyle()

	if not style then
		return false
	end


	local fillColour = LM.rgb_color:new_local()
	local strokeColour = LM.rgb_color:new_local()

	fillColour = style.fFillCol.value
	strokeColour = style.fLineCol.value


	HS_Test_harness:diagnosePrint (thisUUT, "style fill colour is", fillColour.r, fillColour.g, fillColour.b, fillColour.a)
	HS_Test_harness:diagnosePrint (thisUUT, "style line colour is", strokeColour.r, strokeColour.g, strokeColour.b, strokeColour.a)

	local fillMatch, lineMatch

	for i = 0, ct-1 do
		shape = mesh:Shape(i)

		if shape.fHasFill then
			colour = shape.fMyStyle.fFillCol.value
			HS_Test_harness:diagnosePrint (thisUUT, "fill colour is", colour.r, colour.g, colour.b, colour.a)
			fillMatch = LM.ColorOps:SameColor(shape.fMyStyle.fFillCol.value, style.fFillCol.value)
		else
			fillMatch = true
		end

		if shape.fHasOutline then
			colour = shape.fMyStyle.fLineCol.value
			HS_Test_harness:diagnosePrint (thisUUT, "line colour is", colour.r, colour.g, colour.b, colour.a)

			lineMatch = LM.ColorOps:SameColor(shape.fMyStyle.fLineCol.value, style.fLineCol.value)
		else
			lineMatch = true
		end

		if shape.fHasFill or shape.fHasOutline then
			shape.fSelected = (fillMatch and lineMatch)
		end

	end

end



