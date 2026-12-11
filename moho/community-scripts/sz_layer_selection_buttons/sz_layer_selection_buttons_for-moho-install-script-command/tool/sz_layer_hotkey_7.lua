-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_7"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_7 = {}

function SZ_LayerHotkey_7:Name()
    return 'Layer Hotkey 7'
end

function SZ_LayerHotkey_7:Version()
    return '1.0'
end

function SZ_LayerHotkey_7:UILabel()
    return 'Layer Hotkey 7'
end

function SZ_LayerHotkey_7:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_7:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #7'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_7:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_7:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_7:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 7)
end