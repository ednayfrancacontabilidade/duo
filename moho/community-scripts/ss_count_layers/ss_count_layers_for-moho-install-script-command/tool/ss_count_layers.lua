-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************
ScriptName = "SS_CountLayers"

-- **************************************************
-- General information about this script
-- **************************************************

SS_CountLayers = {}
SS_CountLayers.BASE_STR = MOHO.MSG_BASE

function SS_CountLayers:Name()
    return "Count Layers"
end

function SS_CountLayers:Version()
    return "1.0"
end

function SS_CountLayers:Description()
    return "Count Layers"
end

function SS_CountLayers:Creator()
    return "Sam Cogheil (SimplSam)"
end

function SS_CountLayers:UILabel()
    return "Count Layers"
end

function SS_CountLayers:IsEnabled(moho)

end

-- **************************************************
-- The guts of this script
-- **************************************************

function SS_CountLayers:Run(moho)

    local function printf(...)
        print(string.format(...))
    end

    local typeCount          = {}
    local MOHO_LT_SWITCH_FBF = MOHO.LT_SWITCH + 100
    local LAYER_TYPES        = {
        [MOHO.LT_UNKNOWN]    = "Unknown",
        [MOHO.LT_VECTOR]     = "Vector",
        [MOHO.LT_IMAGE]      = "Image",
        [MOHO.LT_GROUP]      = "Group",
        [MOHO.LT_BONE]       = "Bone",
        [MOHO.LT_SWITCH]     = "Switch",
        [MOHO.LT_PARTICLE]   = "Particle",
        [MOHO.LT_NOTE]       = "Note",
        [MOHO.LT_3D]         = "3D",
        [MOHO.LT_AUDIO]      = "Audio",
        [MOHO.LT_PATCH]      = "Patch",
        [MOHO.LT_TEXT]       = "Text",
        [MOHO_LT_SWITCH_FBF] = "Switch FBF",
    }

    -- Set default value for any new unknown layer types
    setmetatable(LAYER_TYPES, {
        __index = function()
            return "* New/Unknown"
        end
    })

    -- Zero layer type counts
    for layerType, _ in pairs(LAYER_TYPES) do
        typeCount[layerType] = 0
    end

    local layersTopCount         = 0
    local totalLayerCount        = 0
    local totalPointCount        = 0
    local totalBoneCount         = 0
    local totalShapeCount        = 0
    local thisLayerCount         = 0
    local selectedBoneCount      = 0
    local selectedPointCount     = 0
    local selectedShapeCount     = 0
    local selectedImageCount     = 0
    local selectedVecLayerCount  = 0
    local selectedBoneLayerCount = 0
    local selectedLayerType      = -1

    local mohodoc                = moho.document
    local thisLayer              = moho.layer

    ----------------------------------
    -- COUNT
    ----------------------------------

    local function CountSubLayers(moho, subLayer)
        if subLayer == thisLayer then
            thisLayerCount         = totalLayerCount
            selectedPointCount     = totalPointCount
            selectedBoneCount      = totalBoneCount
            selectedShapeCount     = totalShapeCount
            selectedImageCount     = typeCount[MOHO.LT_IMAGE]
            selectedVecLayerCount  = typeCount[MOHO.LT_VECTOR]
            selectedBoneLayerCount = typeCount[MOHO.LT_BONE] + typeCount[MOHO.LT_SWITCH] + typeCount[MOHO_LT_SWITCH_FBF]
        end

        totalLayerCount = totalLayerCount + 1
        local subLayerType = subLayer:LayerType()
        if subLayerType == MOHO.LT_SWITCH and moho:LayerAsSwitch(subLayer):IsFBFLayer() then
            subLayerType = MOHO_LT_SWITCH_FBF
        end

        typeCount[subLayerType] = typeCount[subLayerType] + 1
        if subLayer:IsGroupType() then
            local skel = moho:LayerAsBone(subLayer) and moho:LayerAsBone(subLayer):Skeleton()
            if skel then
                totalBoneCount = totalBoneCount + skel:CountBones()
            end
        elseif subLayerType == MOHO.LT_VECTOR then
            totalPointCount = totalPointCount + moho:LayerAsVector(subLayer):Mesh():CountPoints()
            totalShapeCount = totalShapeCount + moho:LayerAsVector(subLayer):Mesh():CountShapes()
        end

        local groupLayer = moho:LayerAsGroup(subLayer)
        if groupLayer then
            for j = 0, groupLayer:CountLayers() - 1 do
                CountSubLayers(moho, groupLayer:Layer(j)) -- Recurse
            end
        end

        if subLayer == thisLayer then
            thisLayerCount         = totalLayerCount - thisLayerCount
            selectedPointCount     = totalPointCount - selectedPointCount
            selectedBoneCount      = totalBoneCount - selectedBoneCount
            selectedShapeCount     = totalShapeCount - selectedShapeCount
            selectedLayerType      = subLayerType
            selectedImageCount     = typeCount[MOHO.LT_IMAGE] - selectedImageCount
            selectedVecLayerCount  = (typeCount[MOHO.LT_VECTOR]) - selectedVecLayerCount
            selectedBoneLayerCount = (typeCount[MOHO.LT_BONE] + typeCount[MOHO.LT_SWITCH] + typeCount[MOHO_LT_SWITCH_FBF]) - selectedBoneLayerCount
        end
    end

    layersTopCount = mohodoc:CountLayers()
    for i = 0, layersTopCount - 1 do
        CountSubLayers(moho, mohodoc:Layer(i)) -- Recurse
    end

    ----------------------------------
    -- REPORT
    ----------------------------------

    printf("\n--------------- Count Layers:  %s ---------------", mohodoc:Name():gsub("%.%w+$", ""))

    local typeCountSorted = {}
    for layerType, layerCount in pairs(typeCount) do
        table.insert(typeCountSorted, { type = LAYER_TYPES[layerType], count = layerCount })
    end

    if #typeCountSorted > 0 then
        printf("Layer Types:")
        table.sort(typeCountSorted, function(a, b) return a.type < b.type end)
        for _, val in pairs(typeCountSorted) do
            if val.count > 0 then
                printf("  %s:  %d", val.type, val.count)
            end
        end
    end

    printf("Selected layer [%s]:  %s", LAYER_TYPES[selectedLayerType], thisLayer:Name())

    if thisLayer:IsGroupType() then
        printf("  layers:  %d", thisLayerCount - 1)
    end
    if (selectedLayerType == MOHO.LT_BONE) or
        ((thisLayer:IsBoneType() or selectedBoneLayerCount > 0) and selectedBoneCount > 0) then
        printf("  bones:  %d", selectedBoneCount)
    end
    if (thisLayer:IsGroupType() and selectedImageCount > 0) then
        printf("  images:  %d", selectedImageCount)
    end
    if (selectedLayerType == MOHO.LT_VECTOR) or (selectedVecLayerCount > 0) then
        printf("  shapes:  %d", selectedShapeCount)
        printf("  points:  %d", selectedPointCount)
    end

    printf("Totals:")
    printf("  Layers:  %d", totalLayerCount)
    printf("  Bones:  %d", totalBoneCount)
    printf("  Images:  %d", typeCount[MOHO.LT_IMAGE])
    printf("  Shapes:  %d", totalShapeCount)
    printf("  Points:  %d", totalPointCount)

end