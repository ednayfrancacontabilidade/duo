-- **************************************************
-- Script: CZ_BlurIn
-- Version: 1.2
-- Description:
-- Transition from Clear to Blur (Blur In)
-- Chuyển đổi từ Rõ sang Mờ
--
-- How to use / Cách sử dụng:
-- 1. Move the timeline to the frame where the transition starts.
--    (Di chuyển thanh thời gian đến frame bắt đầu chuyển cảnh.)
-- 2. Select one or multiple layers.
--    (Chọn một hoặc nhiều layer.)
-- 3. Run the script to create keys from Clear to Blur.
--    (Chạy script để tạo key chuyển từ Rõ dần sang Mờ.)
--
-- Author: CongZ
-- License: Free for personal and educational use
-- **************************************************

ScriptName = "CZ_BLURIN"

CZ_BLURIN = {}

function CZ_BLURIN:Name()
	return "Blur In"
end

function CZ_BLURIN:Version()
	return "1.2"
end

function CZ_BLURIN:Description()
	return "Transition from Clear to Blur (Blur In) - Chuyển từ Rõ sang Mờ"
end

function CZ_BLURIN:Creator()
	return "CongZ"
end

function CZ_BLURIN:UILabel()
	return "Blur In"
end

function CZ_BLURIN:Run(moho)
	-- Khởi tạo biến Setting CZ nếu chưa có
	if CZ_BlurSettings == nil then CZ_BlurSettings = {} end

	-- Đọc setting
	if CZ_BlurSettings.FadeInOffset == nil then CZ_BlurSettings.FadeInOffset = 10 end
	if CZ_BlurSettings.FadeInOffset < 1 then CZ_BlurSettings.FadeInOffset = 1 end
	if CZ_BlurSettings.BlurRadius == nil then CZ_BlurSettings.BlurRadius = 5 end

	moho.document:SetDirty()
	moho.document:PrepUndo(moho.layer)

	local doc = moho.document

	for i = 0, doc:CountSelectedLayers() - 1 do
		local layer = doc:GetSelectedLayer(i)
		moho:SetSelLayer(layer, true, false)

		layer:SetAnimatedLayerEffects(true)

		local currentFrame = moho.layerFrame
		local targetFrame = currentFrame + CZ_BlurSettings.FadeInOffset
		local targetBlur = moho:PixelToDoc(CZ_BlurSettings.BlurRadius)

		-- Key 1: Rõ tại frame hiện tại (Blur = 0)
		layer.fBlur:AddKey(currentFrame)
		layer.fBlur:SetValue(currentFrame, 0)

		-- Key 2: Mờ tại frame tương lai (Blur = targetBlur)
		layer.fBlur:AddKey(targetFrame)
		layer.fBlur:SetValue(targetFrame, targetBlur)
	end
end