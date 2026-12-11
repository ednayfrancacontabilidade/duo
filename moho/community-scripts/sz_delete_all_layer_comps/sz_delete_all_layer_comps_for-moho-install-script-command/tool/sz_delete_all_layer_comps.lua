-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_DeleteAllLayerComps"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_DeleteAllLayerComps = {}

function SZ_DeleteAllLayerComps:Name()
	return "Delete All Layer Comps"
end

function SZ_DeleteAllLayerComps:Version()
	return "1.02"
end

function SZ_DeleteAllLayerComps:Description()
	return "Delete All Layer Comps"
end

function SZ_DeleteAllLayerComps:Creator()
	return "Stan"
end

function SZ_DeleteAllLayerComps:UILabel()
	return "Delete All Layer Comps"
end


-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_DeleteAllLayerComps:IsEnabled(moho)
	if moho.document:CountLayerComps() > 0 then
		return true
	end
	return false
end

function SZ_DeleteAllLayerComps:IsRelevant(moho)
	return true
end


function SZ_DeleteAllLayerComps:Run(moho)
	local doc = moho.document
	local compsCount = doc:CountLayerComps()
	if compsCount == 0 then
		return LM.GUI.Alert(LM.GUI.ALERT_INFO, "This document doesn't have any layer comps", nil, nil, "OK")
	end
	local confirm = LM.GUI.Alert(
		LM.GUI.ALERT_INFO,
		"This will delete ALL layer comps from the entire document.",
		"Are you sure?",
		nil,
		"OK",
		"Cancel",
		nil
	)
	if confirm == 0 then
		for i = compsCount-1, 0, -1 do
			local comp = doc:GetLayerComp(i)
			print( string.format("%d", compsCount - i) .. ". Deleting Layer Comp ".. comp:Name() )
			doc:DeleteLayerComp(i)
		end
	end
end