-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "AM_TurnOnLayer"

-- **************************************************
-- General information about this script
-- **************************************************

AM_TurnOnLayer = {}

function AM_TurnOnLayer:Name()
	return 'Layer ON/OFF'
end

function AM_TurnOnLayer:Version()
	return '1.0'
end

function AM_TurnOnLayer:UILabel()
	return 'Layer ON/OFF'
end

function AM_TurnOnLayer:Creator()
	return 'Aleksei Maletin'
end

function AM_TurnOnLayer:Description()
	return ''
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function AM_TurnOnLayer:IsRelevant(moho)
	return true
end

function AM_TurnOnLayer:IsEnabled(moho)
	return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function AM_TurnOnLayer:Run(moho)
	moho.document:SetDirty()
	moho.document:PrepUndo(nil)
	
	-- Your code here:
	local layer = moho.layer
	layer:SetVisible(not layer:IsVisible())
	
end
