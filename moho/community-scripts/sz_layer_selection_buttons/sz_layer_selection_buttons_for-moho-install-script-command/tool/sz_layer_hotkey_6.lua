-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_6"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_6 = {}

function SZ_LayerHotkey_6:Name()
    return 'Layer Hotkey 6'
end

function SZ_LayerHotkey_6:Version()
    return '1.0'
end

function SZ_LayerHotkey_6:UILabel()
    return 'Layer Hotkey 6'
end

function SZ_LayerHotkey_6:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_6:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #6'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_6:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_6:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_6:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 6)
end