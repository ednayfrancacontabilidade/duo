-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LK_ToggleKeysFilter"

-- **************************************************
-- General information about this script
-- **************************************************

LK_ToggleKeysFilter = {}

function LK_ToggleKeysFilter:ColorizeIcon()
	return true
end

function LK_ToggleKeysFilter:Name()
	return "Toggle Animated filter"
end

function LK_ToggleKeysFilter:Version()
	return "0.3"
end

function LK_ToggleKeysFilter:IsBeginnerScript()
	return true
end

function LK_ToggleKeysFilter:Description()
	return "Toggle a Layers window filter showing only animated layers: Moho's \"Is Animated\" filter where scripts may set it, otherwise layers tagged 'keys'"
end

function LK_ToggleKeysFilter:Creator()
	return "Lukas Krepel"
end

function LK_ToggleKeysFilter:UILabel()
	return "Toggle 'Is Animated' filter in Layer Panel"
end

-- **************************************************
-- The guts of this script
-- **************************************************

function LK_ToggleKeysFilter:IsEnabled(moho)
	return true
end

function LK_ToggleKeysFilter:IsRelevant(moho)
	return true
end

-- * Moho 14.5's "Is Animated" Layers window filter. Moho has no constant name for it for scripts;
-- * the number was read in Moho 14.5.1 with "Print Layers Window Filter" (menu/Script Writing).
LK_ToggleKeysFilter.SEARCHCONTEXT_IS_ANIMATED = 10

function LK_ToggleKeysFilter:Run(moho)
	-- * Moho's own "Is Animated" filter is active (set by hand): switch it off
	if moho:LayersWindowGetSearchContext() == self.SEARCHCONTEXT_IS_ANIMATED then
		moho:LayersWindowSetSearchContext(MOHO.LAYERWND_SEARCHCONTEXT_ALL)
		moho:LayersWindowSetSearchContextValue("")
		moho:ShowLayerInLayersPalette(moho.layer)
		return
	end
	-- * Moho 14.5+: try to switch Moho's "Is Animated" filter on (no tagging needed)
	if FO_Utilities:MohoVersion(moho) >= 14.5 and not self.isAnimatedRefused then
		moho:LayersWindowSetSearchContextValue("")
		moho:LayersWindowSetSearchContext(self.SEARCHCONTEXT_IS_ANIMATED)
		if moho:LayersWindowGetSearchContext() == self.SEARCHCONTEXT_IS_ANIMATED then
			moho:ShowLayerInLayersPalette(moho.layer) -- * Refresh the Layers window
			moho:UpdateUI()
			return
		end
		-- * Moho 14.5.1 doesn't accept this filter from a script (it resets to 0): use the 'keys' tag
		-- * filter instead, and don't try again this session
		self.isAnimatedRefused = true
	end
	-- * Tag animated layers with 'keys' and filter on that tag (toggles the tag filter off when it's on)
	self:ToggleKeysTagFilter(moho)
end

function LK_ToggleKeysFilter:ToggleKeysTagFilter(moho)
	FO_Utilities:FilterTag(FO_Utilities.keysTag, false, moho)
	local layers = FO_Utilities:AllLayers(moho)
	if moho:LayersWindowGetSearchContextValue() == FO_Utilities.keysTag then
		for i = 1, #layers do
			local layer = layers[i]
			if FO_Utilities:LayerIsAnimated(moho, layer) then
				FO_Utilities:AddTag(FO_Utilities.keysTag, layer)
			else
				FO_Utilities:RemoveTag(FO_Utilities.keysTag, layer)
			end
		end
	else
		for i = 1, #layers do
			local layer = layers[i]
			FO_Utilities:RemoveTag(FO_Utilities.keysTag, layer)
		end
	end
end