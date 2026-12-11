-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "HS_ToggleFBF"

-- **************************************************
-- General information about this script
-- **************************************************

HS_ToggleFBF = {}

function HS_ToggleFBF:Name()
	return "Toggle FBF"
end

function HS_ToggleFBF:Version()
	return "1.00c"
end


function HS_ToggleFBF:Description()
	return "Toggle between FBF and Switch"
end


function HS_ToggleFBF:Creator()
	return "Hayasidist"
end

function HS_ToggleFBF:UILabel()
	return self:Name() .. " version " .. self:Version()
end


function HS_ToggleFBF:ColorizeIcon()
	return true
end


-- **************************************************
-- Recurring values and prefs
-- **************************************************

-- local thisUUT = "B"



-- **************************************************
-- Enabled / Relevant
-- **************************************************

function HS_ToggleFBF:IsEnabled(moho)
	return true 
end

function HS_ToggleFBF:IsRelevant(moho)
	return moho.layer:LayerType() == MOHO.LT_SWITCH
end


-- **************************************************
--	utility subroutines
-- **************************************************



-- **************************************************
-- The guts of this script
-- **************************************************



function HS_ToggleFBF:Run(moho)

--	HS_Test_harness:tracePrint (thisUUT, "Run", self:Name(), self:Version())
	local layer = moho:LayerAsSwitch(moho.layer)
	if not layer then 
		return false
	end

	layer:SetFBFLayer(not layer:IsFBFLayer())
	layer:Expand(not layer:IsFBFLayer())
	layer:SetShownOnTimeline(not layer:IsFBFLayer())
	return true


end


