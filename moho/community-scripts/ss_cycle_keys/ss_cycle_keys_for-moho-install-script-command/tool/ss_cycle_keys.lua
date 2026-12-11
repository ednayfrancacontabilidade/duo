-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName= "SS_CycleKeys"

-- **************************************************
-- Create interpolation cycle using selected keyframe/s
-- version:	01.00 MH12+ #520924
-- by Sam Cogheil (SimplSam)
-- **************************************************

--[[ ***** Licence & Warranty *****

    __NONE__  -- Use and Abuse freely

    Attribution appreciated

]]

--[[
    ***** SPECIAL THANKS to:
	*    Stan (and team) @ MOHO Scripting -- https://mohoscripting.com
	*    The friendly faces @ Lost Marble / Moho Forum -- https://www.lostmarble.com/forum
]]

-- **************************************************
-- General information about this script
-- **************************************************

SS_CycleKeys= {}

function SS_CycleKeys:Name()
	return "Cycle Keyframes"
end

function SS_CycleKeys:Version()
	return "1.00 #5209"
end

function SS_CycleKeys:Description()
	return "Cycle Keyframes"
end

function SS_CycleKeys:Creator()
	return "Sam Cogheil (SimplSam)"
end

function SS_CycleKeys:UILabel()
	return "Cycle Keyframes"
end

function SS_CycleKeys:IsEnabled(moho)
	return true
end

function SS_CycleKeys:IsRelevant(moho)
    return true
end

function SS_CycleKeys:ColorizeIcon()
    return true
end

SS_CycleKeys.isDebug = false -- true | false

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_CycleKeys:Run(moho)

    local mohodoc= moho.document
    local thisFrame= moho.drawingLayerFrame
    local interp= MOHO.InterpSetting:new_local()
    local timelineLayers= {}
    local cycleTo, cycleFrom

    --= Gather Timeline visible layers
	function GetTimelineLayers(_layer)
        if (_layer:IsGroupType()) then
            local _groupLayer= moho:LayerAsGroup(_layer)
            if (_layer:SecondarySelection() or _layer:IsShownOnTimeline()) then
                table.insert(timelineLayers, _layer)
            end
            for iLL= 0, _groupLayer:CountLayers() -1 do -- Local Layers
                GetTimelineLayers(_groupLayer:Layer(iLL))
            end
        else
            if (_layer:SecondarySelection() or _layer:IsShownOnTimeline()) then
                table.insert(timelineLayers, _layer)
            end
        end
	end

    local chanInfo= MOHO.MohoLayerChannel:new_local()
    local channels= {}
    local chanCount, allSelectedCount = 0, 0

    for iGL= 0, mohodoc:CountLayers() -1 do  -- GlobalLayers
        GetTimelineLayers(mohodoc:Layer(iGL))
    end

    for _, layer in ipairs(timelineLayers) do
        for i= 0, layer:CountChannels() -1 do
            layer:GetChannelInfo(i, chanInfo)
            if (chanInfo.subChannelCount > 0) and (chanInfo.channelID ~= CHANNEL_LAYER_ALL) and (not chanInfo.selectionBased) then
                for j= 0, chanInfo.subChannelCount -1 do
                    local subchan= layer:Channel(i, j, mohodoc)
                    local animChannel, animDimension, canSplitDims
                    local numDims= 1
                    -- chanInfo.separableDimensions ?
                    if subchan:ChannelType()     == MOHO.CHANNEL_VAL    then animChannel= moho:ChannelAsAnimVal(subchan)
                    elseif subchan:ChannelType() == MOHO.CHANNEL_VEC2   then animChannel= moho:ChannelAsAnimVec2(subchan)   canSplitDims= true   numDims= 2
                    elseif subchan:ChannelType() == MOHO.CHANNEL_VEC3   then animChannel= moho:ChannelAsAnimVec3(subchan)   canSplitDims= true   numDims= 3
                    elseif subchan:ChannelType() == MOHO.CHANNEL_BOOL   then animChannel= moho:ChannelAsAnimBool(subchan)
                    elseif subchan:ChannelType() == MOHO.CHANNEL_COLOR  then animChannel= moho:ChannelAsAnimColor(subchan)
                    elseif subchan:ChannelType() == MOHO.CHANNEL_STRING then animChannel= moho:ChannelAsAnimString(subchan)
                    end

                    local whenFirst, whenLast = -1, -1
                    local selectedCount= 0
                    if animChannel then
                        if (canSplitDims and animChannel:AreDimensionsSplit()) then
                            for dim= 0, numDims -1 do
                                animDimension= animChannel:DimensionChannel(dim)
                                selectedCount= 0
                                whenFirst, whenLast = -1, -1
                                for iKey= 0, animDimension:CountKeys() -1 do
                                    if animDimension:IsKeySelectedByID(iKey) then
                                        if (whenFirst == -1) then
                                            whenFirst= animDimension:GetKeyWhen(iKey)
                                        else
                                            whenLast= animDimension:GetKeyWhen(iKey)
                                        end
                                        selectedCount = selectedCount +1
                                    end
                                end
                                if (selectedCount > 0) then
                                    chanCount = chanCount +1
                                    table.insert(channels, {layer= layer, channel= animDimension, chanIdx= i, whenFirst= whenFirst, whenLast= whenLast, selectedCount= selectedCount})
                                    allSelectedCount= allSelectedCount + selectedCount
                                end
                            end
                        elseif (animChannel:CountKeys() > 1) then
                            for iKey= 0, animChannel:CountKeys() -1 do
                                if animChannel:IsKeySelectedByID(iKey) then
                                    if (whenFirst == -1) then
                                        whenFirst= animChannel:GetKeyWhen(iKey)
                                    else
                                        whenLast= animChannel:GetKeyWhen(iKey)
                                    end
                                    selectedCount = selectedCount +1
                                end
                            end
                            if (selectedCount > 0) then
                                chanCount = chanCount +1
                                table.insert(channels, {layer= layer, channel= animChannel, chanIdx= i, whenFirst= whenFirst, whenLast= whenLast, selectedCount= selectedCount})
                                allSelectedCount = allSelectedCount + selectedCount
                            end
                        end
                    end
                end
            end
        end
    end

    if (self.isDebug) then print(("\ndBug:: CycleKeys #Selected: %s / Chans: %s"):format(allSelectedCount, chanCount)) end

    if (chanCount > 0) then
        mohodoc:PrepUndo()
        mohodoc:SetDirty()
    end

    for _, keyset in ipairs(channels) do
        local kfTags
        local animChannel= keyset.channel

        if (keyset.whenLast ~= -1) then  -- 2+ kfs
            cycleTo= keyset.whenFirst
            cycleFrom= keyset.whenLast
        else -- 1 kf
            cycleFrom= keyset.whenFirst
            if (thisFrame > cycleFrom +1) then
                cycleTo= cycleFrom
                cycleFrom= thisFrame
            elseif (thisFrame < cycleFrom) then
                cycleTo= thisFrame -1
            else
                break -- skip (kfs too close)
            end
        end

        if (cycleTo < cycleFrom -1) then
            local layer= keyset.layer
            layer:GetChannelInfo(keyset.chanIdx, chanInfo)
            if (self.isDebug) then print(("dBug:: Chan [%s/%d] - Cycle from: %d to: %d  #%s"):format(chanInfo.name:Buffer(), chanInfo.channelID, cycleFrom, cycleTo, animChannel:ChannelType())) end

            --= add To key - if missing at or before To
            if (not animChannel:HasKey(cycleTo)) and (not animChannel:HasKey(cycleTo +1)) then
                animChannel:AddKey(cycleTo)
            end

            --= add From key (copy To key) - if missing
            if (not animChannel:HasKey(cycleFrom)) then
                animChannel:AddKey(cycleFrom)
                animChannel:SetValue(cycleFrom, animChannel:GetValue(cycleTo))
                layer:UpdateCurFrame()
                animChannel:GetKeyInterp(cycleTo, interp)
                kfTags = interp.tags
            end

            animChannel:GetKeyInterp(cycleFrom, interp)
            interp.interpMode= MOHO.INTERP_CYCLE
            interp.val1= cycleFrom -cycleTo -1 --rel
            interp.val2= -1 --abs
            interp.tags = kfTags and kfTags or interp.tags
            animChannel:SetKeyInterp(cycleFrom, interp)
        end
    end

    moho:UpdateUI()
end