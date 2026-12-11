-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************
ScriptName = "SS_SelectKeys"

-- **************************************************
-- "Select all selected timeline channel keyframes"
-- --------------------------------------------------
-- version:	01.2.2 MH12+ #5512
-- by: Sam Cogheil (SimplSam)
-- Licence & Warranty: None
--   Use/Reuse/Adapt Freely. Attribution appreciated
-- **************************************************

-- **************************************************
-- General information about this script
-- **************************************************

SS_SelectKeys = {}

function SS_SelectKeys:Name()
    return 'Select Keys'
end

function SS_SelectKeys:Version()
    return '1.2.2 #551216'
end

function SS_SelectKeys:UILabel()
    return 'Select Keys 1.2.2'
end

function SS_SelectKeys:Creator()
    return 'Sam Cogheil (SimplSam)'
end

function SS_SelectKeys:Description()
    return 'Select selected timeline channel keyframes+'
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function SS_SelectKeys:IsRelevant(moho)
    return true
end

function SS_SelectKeys:IsEnabled(moho)
    return true
end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_SelectKeys:Run(moho)
    local thisFrame       = moho.frame
    local mohodoc         = moho.document
    local chanInfo        = MOHO.MohoLayerChannel:new_local()
    local interp          = MOHO.InterpSetting:new_local()
    local playStart       = MOHO.MohoGlobals.PlayStart
    local playEnd         = MOHO.MohoGlobals.PlayEnd
    local startFrame      = math.max(playStart, mohodoc:StartFrame())
    local stopFrame       = playEnd == -1 and mohodoc:EndFrame() or playEnd
    local doIntervals     = (playStart ~= -1 or playEnd ~= -1) and thisFrame > startFrame and thisFrame <= stopFrame
    local interval        = doIntervals and (thisFrame - startFrame) or 1
    local selectableChans = 0
    local hasSelectedKeys = false
    local selectedKeyTags = {}
    local timelineLayers  = {}

    local function printf(...)
        print("SS_SelectKeys:", string.format(...))
    end    
    
    local function GetTimelineLayers(thisLayer)
        if (thisLayer:SecondarySelection() or thisLayer:IsShownOnTimeline() or (thisLayer == moho.layer)) then
            table.insert(timelineLayers, thisLayer)
        end
        if (thisLayer:IsGroupType()) then
            local groupLayer = moho:LayerAsGroup(thisLayer)
            for l = 0, groupLayer:CountLayers() - 1 do
                GetTimelineLayers(groupLayer:Layer(l))
            end
        end
    end

    -- Get Timeline Layers
    for i = 0, mohodoc:CountLayers() - 1 do
        GetTimelineLayers(mohodoc:Layer(i))
    end

    -- Find Selectable Keys / Selected Key Colors
    for _, layer in ipairs(timelineLayers) do
        for i = 0, layer:CountChannels() - 1 do
            layer:GetChannelInfo(i, chanInfo)
            if chanInfo.subChannelCount > 0 then
                local keysInTimeline = false
                for j = 0, chanInfo.subChannelCount - 1 do
                    local channel = layer:Channel(i, j, mohodoc)
                    if channel:Duration() > 0 then
                        keysInTimeline = true
                        for k = 0, channel:CountKeys() - 1 do
                            if (channel:IsKeySelectedByID(k)) then
                                hasSelectedKeys = true
                                channel:GetKeyInterpByID(k, interp)
                                selectedKeyTags[interp.tags] = true
                            end
                        end
                    end
                end

                if chanInfo.selectionBased and keysInTimeline then
                    selectableChans = selectableChans + 1
                end
            end
        end
    end

    -- printf("layers [%d], chans [%d], intr [%d], hasSelKeys [%s]", #timelineLayers, selectableChans, interval, hasSelectedKeys)

    -- Set Keys based on Start/End range, Selectable items (Bones, Points etc.) and Key selections
    for _, layer in ipairs(timelineLayers) do
        for i = 0, layer:CountChannels() - 1 do
            layer:GetChannelInfo(i, chanInfo)
            if (chanInfo.selectionBased or (selectableChans == 0)) then
                for j = 0, chanInfo.subChannelCount - 1 do
                    local channel = layer:Channel(i, j, mohodoc)
                    if channel:Duration() > 0 then
                        for k = 0, channel:CountKeys() - 1 do
                            local when = channel:GetKeyWhen(k)
                            if (when >= startFrame) and (when <= stopFrame) and ((when - startFrame - interval) % interval == 0) then
                                channel:GetKeyInterpByID(k, interp)
                                if (not hasSelectedKeys) or (selectedKeyTags[interp.tags]) then
                                    channel:SetKeySelectedByID(k, true)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end