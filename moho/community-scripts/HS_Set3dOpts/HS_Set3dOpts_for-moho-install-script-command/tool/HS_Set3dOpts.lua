-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_Set3dOpts"

-- **************************************************
-- General information about this script
-- **************************************************

HS_Set3dOpts = {}

function HS_Set3dOpts:Name()
	return "Set 3d Options"
end

function HS_Set3dOpts:Version()
	return "1.00"
end


function HS_Set3dOpts:Description()
	return "Manage 3d options"
end


function HS_Set3dOpts:Creator()
	return "Hayasidist"
end

function HS_Set3dOpts:UILabel()
	return self:Name() .. " version " .. self:Version()
end


function HS_Set3dOpts:ColorizeIcon()
	return true
end


-- **************************************************
-- Recurring values and prefs
-- **************************************************

local thisUUT = "B"
local thisUUTsub = "F"

-->> Live run **** vvv
local HS_Test_harness = {}
HS_Test_harness.tracePrint = function () end
HS_Test_harness.diagnosePrint = function () end
HS_Test_harness.diagnoseModifierKeys = function () end
--<< ***** ^^^^^^
--[[]]


function HS_Set3dOpts:LoadPrefs(prefs)
	HS_Set3dOpts.SilhouetteEdges = prefs:GetBool("HS_Set3dOpts.SilhouetteEdges", true)
	HS_Set3dOpts.MaterialEdges = prefs:GetBool("HS_Set3dOpts.MaterialEdges", true)
	HS_Set3dOpts.CreaseEdges = prefs:GetBool("HS_Set3dOpts.CreaseEdges", true)
	HS_Set3dOpts.CreaseAngle = prefs:GetFloat("HS_Set3dOpts.CreaseAngle", math.rad(30))
	HS_Set3dOpts.EdgeExtension = prefs:GetFloat("HS_Set3dOpts.EdgeExtension", 0) -- a percentage - range 0 to 100
	HS_Set3dOpts.ShadingMode = prefs:GetInt("HS_Set3dOpts.ShadingMode", MOHO.SHADING_TOON)
	HS_Set3dOpts.ShadingColor = prefs:GetString("HS_Set3dOpts.ShadingColor", "404040FF")
	HS_Set3dOpts.ShadingDensity = prefs:GetInt("HS_Set3dOpts.ShadingDensity", 50)
	HS_Set3dOpts.ResetZ = prefs:GetBool("HS_Set3dOpts.ResetZ", false)

	HS_Set3dOpts.BackfaceRemoval = prefs:GetBool("HS_Set3dOpts.BackfaceRemoval", true)

	HS_Set3dOpts.V3DMode = prefs:GetInt("HS_Set3dOpts.V3DMode", MOHO.VECTOR3D_NONE)

end

function HS_Set3dOpts:SavePrefs(prefs)

	 prefs:SetBool("HS_Set3dOpts.SilhouetteEdges", HS_Set3dOpts.SilhouetteEdges)
	 prefs:SetBool("HS_Set3dOpts.MaterialEdges", HS_Set3dOpts.MaterialEdges)
	 prefs:SetBool("HS_Set3dOpts.CreaseEdges", HS_Set3dOpts.CreaseEdges)
	 prefs:SetFloat("HS_Set3dOpts.CreaseAngle", HS_Set3dOpts.CreaseAngle)
	 prefs:SetFloat("HS_Set3dOpts.EdgeExtension", HS_Set3dOpts.EdgeExtension)
	 prefs:SetInt("HS_Set3dOpts.ShadingMode", HS_Set3dOpts.ShadingMode)
	 prefs:SetString("HS_Set3dOpts.ShadingColor", HS_Set3dOpts.ShadingColor)
	 prefs:SetInt("HS_Set3dOpts.ShadingDensity", HS_Set3dOpts.ShadingDensity)
	 prefs:SetBool("HS_Set3dOpts.ResetZ", HS_Set3dOpts.ResetZ)

	 prefs:SetBool("HS_Set3dOpts.BackfaceRemoval", HS_Set3dOpts.BackfaceRemoval)

	 prefs:SetInt("HS_Set3dOpts.V3DMode", HS_Set3dOpts.V3DMode)

end

function HS_Set3dOpts:ResetPrefs()
	HS_Set3dOpts.SilhouetteEdges =  true
	HS_Set3dOpts.MaterialEdges = true
	HS_Set3dOpts.CreaseEdges = true
	HS_Set3dOpts.CreaseAngle = math.rad(30)
	HS_Set3dOpts.EdgeExtension = 0
	HS_Set3dOpts.ShadingMode = MOHO.SHADING_TOON
	HS_Set3dOpts.ShadingColor = "404040FF"
	HS_Set3dOpts.ShadingDensity = 50
	HS_Set3dOpts.ResetZ = false

	HS_Set3dOpts.BackfaceRemoval = true

	HS_Set3dOpts.V3DMode = MOHO.VECTOR3D_NONE

end


-- **************************************************
-- Enabled / Relevant
-- **************************************************

function HS_Set3dOpts:IsEnabled(moho)
	local layer = moho.layer
	local got3dOpts = false

	if layer:LayerType() == MOHO.LT_3D then 
--		layer = moho:LayerAs3D(layer)
		got3dOpts = true
	elseif layer:LayerType() == MOHO.LT_VECTOR then
		layer = moho:LayerAsVector(layer)
		if layer.f3DMode ~= MOHO.VECTOR3D_NONE then
			got3dOpts = true
		end
	end
	return got3dOpts
end

function HS_Set3dOpts:IsRelevant(moho)
	local layerT = moho.layer:LayerType()
	return ((layerT == MOHO.LT_3D) or (layerT == MOHO.LT_VECTOR))
end


-- **************************************************
--	utility subroutines
-- **************************************************


	local function toHex (col)
		local r,g,b,a = col.r, col.g, col.b, col.a 
		local R, G, B, A = string.format("%02X", r), string.format("%02X", g), string.format("%02X", b), string.format("%02X", a)
		local S = R .. G .. B .. A

		HS_Test_harness:diagnosePrint (thisUUTsub, "to hex", r,g,b,a, S)
		return S
	end

	local function fmHex (S)
		R, G, B, A = S:sub(1,2), S:sub(3,4), S:sub(5,6), S:sub(7,8) 
		r,g,b,a = tonumber (R, 16), tonumber (G, 16), tonumber (B, 16), tonumber (A, 16)

		HS_Test_harness:diagnosePrint (thisUUTsub, "from hex", r,g,b,a, S)
		return r,g,b,a
	end



-- **************************************************
-- The guts of this script
-- **************************************************

function HS_Set3dOpts:Run(moho)

	HS_Test_harness:tracePrint (thisUUT, "Run", self:Name(), self:Version())

	local i, j, k, l, m, n, p, w

	local V3dmode = {}
	V3dmode[MOHO.VECTOR3D_NONE] = "none"
	V3dmode[MOHO.VECTOR3D_EXTRUDE] = "extrude"
	V3dmode[MOHO.VECTOR3D_LATHE] = "lathe"
	V3dmode[MOHO.VECTOR3D_INFLATE] = "inflate"

local MOHO_SHADING_SMOOTH = 3 -- temp
	local smode = {}
	smode[MOHO.SHADING_NONE] = "none"
	smode[MOHO.SHADING_TOON] = "toon"
	smode[MOHO.SHADING_HATCHED] = "hatched"
	smode[MOHO_SHADING_SMOOTH] = "smooth"
	smode[MOHO.SHADING_EXTRUDED_EDGE] = "extruded"



	local layer = moho.layer
	local opts = nil

	if layer:LayerType() == MOHO.LT_3D then 
		layer = moho:LayerAs3D(layer)
		opts = layer.f3DOptions
		HS_Test_harness:tracePrint (thisUUT, "Got a 3d layer")
	elseif layer:LayerType() == MOHO.LT_VECTOR then
		layer = moho:LayerAsVector(layer)
		HS_Test_harness:tracePrint (thisUUT, "Got a vector layer -- its 3d option:", V3dmode[layer.f3DMode])
		if layer.f3DMode ~= MOHO.VECTOR3D_NONE then
			opts = layer.f3DOptions
		end
	end


	if not opts then
		HS_Test_harness:tracePrint (thisUUT, "No 3d options")
		return
	end


	HS_Test_harness:diagnosePrint (thisUUT, "Backface removal", opts.fBackfaceRemoval)
	HS_Test_harness:diagnosePrint (thisUUT, "Crease edges", opts.fCreaseEdges, "Threshold", opts.fCreaseAngle)
	HS_Test_harness:diagnosePrint (thisUUT, "Extension", opts.fEdgeExtension, "Material", opts.fMaterialEdges, "Silhoutte edges", opts.fSilhouetteEdges)
	HS_Test_harness:diagnosePrint (thisUUT, "reset z", opts.fResetZ)
	HS_Test_harness:diagnosePrint (thisUUT, "shading mode", opts.fShadingMode, smode[opts.fShadingMode])
	HS_Test_harness:diagnosePrint (thisUUT, "shading colour / density", opts.fShadingColor, opts.fShadingDensity)

	local action_save = 1
	local action_set = 2


	local action = LM.GUI.Alert(LM.GUI.ALERT_QUESTION, 
		"Layer 3d options:",
		"Press SAVE to save as defaults, Press APPLY to use saved values",
		"",
		"Cancel", "Save", "Apply")

	HS_Test_harness:tracePrint (thisUUT, action)


	if action ~= action_save and action ~= action_set then
		HS_Test_harness:tracePrint (thisUUT, "Cancelled")
		return
	end


	moho.document:PrepUndo(moho.layer)
	moho.document:SetDirty()

	if action == action_save then
		HS_Test_harness:tracePrint (thisUUT, "Save this set")

		HS_Set3dOpts.SilhouetteEdges =  opts.fSilhouetteEdges
		HS_Set3dOpts.MaterialEdges = opts.fMaterialEdges
		HS_Set3dOpts.CreaseEdges = opts.fCreaseEdges
		HS_Set3dOpts.CreaseAngle = opts.fCreaseAngle
		HS_Set3dOpts.EdgeExtension = opts.fEdgeExtension
		HS_Set3dOpts.ShadingMode = opts.fShadingMode
		HS_Set3dOpts.ShadingColor = toHex (opts.fShadingColor)
		HS_Set3dOpts.ShadingDensity = opts.fShadingDensity
		HS_Set3dOpts.ResetZ = opts.fResetZ

		if layer:LayerType() == MOHO.LT_3D then
			HS_Set3dOpts.BackfaceRemoval = opts.fBackfaceRemoval
		end

		if layer:LayerType() == MOHO.LT_VECTOR then
			HS_Set3dOpts.V3DMode = layer.f3DMode
		end
	end

	if action == action_set then
		HS_Test_harness:tracePrint (thisUUT, "Use saved values on this layer")

		opts.fSilhouetteEdges = HS_Set3dOpts.SilhouetteEdges 
		opts.fMaterialEdges = HS_Set3dOpts.MaterialEdges
		opts.fCreaseEdges = HS_Set3dOpts.CreaseEdges
		opts.fCreaseAngle = HS_Set3dOpts.CreaseAngle
		opts.fEdgeExtension = HS_Set3dOpts.EdgeExtension
		opts.fShadingMode = HS_Set3dOpts.ShadingMode
		opts.fShadingColor = LM.ColorOps:RgbColor(fmHex (HS_Set3dOpts.ShadingColor))
		opts.fShadingDensity = HS_Set3dOpts.ShadingDensity
		opts.fResetZ = HS_Set3dOpts.ResetZ

		if layer:LayerType() == MOHO.LT_3D then
			opts.fBackfaceRemoval = HS_Set3dOpts.BackfaceRemoval
		end

		if layer:LayerType() == MOHO.LT_VECTOR then
			layer.f3DMode = HS_Set3dOpts.V3DMode
		end

	end
	moho:Click()
end






