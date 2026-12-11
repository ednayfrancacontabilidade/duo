-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_3"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_3 = {}

function SZ_LayerHotkey_3:Name()
    return 'Layer Hotkey 3'
end

function SZ_LayerHotkey_3:Version()
    return '1.0'
end

function SZ_LayerHotkey_3:UILabel()
    return 'Layer Hotkey 3'
end

function SZ_LayerHotkey_3:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_3:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #3'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_3:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_3:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_3:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 3)
end