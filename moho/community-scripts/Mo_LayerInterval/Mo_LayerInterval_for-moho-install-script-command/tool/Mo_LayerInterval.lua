-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "Mo_LayerInterval" -- Provide Moho with the name of this script object

-- **************************************************
-- General information about this script
-- **************************************************

Mo_LayerInterval = {} -- a table that will be used by Moho 

function Mo_LayerInterval:Name()
	return self:Localize('UILabel')
end

function Mo_LayerInterval:Version()
	return "1.0" -- typically a text string that is of the form nn.n
end

function Mo_LayerInterval:UILabel()
	return self:Localize('UILabel')
end

function Mo_LayerInterval:Creator()
	return "Hossein Alinaghipoor aka Modelman"
end

function Mo_LayerInterval:Description()
	return self:Localize('Description')
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function Mo_LayerInterval:IsRelevant(moho)
--     code to determine if the tool is relevant or not (i.e. will it appear in the tools window at all?)
    return true
end

function Mo_LayerInterval:IsEnabled(moho)
--     code to determine if enabled (i.e. will the tool be active)  or not  (i.e. inactive with its icon greyed out)
    return true
end

-- **************************************************
-- Recurring Values
-- **************************************************

Mo_LayerInterval.menuIntv_def  = "2"
Mo_LayerInterval.menuIntv_loaded = Mo_LayerInterval.menuIntv_def
Mo_LayerInterval.menuIntv_str = "Mo_LayerInterval.menuIntv_loaded"

Mo_LayerInterval.checknest_def = true
Mo_LayerInterval.checknest_loaded = Mo_LayerInterval.checknest_def
Mo_LayerInterval.checknest_str = "Mo_LayerInterval.checknest_loaded"

Mo_LayerInterval.checkref_def = true
Mo_LayerInterval.checkref_loaded = Mo_LayerInterval.checkref_def
Mo_LayerInterval.checkref_str = "Mo_LayerInterval.checkref_loaded"

Mo_LayerInterval.menuDone_def  = 1 --0 means do nothing and 1 means turn off and 2 means delete original layers
Mo_LayerInterval.menuDone_loaded = Mo_LayerInterval.menuDone_def
Mo_LayerInterval.menuDone_str = "Mo_LayerInterval.menuDone_loaded"

Mo_LayerInterval.checkAddIntv_def = true
Mo_LayerInterval.checkAddIntv_loaded = Mo_LayerInterval.checkAddIntv_def
Mo_LayerInterval.checkAddIntv_str = "Mo_LayerInterval.checkAddIntv_loaded"

Mo_LayerInterval.checkAddNum_def = true
Mo_LayerInterval.checkAddNum_loaded = Mo_LayerInterval.checkAddNum_def
Mo_LayerInterval.checkAddNum_str = "Mo_LayerInterval.checkAddNum_loaded"

function Mo_LayerInterval:GetMasterName(layername,intv_val,addnum,addintv)
	--masterGroupName
	local intervalValStr = " ("..tostring(math.floor(intv_val))..")"
	if addnum==false then
		intervalValStr=""
	end
	local ext = intervalValStr
	if addintv==true then 
		if intervalValStr == "" then 
			ext = " (intv)"
		else 
			intervalValStr=tostring(math.floor( intv_val))
			ext = " (intv:"..intervalValStr..")"
		end 
	end 
	local masterGroupName = layername..ext
	return masterGroupName
end 

-- **************************************************
-- Prefs
-- **************************************************

function Mo_LayerInterval:SavePrefs(prefs) 
    -- code to save variables between activations of the script
        prefs:SetString(self.menuIntv_str, self.menuIntv_loaded)
        prefs:SetBool(self.checknest_str, self.checknest_loaded)
        prefs:SetBool(self.checkref_str, self.checkref_loaded)
		prefs:SetInt(self.menuDone_str, self.menuDone_loaded)
        prefs:SetBool(self.checkAddIntv_str, self.checkAddIntv_loaded)
        prefs:SetBool(self.checkAddNum_str, self.checkAddNum_loaded)	
    end
    
    function Mo_LayerInterval:LoadPrefs(prefs)
    --   code to load variables
        --prefs:SetBool("Mo_LayerInterval.autoFill", self.autoFill)
        self.menuIntv_loaded = prefs:GetString(self.menuIntv_str, self.menuIntv_def)
        self.checknest_loaded = prefs:GetBool(self.checknest_str, self.checknest_def)
        self.checkref_loaded = prefs:GetBool(self.checkref_str, self.checkref_def)
		self.menuDone_loaded = prefs:GetInt(self.menuDone_str, self.menuDone_def)
        self.checkAddIntv_loaded = prefs:GetBool(self.checkAddIntv_str, self.checkAddIntv_def)
        self.checkAddNum_loaded = prefs:GetBool(self.checkAddNum_str, self.checkAddNum_def)	
    end
    
    function Mo_LayerInterval:ResetPrefs() 
    -- set variables to a default state
        self.menuIntv_loaded = self.menuIntv_def
        self.checknest_loaded = self.checknest_def
        self.checkref_loaded = self.checkref_def
		self.menuDone_loaded = self.menuDone_def
        self.checkAddIntv_loaded = self.checkAddIntv_def
        self.checkAddNum_loaded = self.checkAddNum_def
    end

-- **************************************************
-- Dialog
-- **************************************************

local Mo_LayerIntervalDialog = {}

function Mo_LayerIntervalDialog:new(moho)
	local sc = Mo_LayerInterval
	local d = LM.GUI.SimpleDialog(Mo_LayerInterval:Localize('d1'), Mo_LayerIntervalDialog)
	d.moho = moho
	local l = d:GetLayout()

	l:PushH()
	l:AddChild(LM.GUI.StaticText(Mo_LayerInterval:Localize('tx1')))

	d.menuIntv = LM.GUI.Menu(Mo_LayerInterval:Localize('menu1'))
	d.popmenuIntv = LM.GUI.PopupMenu(48)
	d.popmenuIntv:SetMenu(d.menuIntv)
	l:AddChild(d.popmenuIntv, LM.GUI.ALIGN_LEFT)

	d.menuIntv_msg_start = MOHO.MSG_BASE
	local current_msg = d.menuIntv_msg_start
	local function msgnew ()
		current_msg=current_msg+1
		return current_msg
	end
	d.menuIntv:AddItem("2", 0, current_msg)
	d.menuIntv:AddItem("3", 0, msgnew())
	d.menuIntv:AddItem("4", 0, msgnew())
	d.menuIntv:AddItem("5", 0, msgnew())
	d.menuIntv:AddItem("6", 0, msgnew())
	d.menuIntv_msg_last = current_msg
	
	d.menuIntv:SetCheckedLabel(sc.menuIntv_loaded,true)

	d.popmenuIntv:Redraw()

	l:Pop()
	l:PushV()

	d.checknest_msg = msgnew()
	d.checknest = LM.GUI.CheckBox(Mo_LayerInterval:Localize('ch1'),current_msg)
	d.checknest:SetValue(sc.checknest_loaded)
	l:AddChild(d.checknest, LM.GUI.ALIGN_LEFT)

	d.checkref_msg = msgnew()
	d.checkref = LM.GUI.CheckBox(Mo_LayerInterval:Localize('ch2'),current_msg)
	d.checkref:SetValue(sc.checkref_loaded)
	l:AddChild(d.checkref, LM.GUI.ALIGN_LEFT)

	l:PushH()
	l:AddChild(LM.GUI.StaticText(Mo_LayerInterval:Localize('tx2')))
	
	d.menuDone = LM.GUI.Menu(Mo_LayerInterval:Localize('menu2'))
	d.popmenuDone = LM.GUI.PopupMenu(210)
	d.popmenuDone:SetMenu(d.menuDone)
	l:AddChild(d.popmenuDone, LM.GUI.ALIGN_LEFT)

	d.menuDone_msg_start = msgnew()
	d.menuDone:AddItem(Mo_LayerInterval:Localize('menuDone_opt1'), 0, current_msg)
	d.menuDone:AddItem(Mo_LayerInterval:Localize('menuDone_opt2'), 0, msgnew())
	d.menuDone:AddItem(Mo_LayerInterval:Localize('menuDone_opt3'), 0, msgnew())
	d.menuDone_msg_last = current_msg

	d.menuDone:SetChecked(d.menuDone_msg_start+sc.menuDone_loaded,true)

	d.popmenuDone:Redraw()

	l:Pop()
	
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	d.checkAddIntv_msg = msgnew()
	d.checkAddIntv = LM.GUI.CheckBox(Mo_LayerInterval:Localize('ch3'),current_msg)
	d.checkAddIntv:SetValue(sc.checkAddIntv_loaded)
	l:AddChild(d.checkAddIntv, LM.GUI.ALIGN_LEFT)

	d.checkAddNum_msg = msgnew()
	d.checkAddNum = LM.GUI.CheckBox(Mo_LayerInterval:Localize('ch4'),current_msg)
	d.checkAddNum:SetValue(sc.checkAddNum_loaded)
	l:AddChild(d.checkAddNum, LM.GUI.ALIGN_LEFT)

	local mname = Mo_LayerInterval:GetMasterName(Mo_LayerInterval:Localize('tx3'),d.menuIntv:FirstCheckedLabel(),d.checkAddNum:Value(),d.checkAddIntv:Value())
	d.textName = LM.GUI.DynamicText(mname, 0)
	l:AddChild(d.textName, LM.GUI.ALIGN_LEFT)

	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:Pop()
	l:PushH()
	d.buttonReset_msg = msgnew()
	d.buttonReset = LM.GUI.Button(Mo_LayerInterval:Localize('b1'), current_msg)
	l:AddChild(d.buttonReset, LM.GUI.ALIGN_LEFT)
	l:AddPadding(85)
	return d
end

function Mo_LayerIntervalDialog:UpdateWidgets()
	self.menuIntv:UncheckAll()
	self.menuIntv:SetCheckedLabel(Mo_LayerInterval.menuIntv_loaded, true)
	self.popmenuIntv:Redraw()
	self.checknest:SetValue(Mo_LayerInterval.checknest_loaded)
	self.checkref:SetValue(Mo_LayerInterval.checkref_loaded)
	self.menuDone:UncheckAll()
	self.menuDone:SetChecked(self.menuDone_msg_start+Mo_LayerInterval.menuDone_loaded,true)
	self.popmenuDone:Redraw()
	self.checkAddIntv:SetValue(Mo_LayerInterval.checkAddIntv_loaded)
	self.checkAddNum:SetValue(Mo_LayerInterval.checkAddNum_loaded)
end

function Mo_LayerIntervalDialog:OnOK()
	Mo_LayerInterval.menuIntv_loaded = self.menuIntv:FirstCheckedLabel()
	Mo_LayerInterval.checknest_loaded = self.checknest:Value()
	Mo_LayerInterval.checkref_loaded = self.checkref:Value()
	Mo_LayerInterval.menuDone_loaded = self.menuDone:FirstChecked()
	Mo_LayerInterval.checkAddIntv_loaded = self.checkAddIntv:Value()
	Mo_LayerInterval.checkAddNum_loaded = self.checkAddNum:Value()
end

function Mo_LayerIntervalDialog:HandleMessage(msg)
	if (msg>=self.menuIntv_msg_start and msg<=self.menuIntv_msg_last)
	or (msg==self.checkAddNum_msg) 
	or (msg == self.checkAddIntv_msg) then
		--updating the layer name
		local mname = Mo_LayerInterval:GetMasterName(Mo_LayerInterval:Localize('tx3'),self.menuIntv:FirstCheckedLabel(),self.checkAddNum:Value(),self.checkAddIntv:Value())
		self.textName:SetValue(mname)
		self.textName:Redraw()
	elseif msg == self.buttonReset_msg then
		--restore defaults
		self.menuIntv:UncheckAll()
		self.menuIntv:SetCheckedLabel(Mo_LayerInterval.menuIntv_def, true)
		self.popmenuIntv:Redraw()
		self.checknest:SetValue(Mo_LayerInterval.checknest_def)
		self.checkref:SetValue(Mo_LayerInterval.checkref_def)
		self.menuDone:UncheckAll()
		self.menuDone:SetChecked(self.menuDone_msg_start+Mo_LayerInterval.menuDone_def, true)
		self.popmenuDone:Redraw()
		self.checkAddIntv:SetValue(Mo_LayerInterval.checkAddIntv_def)
		self.checkAddNum:SetValue(Mo_LayerInterval.checkAddNum_def)
		--updating the layer name
		local mname = Mo_LayerInterval:GetMasterName(Mo_LayerInterval:Localize('tx3'),self.menuIntv:FirstCheckedLabel(),self.checkAddNum:Value(),self.checkAddIntv:Value())
		self.textName:SetValue(mname)
		self.textName:Redraw()
		--save changes
		Mo_LayerInterval.menuIntv_loaded = self.menuIntv:FirstCheckedLabel()
		Mo_LayerInterval.checknest_loaded = self.checknest:Value()
		Mo_LayerInterval.checkref_loaded = self.checkref:Value()
		Mo_LayerInterval.menuDone_loaded = self.menuDone:FirstChecked()
		Mo_LayerInterval.checkAddIntv_loaded = self.checkAddIntv:Value()
		Mo_LayerInterval.checkAddNum_loaded = self.checkAddNum:Value()
	end 
end

-- **************************************************
-- The guts of this script
-- **************************************************

function Mo_LayerInterval:Run(moho)
	local d = Mo_LayerIntervalDialog:new(moho)
	if (d:DoModal() == LM.GUI.MSG_CANCEL) then
		return
	end
    moho.document:SetDirty()
    moho.document:PrepUndo(nil)

	local nesting = Mo_LayerInterval.checknest_loaded
	local activeLayer = moho.layer
	local finalActive = nil

	--store selected layers
	local selLayers = {}
	local finalLayers = {}
	for i = 0, moho.document:CountSelectedLayers()-1 do 
		local candidLayer = moho.document:GetSelectedLayer(i)
		if candidLayer:IsAncestorSelected()==false then
			table.insert(selLayers, candidLayer)
		end 
	end 

	local int = tonumber(d.menuIntv:FirstCheckedLabel())-1

	local function applyInterval (thelayer)
		--make current layer visible
		thelayer:SetVisible(true)

		--duplicate the current layer
		local layer = moho:DuplicateLayer(thelayer)
		local layerName = thelayer:Name()
		layer:SetName(layerName)

		--masterGroupName
		local masterGroupName = Mo_LayerInterval:GetMasterName(thelayer:Name(),d.menuIntv:FirstCheckedLabel(),Mo_LayerInterval.checkAddNum_loaded,Mo_LayerInterval.checkAddIntv_loaded)

		--nesting 
		local group=layer
		if nesting==true then 
			group = moho:CreateNewLayer(MOHO.LT_GROUP, false)
			moho:PlaceLayerInGroup(layer, group, true, false)
		end
		local num = 1
		group:SetName(layerName.." "..tostring(num))

		--animating current layer visibility 
		local channel = group.fVisibility
		channel:Clear()
		channel:SetValue(0, false)
		channel:SetValue(1, true)
		channel:SetValue(2, false)
		channel:SetValue(2+int, true)
		local interp = MOHO.InterpSetting:new_local()
		interp.interpMode=MOHO.INTERP_CYCLE
		interp:SetAdditiveCycle(false)
		interp.val1=int --relative
		interp.val2=-1 --absolute
		channel:SetKeyInterp(2+int, interp)

		--duplicating and shifting the layer
		local groups = {group}
		for i = 1, int do
			local g = moho:DuplicateLayer(group,Mo_LayerInterval.checkref_loaded)
			g:SetTimingOffset(-i)
			num=num+1
			g:SetName(layerName.." "..tostring(num))
			table.insert(groups, g)
		end

		--grouping the entire layers 
		local masterGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
		masterGroup:SetName(masterGroupName)
		for i = 1, #groups do
			moho:PlaceLayerInGroup(groups[i], masterGroup, true, false)
		end

		--store masterGroup for selecting
		table.insert(finalLayers, masterGroup)
		if activeLayer==thelayer then
			finalActive=masterGroup
		end

		--making the first keyframe visible so that it's only visible for the first layer 
		channel:SetValue(0, true)

		--unexpand the group 
		moho:LayerAsGroup(masterGroup):Expand(false)
	end 

	--clear selection 
	moho.document:ClearSecondarySelection()

	--apply it to all selected layers
	for i = 1, #selLayers do
        applyInterval(selLayers[i])
    end

	--turn off or delete original layers
	local done_act = Mo_LayerInterval.menuDone_loaded
	if done_act == 1 or done_act == 2 then
		for i = 1, #selLayers do
			local thisSelectedLayer = selLayers[i]
			--select original layers 
			if i==1 then 
				moho:SetSelLayer(thisSelectedLayer) 
			end
			thisSelectedLayer:SetSecondarySelection(true)
			--turn off original layers 
			if done_act == 1 then 
				selLayers[i]:SetVisible(false)
			end
		end
		--delete original layers 
		if done_act == 2 then 
			moho:DeleteMultipleLayers()
		end
		
		--selecting final groups
		if finalActive then
			moho:SetSelLayer(finalActive)
		end
		for i = 1, #finalLayers do
			finalLayers[i]:SetSecondarySelection(true)
		end
	end

	--final update
	moho:UpdateUI()
end

function Mo_LayerInterval:Localize(text)
    local phrase = {}
    -- English
    phrase['UILabel'] = 'Layer Interval...'
    phrase['Description'] = 'Applies a custom interval value to selected layers.'
	phrase['d1'] = 'Layer Interval'
    phrase['tx1'] = 'Interval:'
    phrase['menu1'] = 'Interval'
    phrase['ch1'] = 'Preserve visibility keyframes by grouping selected layers'
    phrase['ch2'] = 'Reference original layers when duplicating'
	phrase['menu2'] = 'When done'
	phrase['tx2'] = 'When done:'
	phrase['menuDone_opt1'] = 'Do nothing'
	phrase['menuDone_opt2'] = 'Hide original layers'
	phrase['menuDone_opt3'] = 'Delete original layers'
    phrase['ch3'] = 'Add "intv" to the Layer\'s name'
    phrase['ch4'] = 'Add interval value to the Layer\'s name'
    phrase['tx3'] = 'Final Name will be like: Layer Name'
	phrase['b1'] = 'Restore Defaults'

    local fileWord = MOHO.Localize("/Menus/File/File=File")

    if fileWord == 'ملف' then
        -- Arabic
        phrase['UILabel'] = 'فاصل الطبقات...'
        phrase['Description'] = 'يُطبق قيمة فاصل مخصصة على الطبقات المحددة'
		phrase['d1'] = 'فاصل الطبقات'
        phrase['tx1'] = 'الفاصل:'
        phrase['menu1'] = 'الفاصل'
        phrase['ch1'] = 'الحفاظ على مفاتيح الرؤية بتجميع الطبقات المحددة'
        phrase['ch2'] = 'الرجوع إلى الطبقات الأصلية عند النسخ'
		phrase['tx2'] = 'عند الانتهاء:'
		phrase['menu2'] = 'عند الانتهاء'
		phrase['menuDone_opt1'] = 'لا تفعل شيئًا'
		phrase['menuDone_opt2'] = 'إخفاء الطبقات الأصلية'
		phrase['menuDone_opt3'] = 'حذف الطبقات الأصلية'
        phrase['ch3'] = 'إلى اسم الطبقة "intv" إضافة'
        phrase['ch4'] = 'إضافة قيمة الفاصل إلى اسم الطبقة'
        phrase['tx3'] = 'اسم الطبقة < الاسم النهائي سيكون على هذا النحو'
		phrase['b1'] = 'استعادة الإعدادات الافتراضية'
    
    elseif fileWord == 'Dossier' then
        -- Catalan
        phrase['UILabel'] = 'Interval de capes...'
        phrase['Description'] = 'Aplica un valor d’interval personalitzat a les capes seleccionades.'
		phrase['d1'] = 'Interval de capes'
        phrase['tx1'] = 'Interval:'
        phrase['menu1'] = 'Interval'
        phrase['ch1'] = 'Preserva les claus de visibilitat agrupant les capes seleccionades'
        phrase['ch2'] = 'Referència les capes originals en duplicar'
		phrase['tx2'] = 'Quan s’acabi:'
		phrase['menu2'] = 'Quan s’acabi'
		phrase['menuDone_opt1'] = 'No facis res'
		phrase['menuDone_opt2'] = 'Amaga les capes originals'
		phrase['menuDone_opt3'] = 'Suprimeix les capes originals'
        phrase['ch3'] = 'Afegeix "intv" al nom de la capa'
        phrase['ch4'] = 'Afegeix el valor d’interval al nom de la capa'
        phrase['tx3'] = 'El nom final serà com: Nom de la capa'
		phrase['b1'] = 'Restaurar valors per defecte'

    elseif fileWord == 'Datei' then
        -- German
        phrase['UILabel'] = 'Ebenenintervall...'
        phrase['Description'] = 'Wendet einen benutzerdefinierten Intervallwert auf ausgewählte Ebenen an.'
		phrase['d1'] = 'Ebenenintervall'
        phrase['tx1'] = 'Intervall:'
        phrase['menu1'] = 'Intervall'
        phrase['ch1'] = 'Sichtbarkeitsschlüssel durch Gruppieren der ausgewählten Ebenen erhalten'
        phrase['ch2'] = 'Originalebenen beim Duplizieren referenzieren'
		phrase['tx2'] = 'Wenn fertig:'
		phrase['menu2'] = 'Wenn fertig'
		phrase['menuDone_opt1'] = 'Nichts tun'
		phrase['menuDone_opt2'] = 'Originalebenen ausblenden'
		phrase['menuDone_opt3'] = 'Ursprüngliche Ebenen löschen'
        phrase['ch3'] = '"intv" zum Ebenennamen hinzufügen'
        phrase['ch4'] = 'Intervallwert zum Ebenennamen hinzufügen'
        phrase['tx3'] = 'Der endgültige Name wird sein wie: Ebenenname'
		phrase['b1'] = 'Standardwerte wiederherstellen'
    
    elseif fileWord == 'Archivo' then
        -- Spanish
        phrase['UILabel'] = 'Intervalo de capas...'
        phrase['Description'] = 'Aplica un valor de intervalo personalizado a las capas seleccionadas.'
		phrase['d1'] = 'Intervalo de capas'
        phrase['tx1'] = 'Intervalo:'
        phrase['menu1'] = 'Intervalo'
        phrase['ch1'] = 'Preservar fotogramas clave de visibilidad agrupando las capas seleccionadas'
        phrase['ch2'] = 'Referenciar las capas originales al duplicar'
		phrase['tx2'] = 'Al finalizar:'
		phrase['menu2'] = 'Al finalizar'
		phrase['menuDone_opt1'] = 'No hacer nada'
		phrase['menuDone_opt2'] = 'Ocultar capas originales'
		phrase['menuDone_opt3'] = 'Eliminar capas originales'
        phrase['ch3'] = 'Agregar "intv" al nombre de la capa'
        phrase['ch4'] = 'Agregar el valor de intervalo al nombre de la capa'
        phrase['tx3'] = 'El nombre final será como: Nombre de la capa'
		phrase['b1'] = 'Restaurar valores predeterminados'
    
    elseif fileWord == 'فایل' then
        -- Persian
        phrase['UILabel'] = 'فاصله‌ی لایه‌ها...'
        phrase['Description'] = 'یک مقدار فاصله‌ی سفارشی را به لایه‌های انتخاب‌شده اعمال می‌کند'
		phrase['d1'] = 'فاصله‌ی لایه‌ها'
        phrase['tx1'] = 'فاصله:'
        phrase['menu1'] = 'فاصله'
        phrase['ch1'] = 'حفظ کلیدهای دید با گروه‌بندی لایه‌های انتخاب‌شده'
        phrase['ch2'] = 'ارجاع به لایه‌های اصلی هنگام کپی‌برداری'
		phrase['tx2'] = 'هنگام اتمام:'
		phrase['menu2'] = 'هنگام اتمام'
		phrase['menuDone_opt1'] = 'هیچ کاری نکن'
		phrase['menuDone_opt2'] = 'پنهان‌سازی لایه‌های اصلی'
		phrase['menuDone_opt3'] = 'حذف لایه‌های اصلی'
        phrase['ch3'] = 'به نام لایه "intv" افزودن'
        phrase['ch4'] = 'افزودن مقدار فاصله به نام لایه'
        phrase['tx3'] = 'نام لایه < نام نهایی به این صورت خواهد بود'
		phrase['b1'] = 'بازگردانی تنظیمات پیش‌فرض'

    elseif fileWord == 'Fichier' then
        -- French
        phrase['UILabel'] = 'Intervalle de calques...'
        phrase['Description'] = 'Applique une valeur d’intervalle personnalisée aux calques sélectionnés.'
		phrase['d1'] = 'Intervalle de calques'
        phrase['tx1'] = 'Intervalle :'
        phrase['menu1'] = 'Intervalle'
        phrase['ch1'] = 'Préserver les images clés de visibilité en regroupant les calques sélectionnés'
        phrase['ch2'] = 'Référencer les calques originaux lors de la duplication'
		phrase['tx2'] = 'Une fois terminé :'
		phrase['menu2'] = 'Une fois terminé'
		phrase['menuDone_opt1'] = 'Ne rien faire'
		phrase['menuDone_opt2'] = 'Masquer les calques originaux'
		phrase['menuDone_opt3'] = 'Supprimer les calques originaux'
        phrase['ch3'] = 'Ajouter "intv" au nom du calque'
        phrase['ch4'] = 'Ajouter la valeur d’intervalle au nom du calque'
        phrase['tx3'] = 'Le nom final sera comme : Nom du calque'
		phrase['b1'] = 'Restaurer les paramètres par défaut'
    
    elseif fileWord == 'फ़ाइल' then
        -- Hindi
        phrase['UILabel'] = 'लेयर अंतराल...'
        phrase['Description'] = 'चयनित लेयर्स पर एक कस्टम अंतराल मान लागू करता है।'
		phrase['d1'] = 'लेयर अंतराल'
        phrase['tx1'] = 'अंतराल:'
        phrase['menu1'] = 'अंतराल'
        phrase['ch1'] = 'चयनित लेयर्स को समूहित करके दृश्यता की कीफ़्रेम्स को सुरक्षित रखें'
        phrase['ch2'] = 'डुप्लिकेट करते समय मूल लेयर्स को संदर्भित करें'
		phrase['tx2'] = 'पूर्ण होने पर:'
		phrase['menu2'] = 'पूर्ण होने पर'
		phrase['menuDone_opt1'] = 'कुछ न करें'
		phrase['menuDone_opt2'] = 'मूल लेयर्स छिपाएं'
		phrase['menuDone_opt3'] = 'मूल लेयर्स हटाएं'
        phrase['ch3'] = 'लेयर के नाम में "intv" जोड़ें'
        phrase['ch4'] = 'लेयर के नाम में अंतराल मान जोड़ें'
        phrase['tx3'] = 'अंतिम नाम ऐसा होगा: लेयर नाम'
		phrase['b1'] = 'डिफ़ॉल्ट पुनर्स्थापित करें'
    
    elseif fileWord == 'ファイル' then
        -- Japanese
        phrase['UILabel'] = 'レイヤー間隔...'
        phrase['Description'] = '選択したレイヤーにカスタム間隔値を適用します。'
		phrase['d1'] = 'レイヤー間隔'
        phrase['tx1'] = '間隔:'
        phrase['menu1'] = '間隔'
        phrase['ch1'] = '選択したレイヤーをグループ化して可視キーフレームを保持'
        phrase['ch2'] = '複製時に元のレイヤーを参照'
		phrase['tx2'] = '完了時:'
		phrase['menu2'] = '完了時'
		phrase['menuDone_opt1'] = '何もしない'
		phrase['menuDone_opt2'] = '元のレイヤーを非表示にする'
		phrase['menuDone_opt3'] = '元のレイヤーを削除'
        phrase['ch3'] = 'レイヤー名に "intv" を追加'
        phrase['ch4'] = 'レイヤー名に間隔値を追加'
        phrase['tx3'] = '最終的な名前は次のようになります: レイヤー名'
		phrase['b1'] = 'デフォルトを復元'
    
    elseif fileWord == '파일' then
        -- Korean
        phrase['UILabel'] = '레이어 간격...'
        phrase['Description'] = '선택한 레이어에 사용자 지정 간격 값을 적용합니다.'
		phrase['d1'] = '레이어 간격'
        phrase['tx1'] = '간격:'
        phrase['menu1'] = '간격'
        phrase['ch1'] = '선택한 레이어를 그룹화하여 가시성 키프레임 유지'
        phrase['ch2'] = '복제 시 원본 레이어 참조'
		phrase['tx2'] = '완료 시:'
		phrase['menu2'] = '완료 시'
		phrase['menuDone_opt1'] = '아무 것도 안 함'
		phrase['menuDone_opt2'] = '원본 레이어 숨기기'
		phrase['menuDone_opt3'] = '원본 레이어 삭제'
        phrase['ch3'] = '레이어 이름에 "intv" 추가'
        phrase['ch4'] = '레이어 이름에 간격 값을 추가'
        phrase['tx3'] = '최종 이름은 다음과 같습니다: 레이어 이름'
		phrase['b1'] = '기본값 복원'
    
    elseif fileWord == 'Arquivo' then
        -- Portuguese
        phrase['UILabel'] = 'Intervalo de Camadas...'
        phrase['Description'] = 'Aplica um valor de intervalo personalizado às camadas selecionadas.'
		phrase['d1'] = 'Intervalo de Camadas'
        phrase['tx1'] = 'Intervalo:'
        phrase['menu1'] = 'Intervalo'
        phrase['ch1'] = 'Preservar quadros-chave de visibilidade agrupando as camadas selecionadas'
        phrase['ch2'] = 'Referenciar as camadas originais ao duplicar'
		phrase['tx2'] = 'Ao concluir:'
		phrase['menu2'] = 'Ao concluir'
		phrase['menuDone_opt1'] = 'Não fazer nada'
		phrase['menuDone_opt2'] = 'Ocultar camadas originais'
		phrase['menuDone_opt3'] = 'Excluir camadas originais'
        phrase['ch3'] = 'Adicionar "intv" ao nome da camada'
        phrase['ch4'] = 'Adicionar o valor do intervalo ao nome da camada'
        phrase['tx3'] = 'O nome final será como: Nome da camada'
		phrase['b1'] = 'Restaurar padrões'
    
    elseif fileWord == 'Файл' then
        -- Russian
        phrase['UILabel'] = 'Интервал слоёв...'
        phrase['Description'] = 'Применяет пользовательское значение интервала к выбранным слоям.'
		phrase['d1'] = 'Интервал слоёв'
        phrase['tx1'] = 'Интервал:'
        phrase['menu1'] = 'Интервал'
        phrase['ch1'] = 'Сохранять ключи видимости, группируя выбранные слои'
        phrase['ch2'] = 'Ссылаться на оригинальные слои при дублировании'
		phrase['tx2'] = 'По завершении:'
		phrase['menu2'] = 'По завершении'
		phrase['menuDone_opt1'] = 'Ничего не делать'
		phrase['menuDone_opt2'] = 'Скрыть оригинальные слои'
		phrase['menuDone_opt3'] = 'Удалить оригинальные слои'
        phrase['ch3'] = 'Добавить "intv" к имени слоя'
        phrase['ch4'] = 'Добавить значение интервала к имени слоя'
        phrase['tx3'] = 'Итоговое имя будет таким: Имя слоя'
		phrase['b1'] = 'Восстановить значения по умолчанию'
    
    elseif fileWord == 'Dosya' then
        -- Turkish
        phrase['UILabel'] = 'Katman Aralığı...'
        phrase['Description'] = 'Seçilen katmanlara özel bir aralık değeri uygular.'
		phrase['d1'] = 'Katman Aralığı'
        phrase['tx1'] = 'Aralık:'
        phrase['menu1'] = 'Aralık'
        phrase['ch1'] = 'Seçilen katmanları gruplayarak görünürlük anahtar karelerini koru'
        phrase['ch2'] = 'Kopyalama sırasında orijinal katmanlara referans ver'
		phrase['tx2'] = 'Tamamlandığında:'
		phrase['menu2'] = 'Tamamlandığında'
		phrase['menuDone_opt1'] = 'Hiçbir şey yapma'
		phrase['menuDone_opt2'] = 'Orijinal katmanları gizle'
		phrase['menuDone_opt3'] = 'Orijinal katmanları sil'
        phrase['ch3'] = 'Katman adına "intv" ekle'
        phrase['ch4'] = 'Katman adına aralık değerini ekle'
        phrase['tx3'] = 'Son isim şu şekilde olacak: Katman Adı'
		phrase['b1'] = 'Varsayılanları geri yükle'

    elseif fileWord == '文件' then
        -- Chinese
        phrase['UILabel'] = '图层间隔...'
        phrase['Description'] = '对选定图层应用自定义间隔值。'
		phrase['d1'] = '图层间隔'
        phrase['tx1'] = '间隔：'
        phrase['menu1'] = '间隔'
        phrase['ch1'] = '通过分组选定图层来保留可见性关键帧'
        phrase['ch2'] = '复制时引用原始图层'
		phrase['tx2'] = '完成时：'
		phrase['menu2'] = '完成时'
		phrase['menuDone_opt1'] = '不执行任何操作'
		phrase['menuDone_opt2'] = '隐藏原始图层'
		phrase['menuDone_opt3'] = '删除原始图层'
        phrase['ch3'] = '在图层名称中添加 "intv"'
        phrase['ch4'] = '在图层名称中添加间隔值'
        phrase['tx3'] = '最终名称将类似于：图层名称'
		phrase['b1'] = '恢复默认设置'
    end    
    
    return phrase[text]
end