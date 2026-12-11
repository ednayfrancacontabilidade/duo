-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_ToggleChecker"

-- **************************************************
-- General information about this script
-- **************************************************

HS_ToggleChecker = {}

function HS_ToggleChecker:Name()
	return "ToggleChecker"
end

function HS_ToggleChecker:Test()
--	return true
	return false
end

function HS_ToggleChecker:Version()
	return "1.00"
end

function HS_ToggleChecker:UILabel()
	return "Toggle Checker Selection"
end

function HS_ToggleChecker:Creator()
	return "hayasidist"
end

function HS_ToggleChecker:Description()
	return "Switch between box and checker for shape selection" .. HS_ToggleChecker:Version()
end

function HS_ToggleChecker:ColorizeIcon()
	return true
end
	

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function HS_ToggleChecker:IsRelevant(moho)
	return true
end

function HS_ToggleChecker:IsEnabled(moho)
	return true
end


-- **************************************************
-- Recurring Values
-- **************************************************



-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

--[[
function HS_ToggleChecker:OnMouseDown(moho, mouseEvent)

end

function HS_ToggleChecker:OnMouseMoved(moho, mouseEvent)

end

function HS_ToggleChecker:OnMouseUp(moho, mouseEvent)

end
]]

function HS_ToggleChecker:Run(moho)
	MOHO.MohoGlobals.SelectedShapeCheckerboard = not (MOHO.MohoGlobals.SelectedShapeCheckerboard)
end


