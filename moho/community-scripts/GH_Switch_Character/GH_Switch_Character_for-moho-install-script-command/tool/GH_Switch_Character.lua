-- Cycle through the outermost Bone layers in Layers palette order.
ScriptName = "GH_Switch_Character"

GH_Switch_Character = {}

function GH_Switch_Character:Name()
    return "GH - Switch Character"
end

function GH_Switch_Character:Version()
    return "1.0"
end

function GH_Switch_Character:UILabel()
    return "GH - Switch Character"
end

function GH_Switch_Character:Creator()
    return "Hungs59"
end

function GH_Switch_Character:Description()
    return "Select the next non-reference character visible within +/-50 frames; assign a keyboard shortcut for faster switching"
end

function GH_Switch_Character:ColorizeIcon()
    return true
end

function GH_Switch_Character:IsRelevant(moho)
    if not moho.document then
        return false
    end

    -- Absolute IDs include layers inside collapsed and nested groups.
    local i = 0
    local layer = moho.document:LayerByAbsoluteID(i)
    while layer do
        if layer:LayerType() == MOHO.LT_BONE then
            return true
        end
        i = i + 1
        layer = moho.document:LayerByAbsoluteID(i)
    end
    return false
end

function GH_Switch_Character:IsEnabled(moho)
    return moho.document ~= nil and moho.document:CountLayers() > 0
end

-- Evaluate the rig and all its parents at the same document frame.
-- Reading channels directly leaves the playhead and animation unchanged.
function GH_Switch_Character:IsVisibleInRange(layer, firstFrame, lastFrame)
    local ancestors = {}
    while layer do
        if not layer:IsVisible() then
            return false
        end
        ancestors[#ancestors + 1] = layer
        layer = layer:Parent()
    end

    for frame = firstFrame, lastFrame do
        local visible = true
        for _, ancestor in ipairs(ancestors) do
            local layerFrame = ancestor:DocToLayerFrame(frame)
            if not ancestor.fVisibility:GetValue(layerFrame) then
                visible = false
                break
            end
        end
        if visible then
            return true
        end
    end
    return false
end

-- Stop at a Bone layer: Bone layers nested inside it belong to that rig.
function GH_Switch_Character:CollectCharacters(moho, container, characters, firstFrame, lastFrame)
    for i = 0, container:CountLayers() - 1 do
        local layer = container:Layer(i)
        if layer then
            if layer:LayerType() == MOHO.LT_BONE then
                if not layer:IsReferencedLayer() and self:IsVisibleInRange(layer, firstFrame, lastFrame) then
                    characters[#characters + 1] = layer
                end
            elseif layer:IsGroupType() then
                local group = moho:LayerAsGroup(layer)
                if group then
                    self:CollectCharacters(moho, group, characters, firstFrame, lastFrame)
                end
            end
        end
    end
end

function GH_Switch_Character:CurrentCharacter(layer)
    local character = nil
    while layer do
        if layer:LayerType() == MOHO.LT_BONE then
            character = layer
        end
        layer = layer:Parent()
    end
    return character
end

function GH_Switch_Character:Run(moho)
    if not moho.document then
        return
    end

    -- Rebuild on every activation; never retain layers across documents.
    local characters = {}
    local firstFrame = math.max(1, moho.frame - 50)
    local lastFrame = moho.frame + 50
    self:CollectCharacters(moho, moho.document, characters, firstFrame, lastFrame)
    if #characters == 0 then
        return
    end

    local nextIndex = 1
    local current = self:CurrentCharacter(moho.layer)
    if current then
        -- UUID comparison also works when Moho returns different Lua wrappers.
        local currentUUID = current:UUID()
        for i, character in ipairs(characters) do
            if character:UUID() == currentUUID then
                nextIndex = (i % #characters) + 1
                break
            end
        end
    end

    local target = characters[nextIndex]
    moho:SetSelLayer(target, false, false)
    moho:ShowLayerInLayersPalette(target)
    moho:UpdateUI()
    MOHO.Redraw()
end