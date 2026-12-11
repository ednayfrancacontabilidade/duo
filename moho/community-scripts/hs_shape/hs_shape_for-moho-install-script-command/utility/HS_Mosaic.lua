
-- **************************************************
-- ******************************************************************************************************************************************* 
-- MOSAIC
-- **************************************************
HS_ShapeMosaic = {}


function HS_ShapeMosaic:Name()
	return "Mosaic"
end


function HS_ShapeMosaic:Version()
	return "vers 1.00"
end

function HS_ShapeMosaic:Description()
	return "Plug in for HS_Shape to draw multiple shapes in a grid."
end


function HS_ShapeMosaic:Shape()
-- 	return: One word Tag; tooltip; icon file name
	return "Mosaic", "Mosaic (one colour). Shift: height=width. Alt: draw from centre", "hs_mosaic"
end

local thisUUT = "C"

--[[
function HS_ShapeMosaic:Identify()

	local t =
		{ident="Mosaic",
		tip="Mosaicboard (one colour PROTOTYPE). Shift: height=width. Alt: draw from centre",
		icon="hs_Mosaic",	
		self=HS_ShapeMosaic,					
		gKey="HS_ShapeMosaic"}

	return t
end
]]

function HS_ShapeMosaic:About()

	return [==[

This tool creates a Mosaic of the chosen number of rows and columns. This is different from Grid as each cell is a separate path (curve) - points are not shared.
Two data entry fields are enabled:  these are the number of rows and columns. Both are constrained to be between 1 and 24 inclusive.

The grid is created on mouse down, but the shapes have stroke / fill applied on mouse up.

]==]

end


local startVec = LM.Vector2:new_local()
local endVec = LM.Vector2:new_local()
local delta = LM.Vector2:new_local()

local startPt 
local points = 4



--[[
local doOneFill = 0
local doSepShapes = 1
local ctQuadOpts = 2

HS_ShapeMosaic.Opt = doOneFill 	-- options for grid
]]


HS_ShapeMosaic.Wide = 6 	-- Columns in a Mosaic grid
HS_ShapeMosaic.Deep = 6		-- Rows

local gridMax = 24

function HS_ShapeMosaic:LoadPrefs(prefs)
--	self.Opt = prefs:GetInt("HS_ShapeMosaic.Opt", 0)
	self.Deep = prefs:GetInt("HS_ShapeMosaic.Deep", 6)
	self.Wide = prefs:GetInt("HS_ShapeMosaic.Wide", 6)
end


function HS_ShapeMosaic:SavePrefs(prefs)
	prefs:SetInt("HS_ShapeMosaic.Deep", self.Deep)
	prefs:SetInt("HS_ShapeMosaic.Wide", self.Wide)
--	prefs:SetInt("HS_ShapeMosaic.Opt", self.Opt)
end


function HS_ShapeMosaic:ResetPrefs()
--	self.Opt = 0
	self.Deep = 6
	self.Wide = 6
end


function HS_ShapeMosaic:Labels ()
	HS_Shape:SetInt1 ("Rows", HS_ShapeMosaic.Deep) 
	HS_Shape:SetInt2 ("Columns", HS_ShapeMosaic.Wide)

--[[
	local buttText
	if HS_ShapeMosaic.Opt == doOneFill then
		buttText = "One Shape"
	elseif HS_ShapeMosaic.Opt == doSepShapes then
		buttText = "Cell Shapes"
	end
	HS_Shape:SetButton (buttText)
]]
end


function HS_ShapeMosaic:BigN (moho, view, value)
	self.Deep = LM.Clamp(value, 1, gridMax)
	return self.Deep
end

function HS_ShapeMosaic:LittleN (moho, view, value)
	self.Wide = LM.Clamp(value, 1, gridMax)
	return self.Wide
end

--[[
function HS_ShapeMosaic:Button (moho, view, value)
	self.Opt = math.fmod(self.Opt + value + ctQuadOpts, ctQuadOpts)
end
]]

-- ======================================

function HS_ShapeMosaic:OnMouseDown (moho, mouseEvent, mesh, drawingFrame)
	startPt = mesh:CountPoints()

	startVec = HS_Shape:DrawingPos (moho, mouseEvent)

	local i, j, k, m

	for i = 1, self.Deep do
		for j = 1, self.Wide do
			m = HS_Shape:MakeLoop (moho, startVec, drawingFrame, points, MOHO.PEAKED, false)
			mesh:SelectNone()

			local p = {}
			for k = 1, points do
				p[k] = m + k-1
			end
			HS_Shape:StorePoints (p)
		end
	end

	return self.Wide*self.Deep*points
end



function HS_ShapeMosaic:OnMouseMoved (moho, mouseEvent, mesh, drawingFrame, drawnPoints)

	startVec, endVec = HS_Shape:DrawingBounds (moho, mouseEvent)

	delta.x = (endVec.x - startVec.x) / self.Wide
	delta.y = (endVec.y - startVec.y) / self.Deep
	local offX = {delta.x, 0, 0, delta.x}
	local offY = {0, 0, delta.y, delta.y}

	local pt

	for i = 1, self.Deep do
		for j = 1, self.Wide do
--			HS_Test_harness:diagnosePrint (thisUUT, "x,y", j, i)
			for k = 1, points do
				pt = mesh:Point(startPt + ((i-1)*points*self.Wide) + ((j-1)*points) + k-1)
				pt.fPos.x = startVec.x + (delta.x * (j-1)) + offX[k]
				pt.fPos.y = startVec.y + (delta.y * (i-1)) + offY[k]
			end
		end
	end

end



