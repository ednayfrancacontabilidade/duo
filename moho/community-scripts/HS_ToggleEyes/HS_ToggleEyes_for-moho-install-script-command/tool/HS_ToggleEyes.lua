-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_ToggleEyes"

-- **************************************************
-- General information about this script
-- **************************************************

HS_ToggleEyes = {}

function HS_ToggleEyes:Name()
	return "Toggle Visibility"
end

function HS_ToggleEyes:Test()
--	return true
	return false
end

function HS_ToggleEyes:Version()
	return "1.00"
end

function HS_ToggleEyes:UILabel()
	return "Toggle Eyes v" .. HS_ToggleEyes:Version()
end

function HS_ToggleEyes:Creator()
	return "hayasidist"
end

function HS_ToggleEyes:Description()
	return "Toggle Layer visibility v" .. HS_ToggleEyes:Version()
end

function HS_ToggleEyes:ColorizeIcon()
	return true
end
	

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function HS_ToggleEyes:IsRelevant(moho)
	return true
end

function HS_ToggleEyes:IsEnabled(moho)
	return true
end


-- **************************************************
-- Recurring Values
-- **************************************************



-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

--[[
function HS_ToggleEyes:OnMouseDown(moho, mouseEvent)

end

function HS_ToggleEyes:OnMouseMoved(moho, mouseEvent)

end

function HS_ToggleEyes:OnMouseUp(moho, mouseEvent)

end
]]


function HS_ToggleEyes:Run(moho)
	moho.layer:SetVisible(not moho.layer:IsVisible())
end