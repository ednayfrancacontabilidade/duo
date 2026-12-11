-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "SZ_LayerHotkey_1"

-- **************************************************
-- General information about this script
-- **************************************************

SZ_LayerHotkey_1 = {}

function SZ_LayerHotkey_1:Name()
    return 'Layer Hotkey 1'
end

function SZ_LayerHotkey_1:Version()
    return '1.0'
end

function SZ_LayerHotkey_1:UILabel()
    return 'Layer Hotkey 1'
end

function SZ_LayerHotkey_1:Creator()
    return 'Stan'
end

function SZ_LayerHotkey_1:Description()
    return 'Invokes the SZ_LayerSelectionButtons tool\'s button #1'
end


-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SZ_LayerHotkey_1:IsRelevant(moho)
    if not SZ_LayerSelectionButtons then
		return false
	end
	return true
end

function SZ_LayerHotkey_1:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SZ_LayerHotkey_1:Run(moho)
    SZ_LayerSelectionButtons:HandleMessage(moho, nil, SZ_LayerSelectionButtons.BUTTON_MSG_BASE + 1)
end