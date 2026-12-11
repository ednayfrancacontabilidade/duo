-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_8"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_8 = {}

function SZ_LayerHotkey_8:Name()
    return 'Layer Hotkey 8'
end

function SZ_LayerHotkey_8:Version()
    return '1.0'
end

function SZ_LayerHotkey_8:UILabel()
    return 'Layer Hotkey 8'
end

function SZ_LayerHotkey_8:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_8:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #8'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_8:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_8:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_8:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 8)
end