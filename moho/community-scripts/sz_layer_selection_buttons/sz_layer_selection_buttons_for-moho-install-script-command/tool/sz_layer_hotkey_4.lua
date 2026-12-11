-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_4"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_4 = {}

function SZ_LayerHotkey_4:Name()
    return 'Layer Hotkey 4'
end

function SZ_LayerHotkey_4:Version()
    return '1.0'
end

function SZ_LayerHotkey_4:UILabel()
    return 'Layer Hotkey 4'
end

function SZ_LayerHotkey_4:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_4:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #4'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_4:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_4:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_4:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 4)
end