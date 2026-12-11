-- **************************************************
-- Run Layerscript to set Switch Markers
-- Version: 1.1
-- **************************************************
function LayerScript(moho)
	if not moho.layer:IsShownOnTimeline() then
		return
	end
	-- * Disable in smartbone actions:
	local action = moho.layer:CurrentAction()
	if moho.layer:IsSmartBoneAction(action) then
		return
	end
	-- * Change these colors if you want:
	local plainColor = 1 -- * 1 = Red
	local cycleColor = 1 -- * 1 = Red
	-- * Disable if layer is not a switchlayer:
	local switchlayer = moho:LayerAsSwitch(moho.layer)
	if switchlayer == nil then
		print("Layerscript 'LK_SwitchMarkers' needs to be embedded in a Switch layer!")
		return
	end
	-- * Colorize Switch-label:
	local value = switchlayer:GetValue(moho.frame)
	local subLayer = switchlayer:LayerByName(value)
	if subLayer == nil then
		subLayer = switchlayer:Layer(switchlayer:CountLayers()-1) -- * Top layer
	end
	if subLayer ~= nil then
		switchlayer:SetLabelColor(subLayer:LabelColor())
	end
	-- * Recurring values:
	local interpolateSubLayers = switchlayer:InterpMode()
	local switchChannel = switchlayer:SwitchValues() -- AnimString
	local markerChannel = switchlayer.fTimelineMarkers -- AnimString
	local switchKeysAt = {}
	-- * Only run if this layer is selected or shown on timeline:
	if moho.layer ~= moho.document:GetSelectedLayer(0) then
		if MohoVersion(moho) >= 12 then
			if not moho.layer:IsShownOnTimeline() then
				return
			end
		else
			return
		end
	end
	-- * PERFORMANCE: only rebuild the markers when something they're based on changed.
	-- * This runs on every frame evaluation (also while playing and rendering), and the markers
	-- * usually stay the same, so most of the time nothing gets cleared or rewritten.
	local signature = LK_SwitchMarkersSignature(moho, switchlayer, switchChannel, markerChannel, interpolateSubLayers)
	local layerKey = moho.layer.UUID and moho.layer:UUID() or tostring(moho.layer)
	if LK_SwitchMarkersSignatures[layerKey] == signature then
		return
	end
	-- * Get switch keys:
	for i=0, switchChannel:CountKeys()-1 do
		local keyTime = switchChannel:GetKeyWhen(i)
		if not LK_SwitchMarkersTableContains(switchKeysAt, keyTime) then
			table.insert(switchKeysAt, keyTime)
		end
	end
	-- * Clear all markers on switchlayer:
	markerChannel:Clear(0)
	-- * Set markers on switchlayer:
	for j = 1, (#switchKeysAt) do
		local keyTime = switchKeysAt[j]
		-- * Key value
		local value = switchChannel:GetValue(keyTime)
		local color = plainColor
		if MohoVersion(moho) >= 12 then
			local subLayer = switchlayer:LayerByName(value)
			-- * Check if key refers to an existing layer:
			if subLayer == nil then
				if (switchlayer:CountLayers() == 0) then
					markerChannel:SetValue(keyTime, "Switch has no sub-layers!")
					local markerInterp = MOHO.InterpSetting:new_local()
					markerInterp.hold = moho.document:EndFrame()
					markerInterp.tags = plainColor
					markerChannel:SetKeyInterp(keyTime, markerInterp)
					return
				else
					-- * In rare cases when a key reverts to the top layer:
					subLayer = switchlayer:Layer(switchlayer:CountLayers()-1)
					value = subLayer:Name() 
				end
			end
			color = subLayer:LabelColor()
			if color == 0 then
				color = plainColor
			end
		end
		local tween = false
		local cycle = false
		local cycleLenght = 0
		-- * Cycle:
		local switchInterp = MOHO.InterpSetting:new_local()
		switchChannel:GetKeyInterp(keyTime, switchInterp)
		if switchInterp.interpMode == 5 then -- 5 = INTERP_CYCLE
			cycle = true
			-- * Check if cycle is absolute or relative:
			if switchInterp.val2 ~= -1 then
				cycleLenght = keyTime - switchInterp.val2 + 1 -- * Absolute cycle
			else
				cycleLenght = switchInterp.val1 + 1 -- * Relative cycle
			end
			if cycleLenght < 1 then
				cycle = false
				value = "↩ Cycle destination can't be in the future!"
			else
				value = "↩ "..cycleLenght
			end
		end
		if interpolateSubLayers then	
			-- * Tween (smooth or linear):
			if switchInterp.interpMode == 0 or switchInterp.interpMode == 1 then -- 0 = INTERP_LINEAR / 1 = INTERP_SMOOTH
				if j ~= #switchKeysAt then
					local nextValue = switchChannel:GetValue(switchKeysAt[j+1])
					if value ~= nextValue then
						value = value .. " → " .. nextValue
						tween = true
					end
				end
			end
		end
	    -- * Create key:
		markerChannel:SetValue(keyTime, value)
		-- * Color key:
		local markerInterp = MOHO.InterpSetting:new_local()
	    markerInterp.tags = color
	    -- * Hold length:
	    local endpoint = moho.document:EndFrame()
	    if j ~= #switchKeysAt then
	    	if not tween then
			    if endpoint > switchKeysAt[j+1] then
			    	endpoint = switchKeysAt[j+1]
			    end
			    markerInterp.hold = endpoint - keyTime
			else
				markerInterp.hold = switchInterp.hold
			end
		else
			markerInterp.hold = endpoint - keyTime
		end
		if cycle then
			if keyTime < endpoint then
				markerInterp.hold = 1
			else
				markerInterp.hold = 0
			end
		end
		-- * Set interpolation:
	    markerChannel:SetKeyInterp(keyTime, markerInterp)
	    -- *******************
	    -- *** Cycle keys: ***
   	    -- *******************
	    local cycleKeyTime = keyTime + 1
	    markerInterp.hold = cycleLenght
	    if cycle then
	    	color = cycleColor
	    	markerInterp.tags = color
	    	local nextKeyTime = switchKeysAt[j+1]
	    	if nextKeyTime == nil then
	    		nextKeyTime = moho.document:EndFrame()
	    	else
		    	if moho.document:EndFrame() < nextKeyTime then
		    		nextKeyTime = moho.document:EndFrame()
		    	end
		    end
	    	while cycleKeyTime < moho.document:EndFrame() and cycleKeyTime < nextKeyTime and cycleKeyTime > keyTime do
		    	markerChannel:SetValue(cycleKeyTime, value)
		    	if cycleLenght > nextKeyTime - cycleKeyTime then
			    	markerInterp.hold = nextKeyTime - cycleKeyTime
			    end
		    	markerChannel:SetKeyInterp(cycleKeyTime, markerInterp)
		    	cycleKeyTime = cycleKeyTime + cycleLenght
		    end
	    end
	end
	-- * Remember what the markers were built from (and how many there are now, so deleting or
	-- * adding a marker by hand rebuilds them):
	LK_SwitchMarkersSignatures[layerKey] = LK_SwitchMarkersSignature(moho, switchlayer, switchChannel, markerChannel, interpolateSubLayers)
end

-- **************************************************
-- Everything the markers are built from: the switch keys (frame, value, interpolation),
-- the sub-layers' names and label colors, the end frame and the number of markers.
-- **************************************************
LK_SwitchMarkersSignatures = LK_SwitchMarkersSignatures or {} -- * [layer UUID] = signature

function LK_SwitchMarkersSignature(moho, switchlayer, switchChannel, markerChannel, interpolateSubLayers)
	local parts = { moho.document:EndFrame(), tostring(interpolateSubLayers), markerChannel:CountKeys() }
	local interp = MOHO.InterpSetting:new_local()
	for i = 0, switchChannel:CountKeys() - 1 do
		local keyTime = switchChannel:GetKeyWhen(i)
		switchChannel:GetKeyInterp(keyTime, interp)
		parts[#parts + 1] = keyTime .. "=" .. switchChannel:GetValue(keyTime)
			.. "/" .. interp.interpMode .. "," .. interp.val1 .. "," .. interp.val2 .. "," .. interp.hold
	end
	for i = 0, switchlayer:CountLayers() - 1 do
		local subLayer = switchlayer:Layer(i)
		parts[#parts + 1] = subLayer:Name() .. "#" .. subLayer:LabelColor()
	end
	return table.concat(parts, "\n")
end

-- **************************************************
-- Check whether a table contains an element
-- **************************************************
function LK_SwitchMarkersTableContains(tbl, element)
    if tbl == nil then return false end
    for i = 1, #tbl do
        if tbl[i] == element then
            return true
        end
    end
    return false
end

-- **************************************************
-- Check Moho version
-- **************************************************
function MohoVersion(moho)
	if moho.AppVersion ~= nil then
		local sVersion = string.gsub(moho:AppVersion(), "^(%d+)(%.%d+)(%..+)", "%1%2")
		local version = tonumber(sVersion)
		return version
	end
end