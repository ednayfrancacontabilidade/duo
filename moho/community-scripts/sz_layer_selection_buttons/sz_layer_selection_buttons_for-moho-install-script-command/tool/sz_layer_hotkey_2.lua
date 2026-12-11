-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_2"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_2 = {}

function SZ_LayerHotkey_2:Name()
    return 'Layer Hotkey 2'
end

function SZ_LayerHotkey_2:Version()
    return '1.0'
end

function SZ_LayerHotkey_2:UILabel()
    return 'Layer Hotkey 2'
end

function SZ_LayerHotkey_2:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_2:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #2'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_2:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_2:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_2:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 2)
end