-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_5"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_5 = {}

function SZ_LayerHotkey_5:Name()
    return 'Layer Hotkey 5'
end

function SZ_LayerHotkey_5:Version()
    return '1.0'
end

function SZ_LayerHotkey_5:UILabel()
    return 'Layer Hotkey 5'
end

function SZ_LayerHotkey_5:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_5:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #5'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_5:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_5:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_5:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 5)
end