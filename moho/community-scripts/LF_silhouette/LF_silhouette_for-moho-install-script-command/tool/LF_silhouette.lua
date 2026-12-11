-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "LF_silhouette"

-- **************************************************
-- General information about this script
-- **************************************************

LF_silhouette = {}

function LF_silhouette:Name()
	return "LF_Silhouette"
end

function LF_silhouette:Version()
	return "3.4 [multi-layer]"
end

function LF_silhouette:Description()
	return "This is a tool to help you see the silhouette of the character with automatic bone layer selection"
end

function LF_silhouette:Creator()
	return "Luca França, Eugene Babich (huge thank you!)"
end

function LF_silhouette:UILabel()
	return "LF_Silhouette"
end

-- **************************************************
-- Persistent storage for wireframe state
-- Armazenamento persistente para o estado do wireframe
-- **************************************************
LF_silhouette.wireframeState = nil

-- **************************************************
-- Helper: Identify the correct target layer (Bone or Group)
-- without changing the selection.
-- **************************************************
function LF_silhouette:FindTargetLayer(layer)
	local layerParentBone = layer:ControllingBoneLayer()

	if layerParentBone then
		return layerParentBone
	else
		local largestGroupLayer = nil
		local currentLayer = layer

		while currentLayer do
			local parent = currentLayer:Parent()
			if parent then
				if parent:LayerType() == MOHO.LT_BONE then
					return parent
				elseif parent:LayerType() == MOHO.LT_GROUP then
					if largestGroupLayer == nil or parent:CountLayers() > largestGroupLayer:CountLayers() then
						largestGroupLayer = parent
					end
				end
				currentLayer = parent
			else
				break
			end
		end

		if largestGroupLayer then
			return largestGroupLayer
		end
	end

	return layer -- Fallback to original layer
end

-- **************************************************
-- Main Silhouette Functionality
-- **************************************************
function LF_silhouette:Run(moho)
	-- Tratamento de erro inicial: Verifica integridade do ambiente
	if not moho or not moho.view or not moho.document then
		return
	end

	local doc = moho.document

	-- **************************************************
	-- 1. Verificação explícita do estado "show curves"
	-- **************************************************
	-- Obtém as flags de qualidade atuais da visualização
	local currentFlags = moho.view:QualityFlags()
	-- Determina se o wireframe está visível neste exato momento
	local isWireframeOn = MOHO.hasbit(currentFlags, MOHO.LDQ_WIREFRAME)

	-- **************************************************
	-- 2. Collect Unique Target Layers
	-- **************************************************
	local targetLayers = {}
	local targetLayersSet = {} -- For uniqueness check
	local count = moho.document:CountSelectedLayers()

	for i = 0, count - 1 do
		local layer = moho.document:GetSelectedLayer(i)
		local target = self:FindTargetLayer(layer)

		-- Use the layer's memory address or UUID (if available) as key for uniqueness.
		-- Since we don't have UUIDs readily without extra calls, we'll use the object itself as key if Lua allows,
		-- or rely on a simple linear check if the list is small.
		-- Moho Lua userdata can be used as table keys.
		if not targetLayersSet[target] then
			targetLayersSet[target] = true
			table.insert(targetLayers, target)
		end
	end

	if #targetLayers == 0 then return end

	-- Prepara Undo
	doc:PrepUndo(moho.layer, true) -- Prep undo for the user's primary selection interaction

	-- Operate only on frame 0 (non-animatable)
	local frame = 0

	-- **************************************************
	-- 3. Determine Goal State (Toggle based on Primary Target)
	-- **************************************************
	-- We use the primary selected layer (moho.layer) to decide if we are turning ON or OFF.
	-- If the primary is ON, we turn EVERYTHING OFF.
	-- If the primary is OFF, we turn EVERYTHING ON.
	local primaryTarget = self:FindTargetLayer(moho.layer)
	local makeSilhouette = true -- Default to turning ON

	if primaryTarget.fLayerColorOn ~= nil then
		local currentState = primaryTarget.fLayerColorOn:GetValue(frame)
		makeSilhouette = not currentState -- Toggle logic
	end

	-- **************************************************
	-- 4. Apply Silhouette State to All Targets
	-- **************************************************

	-- Global Logic for Wireframe State Preservation
	if makeSilhouette then
		-- Activation Phase
		-- Only save state if it's not already saved (to avoid overwriting with 'false' during repeated calls)
		if self.wireframeState == nil then
			self.wireframeState = isWireframeOn
		end

		-- Turn off wireframe if it's on
		if isWireframeOn then
			moho.view:SetQualityFlags(currentFlags - MOHO.LDQ_WIREFRAME)
		end
	else
		-- Deactivation Phase
		-- Wireframe restoration logic is moved to the end or handled if ALL are turning off?
		-- Actually, since we apply to all, we treat it as a batch.

		-- Restore wireframe based on saved state
		if self.wireframeState == true then
			if not isWireframeOn then
				moho.view:SetQualityFlags(currentFlags + MOHO.LDQ_WIREFRAME)
			end
		end
		-- Reset saved state
		self.wireframeState = nil
	end

	-- Apply to each layer
	for _, layer in ipairs(targetLayers) do
		if layer.fLayerColorOn ~= nil then
			doc:PrepUndo(layer, true) -- Individual undo prep for modified layers

			if makeSilhouette then
				-- Enable Silhouette
				layer.fLayerColorOn:SetValue(frame, true)
				local black = LM.ColorVector:new_local()
				black.r = 0
				black.g = 0
				black.b = 0
				black.a = 255
				layer.fLayerColor:SetValue(frame, black)
			else
				-- Disable Silhouette
				layer.fLayerColorOn:SetValue(frame, false)
			end
			layer:UpdateCurFrame()
		end
	end

	-- **************************************************
	-- 5. Selection Logic
	-- **************************************************
	-- If we only found ONE target layer (e.g. user selected multiple vectors inside one bone),
	-- we switch selection to that bone to be helpful (original behavior).
	-- If we found MULTIPLE targets (e.g. user selected multiple bones),
	-- we KEEP the selection as is to avoid annoying the user.
	if #targetLayers == 1 then
		moho:SetSelLayer(targetLayers[1])
	end

	-- Force immediate view update
	doc:SetDirty(true)
	moho.view:DrawMe()

	-- Refresh UI and viewport
	moho:UpdateUI()
end