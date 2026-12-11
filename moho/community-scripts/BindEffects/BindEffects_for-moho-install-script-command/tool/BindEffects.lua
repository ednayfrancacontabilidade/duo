-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "Mo_BindEffects" -- Provide Moho with the name of this script object

-- **************************************************
-- General information about this script
-- **************************************************

Mo_BindEffects = {} -- a table that will be used by Moho 

function Mo_BindEffects:Name()
	return self:Localize('UILabel')
end

function Mo_BindEffects:Version()
	return "1.0" -- typically a text string that is of the form nn.n
end

function Mo_BindEffects:UILabel()
	return self:Localize('UILabel')
end

function Mo_BindEffects:Creator()
	return "Hossein Alinaghipoor aka Modelman"
end

function Mo_BindEffects:Description()
	return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function Mo_BindEffects:IsRelevant(moho)
    --     code to determine if the tool is relevant or not (i.e. will it appear in the tools window at all?)
        return true
    end
    
function Mo_BindEffects:IsEnabled(moho)
--     code to determine if enabled (i.e. will the tool be active)  or not  (i.e. inactive with its icon greyed out)
    return true
end

-- **************************************************
-- Recurring Values
-- **************************************************

Mo_BindEffects.checkPos_def = true
Mo_BindEffects.checkPos_loaded = Mo_BindEffects.checkPos_def
Mo_BindEffects.checkPos_str = "Mo_BindEffects.checkPos_loaded"

Mo_BindEffects.checkRot_def = true
Mo_BindEffects.checkRot_loaded = Mo_BindEffects.checkRot_def
Mo_BindEffects.checkRot_str = "Mo_BindEffects.checkRot_loaded"

Mo_BindEffects.checkSc_def = true
Mo_BindEffects.checkSc_loaded = Mo_BindEffects.checkSc_def
Mo_BindEffects.checkSc_str = "Mo_BindEffects.checkSc_loaded"

-- **************************************************
-- Prefs
-- **************************************************

function Mo_BindEffects:SavePrefs(prefs)
    prefs:SetBool(self.checkPos_str, self.checkPos_loaded)
    prefs:SetBool(self.checkRot_str, self.checkRot_loaded)
    prefs:SetBool(self.checkSc_str, self.checkSc_loaded)
end

function Mo_BindEffects:LoadPrefs(prefs)
    self.checkPos_loaded = prefs:GetBool(self.checkPos_str, self.checkPos_def)
    self.checkRot_loaded = prefs:GetBool(self.checkRot_str, self.checkRot_def)
    self.checkSc_loaded = prefs:GetBool(self.checkSc_str, self.checkSc_def)
end

function Mo_BindEffects:ResetPrefs() 
    self.checkPos_loaded = self.checkPos_def
    self.checkRot_loaded = self.checkRot_def
    self.checkSc_loaded = self.checkSc_def
end

-- **************************************************
-- Dialog
-- **************************************************

local Mo_BindEffectsDialog = {}

function Mo_BindEffectsDialog:new(moho)
    local d = LM.GUI.SimpleDialog(Mo_BindEffects:Localize('UILabel'),  Mo_BindEffectsDialog)
	local l = d:GetLayout()
    local current_msg = MOHO.MSG_BASE
    local function msgnew ()
		current_msg=current_msg+1
		return current_msg
	end

    l:PushV()

    d.checkPos_msg = current_msg
    d.checkPos = LM.GUI.CheckBox(Mo_BindEffects:Localize('Position'), current_msg)
    d.checkPos:SetValue(Mo_BindEffects.checkPos_loaded)
    l:AddChild(d.checkPos, LM.GUI.ALIGN_LEFT)

    d.checkRot_msg = msgnew()
    d.checkRot = LM.GUI.CheckBox(Mo_BindEffects:Localize('Rotation'), current_msg)
    d.checkRot:SetValue(Mo_BindEffects.checkRot_loaded)
    l:AddChild(d.checkRot, LM.GUI.ALIGN_LEFT)

    d.checkSc_msg = msgnew()
    d.checkSc = LM.GUI.CheckBox(Mo_BindEffects:Localize('Scale'), current_msg)
    d.checkSc:SetValue(Mo_BindEffects.checkSc_loaded)
    l:AddChild(d.checkSc, LM.GUI.ALIGN_LEFT)

    l:Pop()
    d.buttonReset_msg = msgnew()
	d.buttonReset = LM.GUI.Button(Mo_BindEffects:Localize("Check All"), current_msg)
	l:AddChild(d.buttonReset, LM.GUI.ALIGN_LEFT)
    l:PushH()
    return d
end 

function Mo_BindEffectsDialog:UpdateWidgets(moho)
    self.checkPos:SetValue(Mo_BindEffects.checkPos_loaded)
    self.checkRot:SetValue(Mo_BindEffects.checkRot_loaded)
    self.checkSc:SetValue(Mo_BindEffects.checkSc_loaded)
end

function Mo_BindEffectsDialog:OnOK(moho)
    Mo_BindEffects.checkPos_loaded = self.checkPos:Value() 
    Mo_BindEffects.checkRot_loaded = self.checkRot:Value() 
    Mo_BindEffects.checkSc_loaded = self.checkSc:Value() 
end

function Mo_BindEffectsDialog:HandleMessage(msg)
    if msg == self.buttonReset_msg then 
        self.checkPos:SetValue(Mo_BindEffects.checkPos_def)
        self.checkRot:SetValue(Mo_BindEffects.checkRot_def)
        self.checkSc:SetValue(Mo_BindEffects.checkSc_def)
        -- ALSO update the loaded values so they persist even if cancelled
        Mo_BindEffects.checkPos_loaded = Mo_BindEffects.checkPos_def
        Mo_BindEffects.checkRot_loaded = Mo_BindEffects.checkRot_def
        Mo_BindEffects.checkSc_loaded = Mo_BindEffects.checkSc_def
    elseif msg == self.checkPos_msg then
        Mo_BindEffects.checkPos_loaded = self.checkPos:Value()
    elseif msg == self.checkRot_msg then 
        Mo_BindEffects.checkRot_loaded = self.checkRot:Value()
    elseif msg == self.checkSc_msg then
        Mo_BindEffects.checkSc_loaded = self.checkSc:Value()
    end
end

-- **************************************************
-- The guts of this script
-- **************************************************

function Mo_BindEffects:Run(moho)
    local d = Mo_BindEffectsDialog:new(moho)
	if (d:DoModal() == LM.GUI.MSG_CANCEL) then
		return
	end
    
    moho.document:SetDirty()
    moho.document:PrepUndo(nil)
    
    local layer = moho.layer
    if layer:LayerType() == MOHO.LT_VECTOR and (
        Mo_BindEffects.checkPos_loaded == true or
        Mo_BindEffects.checkRot_loaded == true or
        Mo_BindEffects.checkSc_loaded == true
    )then 
        local vec = moho:LayerAsVector(layer)
        local mesh = vec:Mesh()
        local meshcount = mesh:CountPoints()
        if mesh and meshcount>0 then
            local shapeCount = mesh:CountShapes()
            if shapeCount > 0 then 
                local function angle_diff(a, b)
                    return (b - a + math.pi) % (2 * math.pi) - math.pi
                end
                
                local function copyInterp(thechannel,thewhen)
                    local interp = MOHO.InterpSetting:new_local()
                    thechannel:GetKeyInterp(thewhen, interp)
                    return interp
                end 

                local function applyattach(shapeNum)
                    local shape = mesh:Shape(shapeNum)
                    if shape:HasPositionDependentStyles() then
                        local efChannelPos = shape.fEffectOffset
                        local efChannelRot = shape.fEffectRotation
                        local efChannelSc = shape.fEffectScale
                        local efx = efChannelPos:GetValue(0).x
                        local efy = efChannelPos:GetValue(0).y
                        local efRot = efChannelRot:GetValue(0)
                        local efSc = efChannelSc:GetValue(0)
                        
                        efChannelPos:Clear()
                        efChannelRot:Clear()
                        efChannelSc:Clear()
                        local shapeCountPoints = shape:CountPoints()
                        local pointIdInMesh1 = shape:GetPoint(0)
                        local p1 = mesh:Point(pointIdInMesh1)
                        local points = {}
                        for pid = 0, shapeCountPoints - 1 do
                            local pShapeId = shape:GetPoint(pid)
                            local thep = mesh:Point(pShapeId)
                            points[#points + 1] = thep
                            --allow user to select a reference point themselves
                            if thep.fSelected == true then 
                                p1= thep 
                            end
                        end

                        local function getCenter(frame)
                            local pCentre = LM.Vector2:new_local()
                            local count = 0
                        
                            for _, pt in ipairs(points) do
                                local pos = pt.fAnimPos:GetValue(frame)
                                pCentre.x = pCentre.x + pos.x
                                pCentre.y = pCentre.y + pos.y
                                count = count + 1
                            end
                        
                            if count > 0 then
                                pCentre.x = pCentre.x / count
                                pCentre.y = pCentre.y / count
                            end
                        
                            return pCentre
                        end                          

                        local baseCenter = getCenter(0)
                        local xCenter = baseCenter.x
                        local yCenter = baseCenter.y  
                        local channelPos1 = p1.fAnimPos
                        local basePos1 = channelPos1:GetValue(0)
                        local x1 = basePos1.x
                        local y1 = basePos1.y
                        local baseAngle = math.atan2(yCenter - y1, xCenter - x1)
                        
                        -- Calculate base distance for scale
                        local baseDistance = math.sqrt((xCenter - x1)^2 + (yCenter - y1)^2)

                        -- Collect all keyframe times including time 0
                        local keyTimes = {0}
                        for i = 0, channelPos1:CountKeys() - 1 do
                            local when = channelPos1:GetKeyWhen(i)
                            if when ~= 0 then
                                table.insert(keyTimes, when)
                            end
                        end
                        table.sort(keyTimes)

                        local prevAngle = baseAngle
                        local totalRotation = 0

                        for _, when in ipairs(keyTimes) do
                            local pos1Now = channelPos1:GetValue(when)
                            local xnow1 = pos1Now.x
                            local ynow1 = pos1Now.y
                            local centerNow = getCenter(when)
                            local xCenterNow = centerNow.x
                            local yCenterNow = centerNow.y
                            
                            local currentAngle = math.atan2(yCenterNow - ynow1, xCenterNow - xnow1)
                            local diff = angle_diff(prevAngle, currentAngle)
                            totalRotation = totalRotation + diff

                            -- Set rotation
                            if Mo_BindEffects.checkRot_loaded==true then
                                efChannelRot:SetValue(when, efRot + totalRotation)
                                efChannelRot:SetKeyInterp(when, copyInterp(channelPos1,when))
                            end
                            
                            -- Calculate scale based on distance change
                            local currentDistance = math.sqrt((xCenterNow - xnow1)^2 + (yCenterNow - ynow1)^2)
                            local scaleFactor = (baseDistance > 0) and (currentDistance / baseDistance) or 1
                            if Mo_BindEffects.checkSc_loaded==true then
                                efChannelSc:SetValue(when, efSc * scaleFactor)
                                efChannelSc:SetKeyInterp(when, copyInterp(channelPos1,when))
                            end

                            -- Calculate position offset
                            local cosR = math.cos(totalRotation)
                            local sinR = math.sin(totalRotation)
                            local rx = efx * cosR - efy * sinR
                            local ry = efx * sinR + efy * cosR

                            local valPos = LM.Vector2:new_local()
                            valPos.x = rx * scaleFactor + (xCenterNow - xCenter)
                            valPos.y = ry * scaleFactor + (yCenterNow - yCenter)
                            if Mo_BindEffects.checkPos_loaded==true then 
                                efChannelPos:SetValue(when, valPos)
                                efChannelPos:SetKeyInterp(when, copyInterp(channelPos1,when))
                            end 

                            prevAngle = currentAngle
                        end
                    end
                end

                for s = 0, shapeCount - 1 do 
                    applyattach(s)
                end 
            end
        end
    end
end

function Mo_BindEffects:Localize(text)
    local phrase = {}
    -- English
    phrase['UILabel'] = 'Bind Effects...'
    phrase['Description'] = 'Binds effects to shapes'
    phrase['Position'] = 'Position'
    phrase['Rotation'] = 'Rotation'
    phrase['Scale'] = 'Scale'
    phrase['Check All'] = 'Check All'
    local fileWord = MOHO.Localize("/Menus/File/File=File")
    if fileWord == 'ملف' then
        -- Arabic
        phrase['UILabel'] = 'ربط التأثيرات...'
        phrase['Description'] = 'يربط التأثيرات بالأشكال'
        phrase['Position'] = 'الموضع'
        phrase['Rotation'] = 'الدوران'
        phrase['Scale'] = 'المقياس'
        phrase['Check All'] = 'تحديد الكل'
    
    elseif fileWord == 'Dossier' then
        -- Catalan
        phrase['UILabel'] = 'Vincula els efectes...'
        phrase['Description'] = 'Vincula els efectes a les formes'
        phrase['Position'] = 'Posició'
        phrase['Rotation'] = 'Rotació'
        phrase['Scale'] = 'Escala'
        phrase['Check All'] = 'Selecciona-ho tot'

    elseif fileWord == 'Datei' then
        -- German
        phrase['UILabel'] = 'Effekte binden...'
        phrase['Description'] = 'Bindet Effekte an Formen'
        phrase['Position'] = 'Position'
        phrase['Rotation'] = 'Drehung'
        phrase['Scale'] = 'Skalierung'
        phrase['Check All'] = 'Alle auswählen'
    
    elseif fileWord == 'Archivo' then
        -- Spanish
        phrase['UILabel'] = 'Vincular efectos...'
        phrase['Description'] = 'Vincula efectos a formas'
        phrase['Position'] = 'Posición'
        phrase['Rotation'] = 'Rotación'
        phrase['Scale'] = 'Escala'
        phrase['Check All'] = 'Seleccionar todo'
    
    elseif fileWord == 'فایل' then
        -- Persian
        phrase['UILabel'] = 'اتصال افکت‌ها...'
        phrase['Description'] = 'افکت‌ها را به اشکال متصل می‌کند'
        phrase['Position'] = 'موقعیت'
        phrase['Rotation'] = 'چرخش'
        phrase['Scale'] = 'اندازه'
        phrase['Check All'] = 'انتخاب همه'

    elseif fileWord == 'Fichier' then
        -- French
        phrase['UILabel'] = 'Lier les effets...'
        phrase['Description'] = 'Lie les effets aux formes'
        phrase['Position'] = 'Position'
        phrase['Rotation'] = 'Rotation'
        phrase['Scale'] = 'Échelle'
        phrase['Check All'] = 'Tout cocher'
    
    elseif fileWord == 'फ़ाइल' then
        -- Hindi
        phrase['UILabel'] = 'इफेक्ट्स जोड़ें...'
        phrase['Description'] = 'इफेक्ट्स को आकृतियों से जोड़ता है'
        phrase['Position'] = 'स्थिति'
        phrase['Rotation'] = 'घूर्णन'
        phrase['Scale'] = 'स्केल'
        phrase['Check All'] = 'सभी चुनें'
    
    elseif fileWord == 'ファイル' then
        -- Japanese
        phrase['UILabel'] = 'エフェクトをバインド...'
        phrase['Description'] = 'エフェクトをシェイプにバインドします'
        phrase['Position'] = '位置'
        phrase['Rotation'] = '回転'
        phrase['Scale'] = 'スケール'
        phrase['Check All'] = 'すべて選択'
    
    elseif fileWord == '파일' then
        -- Korean
        phrase['UILabel'] = '효과 연결...'
        phrase['Description'] = '효과를 도형에 연결합니다'
        phrase['Position'] = '위치'
        phrase['Rotation'] = '회전'
        phrase['Scale'] = '크기'
        phrase['Check All'] = '전체 선택'
    
    elseif fileWord == 'Arquivo' then
        -- Portuguese
        phrase['UILabel'] = 'Vincular efeitos...'
        phrase['Description'] = 'Vincula efeitos às formas'
        phrase['Position'] = 'Posição'
        phrase['Rotation'] = 'Rotação'
        phrase['Scale'] = 'Escala'
        phrase['Check All'] = 'Selecionar tudo'
    
    elseif fileWord == 'Файл' then
        -- Russian
        phrase['UILabel'] = 'Привязать эффекты...'
        phrase['Description'] = 'Привязывает эффекты к формам'
        phrase['Position'] = 'Позиция'
        phrase['Rotation'] = 'Вращение'
        phrase['Scale'] = 'Масштаб'
        phrase['Check All'] = 'Выбрать все'
    
    elseif fileWord == 'Dosya' then
        -- Turkish
        phrase['UILabel'] = 'Efektleri bağla...'
        phrase['Description'] = 'Efektleri şekillere bağlar'
        phrase['Position'] = 'Konum'
        phrase['Rotation'] = 'Dönme'
        phrase['Scale'] = 'Ölçek'
        phrase['Check All'] = 'Hepsini seç'
    
    elseif fileWord == '文件' then
        -- Chinese
        phrase['UILabel'] = '绑定效果...'
        phrase['Description'] = '将效果绑定到形状'
        phrase['Position'] = '位置'
        phrase['Rotation'] = '旋转'
        phrase['Scale'] = '缩放'
        phrase['Check All'] = '全选'
    end    
    
    return phrase[text]
end