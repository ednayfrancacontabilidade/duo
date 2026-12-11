-- **************************************************
-- Script: CZ_BlurOut
-- Version: 1.2
-- Description:
-- Transition from Blur to Clear (Blur Out)
-- Chuyển đổi từ Mờ sang Rõ
--
-- How to use / Cách sử dụng:
-- 1. Move the timeline to the frame where the transition ends.
--    (Di chuyển thanh thời gian đến frame bạn muốn kết thúc hiệu ứng.)
-- 2. Select one or multiple layers.
--    (Chọn một hoặc nhiều layer.)
-- 3. Run the script to create keys from Blur to Clear.
--    (Chạy script để tạo key chuyển từ Mờ dần sang Rõ.)
--
-- Author: CongZ
-- License: Free for personal and educational use
-- **************************************************

ScriptName = "CZ_BLUROUT"

CZ_BLUROUT = {}

function CZ_BLUROUT:Name()
	return "Blur Out"
end

function CZ_BLUROUT:Version()
	return "1.2"
end

function CZ_BLUROUT:Description()
	return "Transition from Blur to Clear (Blur Out) - Chuyển từ Mờ sang Rõ"
end

function CZ_BLUROUT:Creator()
	return "CongZ"
end

function CZ_BLUROUT:UILabel()
	return "Blur Out"
end

function CZ_BLUROUT:Run(moho)
	-- Khởi tạo biến Setting CZ nếu chưa có
	if CZ_BlurSettings == nil then CZ_BlurSettings = {} end

	-- Đọc setting
	if CZ_BlurSettings.FadeOutOffset == nil then CZ_BlurSettings.FadeOutOffset = 10 end
	if CZ_BlurSettings.FadeOutOffset < 1 then CZ_BlurSettings.FadeOutOffset = 1 end
	if CZ_BlurSettings.BlurRadius == nil then CZ_BlurSettings.BlurRadius = 5 end
	
	moho.document:SetDirty()
	moho.document:PrepUndo(moho.layer)

	local doc = moho.document
	for i=0,doc:CountSelectedLayers()-1 do
		local layer = doc:GetSelectedLayer(i)
		moho:SetSelLayer(layer,true,false)
		
		layer:SetAnimatedLayerEffects(true)
		
		local currentFrame = moho.layerFrame
		local targetFrame = currentFrame + CZ_BlurSettings.FadeOutOffset
		local targetBlur = moho:PixelToDoc(CZ_BlurSettings.BlurRadius)
		
		-- Key 1: Mờ tại frame hiện tại (Blur = targetBlur)
		layer.fBlur:AddKey(currentFrame)
		layer.fBlur:SetValue(currentFrame, targetBlur)

		-- Key 2: Rõ tại frame tương lai (Blur = 0)
		layer.fBlur:AddKey(targetFrame)
		layer.fBlur:SetValue(targetFrame, 0)
	end
end