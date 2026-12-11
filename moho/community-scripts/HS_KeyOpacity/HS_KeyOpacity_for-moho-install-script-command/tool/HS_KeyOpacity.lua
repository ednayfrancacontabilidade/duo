-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_KeyOpacity"

-- **************************************************
-- General information about this script
-- **************************************************

HS_KeyOpacity = {}

function HS_KeyOpacity:Name()
	return "Key Opacity"
end

function HS_KeyOpacity:Test()
--	return true
	return false
end

function HS_KeyOpacity:Version()
	return "1.20"
end

function HS_KeyOpacity:UILabel()
	return "Key Opacity v" .. HS_KeyOpacity:Version()
end

function HS_KeyOpacity:Creator()
	return "hayasidist"
end

function HS_KeyOpacity:Description()
	return "Add a key for layer opacity. v" .. HS_KeyOpacity:Version()
end

function HS_KeyOpacity:ColorizeIcon()
	return true
end
	

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function HS_KeyOpacity:IsRelevant(moho)
	return true
end

function HS_KeyOpacity:IsEnabled(moho)
	return true
end


-- **************************************************
-- Recurring Values
-- **************************************************



-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

--[[
function HS_KeyOpacity:OnMouseDown(moho, mouseEvent)

end

function HS_KeyOpacity:OnMouseMoved(moho, mouseEvent)

end

function HS_KeyOpacity:OnMouseUp(moho, mouseEvent)

end
]]


function HS_KeyOpacity:Run(moho)
	moho.document:PrepUndo(moho.layer)
	moho.layer:SetAnimatedLayerEffects(true)
	moho.layer.fAlpha:SetValue(moho.frame, moho.layer.fAlpha:GetValue(0))
	moho.document:SetDirty()
end