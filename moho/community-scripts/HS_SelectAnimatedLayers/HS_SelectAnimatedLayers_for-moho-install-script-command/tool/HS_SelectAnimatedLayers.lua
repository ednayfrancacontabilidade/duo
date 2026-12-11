-- *************************************************************************************************
-- Tool: Select Animated Layers (Recursive, include container)
--
-- This script and icon are based on work by Lukas, Grit, _curtissimo_ and Joel.
-- (see https://discord.com/channels/1123979330171715664/1138762201046470736/1423691338154512625
--  and subseqent posts for more about the collaboration.)
--
--
-- *****************************************************************************************************

ScriptName = "HS_SelectAnimatedLayers"

HS_SelectAnimatedLayers = {}

function HS_SelectAnimatedLayers:Name()
	return "Select Animated Layers Tool"
end
function HS_SelectAnimatedLayers:Version()
	return "2.00"
end
function HS_SelectAnimatedLayers:Description()
	return "Recursively selects all nested layers with keyframes under the current group/bone/switch, including the folder itself."
end
function HS_SelectAnimatedLayers:Creator()
	return "Hayasidist"
end
function HS_SelectAnimatedLayers:UILabel()
	return "Select Animated Layers " .. HS_SelectAnimatedLayers:Version()
end

function HS_SelectAnimatedLayers:ColorizeIcon()
	return true
end

function HS_SelectAnimatedLayers:IsRelevant(_)
	return true
end

-- Look at all selected layers and, if any one of them is a group-type layer,
-- then enable the button
function HS_SelectAnimatedLayers:IsEnabled(moho)

	for i = 0, moho.document:CountSelectedLayers() - 1 do
		local lyr = moho.document:GetSelectedLayer(i)
		if lyr:IsGroupType() then
			return true
		end
	end
	return false
end

--vvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvvv
--
-- the following two functions are based on those in Lukas's FO_Utilities
--

local function NonKeysTagLayer(layer, moho)
	local skipLayer = false
	-- * Skip Particles:
	local parentLayer = layer:Parent() -- * todo, check entire parent hierarchy 
	if parentLayer ~= nil then
		if moho:LayerAsParticle(parentLayer) ~= nil then
			skipLayer = true
		end
	end
	return skipLayer
end


local function LayerIsAnimated(moho, layer)

	local checkLayer = false
	if not layer:IsReferencedLayer() then
		checkLayer = true
	else
		checkLayer = layer:IsReferenceExternal()
	end


	if checkLayer then
		if not NonKeysTagLayer(layer, moho) then
			layer:ClearLayerKeyCount()
			if (layer:CountLayerKeys() > 2) then
				return true
			else
				return false
			end
		end
	end
end
-- ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

-- Recursive helper
local function RecurseAndSelect(lyr, moho, isTop)
	if lyr then
		if lyr:IsGroupType() then
			local lyrAsGroup = moho:LayerAsGroup(lyr)
			for i = 0, lyr:CountLayers() - 1 do
				local sublyr = lyrAsGroup:Layer(i)
				RecurseAndSelect(sublyr, moho, false)
			end
		end

		-- Only select after the recursive call
		if not isTop and LayerIsAnimated(moho, lyr) then
			moho:SetSelLayer(lyr, true, false)
		end
	end
end


local function clearShow (moho)
	local count = 0
	repeat
		local layer = moho.document:LayerByAbsoluteID(count)
		if layer then
			count = count + 1
			layer:SetShownOnTimeline(false)
		end
	until not layer   
end



function HS_SelectAnimatedLayers:Run(moho)
	if not moho.layer then
		return
	end

	clearShow (moho)
	local activeLayer = moho.layer
	local selectedLayers = {}
	local numSelectedLayers = moho.document:CountSelectedLayers()

	-- Recurse through all selected layers
	for i = 1, numSelectedLayers do
		table.insert(selectedLayers, moho.document:GetSelectedLayer(i - 1))
	end

	for _, lyr in ipairs(selectedLayers) do
		RecurseAndSelect(lyr, moho, true)
	end

	moho:SetSelLayer(activeLayer, true, false)

	moho.document:SetDirty()
	MOHO.Redraw()
	moho:UpdateUI()
end