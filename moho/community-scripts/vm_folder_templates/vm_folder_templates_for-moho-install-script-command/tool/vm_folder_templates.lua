-- **************************************************
-- Provide Moho with the name of this script object
-- **************************************************

ScriptName = "VM_Folder_Templates"

-- **************************************************
-- General information about this script
-- **************************************************

VM_Folder_Templates = {}

function VM_Folder_Templates:Name()
	return 'Folder Templates'
end

function VM_Folder_Templates:Version()
	return '1.0'
end

function VM_Folder_Templates:UILabel()
	return 'Folder Templates'
end

function VM_Folder_Templates:Creator()
	return 'VM'
end

function VM_Folder_Templates:Description()
	return ''
end

function VM_Folder_Templates:ColorizeIcon()
	return true
end

-- **************************************************
-- Is Relevant / Is Enabled
-- **************************************************

function VM_Folder_Templates:IsRelevant(moho)
	return true
end

function VM_Folder_Templates:IsEnabled(moho)

	if moho.frame == 0 then
		return true
		
	else
		return false		
	end

end

-- **************************************************
-- Recurring Values
-- **************************************************

VM_Folder_Templates.folderName = ''
VM_Folder_Templates.l_R_ = true
VM_Folder_Templates.a_B_ = false
VM_Folder_Templates.f_B_ = false
VM_Folder_Templates._L_R = false
VM_Folder_Templates._A_B = false
VM_Folder_Templates._F_B = false
VM_Folder_Templates.with = 1
VM_Folder_Templates.body = false
--VM_Folder_Templates.head = false
VM_Folder_Templates.neck = false
VM_Folder_Templates.shoulder = false
VM_Folder_Templates.chest = false
VM_Folder_Templates.breasts = false
VM_Folder_Templates.spine = false
VM_Folder_Templates.torso = false
VM_Folder_Templates.pelvis = false
VM_Folder_Templates.hip = false
VM_Folder_Templates.arm = false
VM_Folder_Templates.upper_Arm = false
VM_Folder_Templates.lower_Arm = false
VM_Folder_Templates.elbow = false
VM_Folder_Templates.forearm = false
VM_Folder_Templates.hand = false
VM_Folder_Templates.fingers = false
VM_Folder_Templates.leg = false
VM_Folder_Templates.upper_Leg = false
VM_Folder_Templates.lower_Leg = false
VM_Folder_Templates.thigh = false
VM_Folder_Templates.knee = false
VM_Folder_Templates.shin = false
VM_Folder_Templates.ankle = false
VM_Folder_Templates.heel = false
VM_Folder_Templates.foot = false
VM_Folder_Templates.ball = false
VM_Folder_Templates.head = false
VM_Folder_Templates.temple = false
VM_Folder_Templates.hair = false
VM_Folder_Templates.forehead = false
VM_Folder_Templates.face = false
VM_Folder_Templates.ear = false
VM_Folder_Templates.cheek = false
VM_Folder_Templates.nose = false
VM_Folder_Templates.chin = false
VM_Folder_Templates.jaw = false
VM_Folder_Templates.mouth = false
VM_Folder_Templates.lip = false
VM_Folder_Templates.teeth = false
VM_Folder_Templates.tongue = false
VM_Folder_Templates.eyebrow = false
VM_Folder_Templates.eyelid = false
VM_Folder_Templates.eyelashes = false
VM_Folder_Templates.eye = false
VM_Folder_Templates.pupil = false
VM_Folder_Templates.iris = false

-- **************************************************
-- Prefs
-- **************************************************

function VM_Folder_Templates:LoadPrefs(prefs)
	self.folderName = prefs:GetString("VM_Folder_Templates.folderName", '')
	self.l_R_ = prefs:GetBool("VM_Folder_Templates.l_R_", true)
	self.a_B_ = prefs:GetBool("VM_Folder_Templates.a_B_", false)
	self.f_B_ = prefs:GetBool("VM_Folder_Templates.f_B_", false)
	self._L_R = prefs:GetBool("VM_Folder_Templates._L_R", false)
	self._A_B = prefs:GetBool("VM_Folder_Templates._A_B", false)
	self._F_B = prefs:GetBool("VM_Folder_Templates._F_B", false)
	self.with = prefs:GetInt("VM_Folder_Templates.with", 1)
	self.body = prefs:GetBool("VM_Folder_Templates.body", false)
	--self.head = prefs:GetBool("VM_Folder_Templates.head", false)
	self.neck = prefs:GetBool("VM_Folder_Templates.neck", false)
	self.shoulder = prefs:GetBool("VM_Folder_Templates.shoulder", false)
	self.chest = prefs:GetBool("VM_Folder_Templates.chest", false)
	self.breasts = prefs:GetBool("VM_Folder_Templates.breasts", false)
	self.spine = prefs:GetBool("VM_Folder_Templates.spine", false)
	self.torso = prefs:GetBool("VM_Folder_Templates.torso", false)
	self.pelvis = prefs:GetBool("VM_Folder_Templates.pelvis", false)
	self.hip = prefs:GetBool("VM_Folder_Templates.hip", false)
	self.arm = prefs:GetBool("VM_Folder_Templates.arm", false)
	self.upper_Arm = prefs:GetBool("VM_Folder_Templates.upper_Arm", false)
	self.lower_Arm = prefs:GetBool("VM_Folder_Templates.lower_Arm", false)
	self.elbow = prefs:GetBool("VM_Folder_Templates.elbow", false)
	self.forearm = prefs:GetBool("VM_Folder_Templates.forearm", false)
	self.hand = prefs:GetBool("VM_Folder_Templates.hand", false)
	self.fingers = prefs:GetBool("VM_Folder_Templates.fingers", false)
	self.leg = prefs:GetBool("VM_Folder_Templates.leg", false)
	self.upper_Leg = prefs:GetBool("VM_Folder_Templates.upper_Leg", false)
	self.lower_Leg = prefs:GetBool("VM_Folder_Templates.lower_Leg", false)
	self.thigh = prefs:GetBool("VM_Folder_Templates.thigh", false)
	self.knee = prefs:GetBool("VM_Folder_Templates.knee", false)
	self.shin = prefs:GetBool("VM_Folder_Templates.shin", false)
	self.ankle = prefs:GetBool("VM_Folder_Templates.ankle", false)
	self.heel = prefs:GetBool("VM_Folder_Templates.heel", false)
	self.foot = prefs:GetBool("VM_Folder_Templates.foot", false)
	self.ball = prefs:GetBool("VM_Folder_Templates.ball", false)
	self.head = prefs:GetBool("VM_Folder_Templates.head", false)
	self.temple = prefs:GetBool("VM_Folder_Templates.temple", false)
	self.hair = prefs:GetBool("VM_Folder_Templates.hair", false)
	self.forehead = prefs:GetBool("VM_Folder_Templates.forehead", false)
	self.face = prefs:GetBool("VM_Folder_Templates.face", false)
	self.ear = prefs:GetBool("VM_Folder_Templates.ear", false)
	self.cheek = prefs:GetBool("VM_Folder_Templates.cheek", false)
	self.nose = prefs:GetBool("VM_Folder_Templates.nose", false)
	self.chin = prefs:GetBool("VM_Folder_Templates.chin", false)
	self.jaw = prefs:GetBool("VM_Folder_Templates.jaw", false)
	self.mouth = prefs:GetBool("VM_Folder_Templates.mouth", false)
	self.lip = prefs:GetBool("VM_Folder_Templates.lip", false)
	self.teeth = prefs:GetBool("VM_Folder_Templates.teeth", false)
	self.tongue = prefs:GetBool("VM_Folder_Templates.tongue", false)
	self.eyebrow = prefs:GetBool("VM_Folder_Templates.eyebrow", false)
	self.eyelid = prefs:GetBool("VM_Folder_Templates.eyelid", false)
	self.eyelashes = prefs:GetBool("VM_Folder_Templates.eyelashes", false)
	self.eye = prefs:GetBool("VM_Folder_Templates.eye", false)
	self.pupil = prefs:GetBool("VM_Folder_Templates.pupil", false)
	self.iris = prefs:GetBool("VM_Folder_Templates.iris", false)
end

function VM_Folder_Templates:SavePrefs(prefs)
	prefs:SetString("VM_Folder_Templates.folderName", self.folderName)
	prefs:SetBool("VM_Folder_Templates.l_R_", self.l_R_)
	prefs:SetBool("VM_Folder_Templates.a_B_", self.a_B_)
	prefs:SetBool("VM_Folder_Templates.f_B_", self.f_B_)
	prefs:SetBool("VM_Folder_Templates._L_R", self._L_R)
	prefs:SetBool("VM_Folder_Templates._A_B", self._A_B)
	prefs:SetBool("VM_Folder_Templates._F_B", self._F_B)
	prefs:SetInt("VM_Folder_Templates.with", self.with)
	prefs:SetBool("VM_Folder_Templates.body", self.body)
	--prefs:SetBool("VM_Folder_Templates.head", self.head)
	prefs:SetBool("VM_Folder_Templates.neck", self.neck)
	prefs:SetBool("VM_Folder_Templates.shoulder", self.shoulder)
	prefs:SetBool("VM_Folder_Templates.chest", self.chest)
	prefs:SetBool("VM_Folder_Templates.breasts", self.breasts)
	prefs:SetBool("VM_Folder_Templates.spine", self.spine)
	prefs:SetBool("VM_Folder_Templates.torso", self.torso)
	prefs:SetBool("VM_Folder_Templates.pelvis", self.pelvis)
	prefs:SetBool("VM_Folder_Templates.hip", self.hip)
	prefs:SetBool("VM_Folder_Templates.arm", self.arm)
	prefs:SetBool("VM_Folder_Templates.upper_Arm", self.upper_Arm)
	prefs:SetBool("VM_Folder_Templates.lower_Arm", self.lower_Arm)
	prefs:SetBool("VM_Folder_Templates.elbow", self.elbow)
	prefs:SetBool("VM_Folder_Templates.forearm", self.forearm)
	prefs:SetBool("VM_Folder_Templates.hand", self.hand)
	prefs:SetBool("VM_Folder_Templates.fingers", self.fingers)
	prefs:SetBool("VM_Folder_Templates.leg", self.leg)
	prefs:SetBool("VM_Folder_Templates.upper_Leg", self.upper_Leg)
	prefs:SetBool("VM_Folder_Templates.lower_Leg", self.lower_Leg)
	prefs:SetBool("VM_Folder_Templates.thigh", self.thigh)
	prefs:SetBool("VM_Folder_Templates.knee", self.knee)
	prefs:SetBool("VM_Folder_Templates.shin", self.shin)
	prefs:SetBool("VM_Folder_Templates.ankle", self.ankle)
	prefs:SetBool("VM_Folder_Templates.heel", self.heel)
	prefs:SetBool("VM_Folder_Templates.foot", self.foot)
	prefs:SetBool("VM_Folder_Templates.ball", self.ball)
	prefs:SetBool("VM_Folder_Templates.head", self.head)
	prefs:SetBool("VM_Folder_Templates.temple", self.temple)
	prefs:SetBool("VM_Folder_Templates.hair", self.hair)
	prefs:SetBool("VM_Folder_Templates.forehead", self.forehead)
	prefs:SetBool("VM_Folder_Templates.face", self.face)
	prefs:SetBool("VM_Folder_Templates.ear", self.ear)
	prefs:SetBool("VM_Folder_Templates.cheek", self.cheek)
	prefs:SetBool("VM_Folder_Templates.nose", self.nose)
	prefs:SetBool("VM_Folder_Templates.chin", self.chin)
	prefs:SetBool("VM_Folder_Templates.jaw", self.jaw)
	prefs:SetBool("VM_Folder_Templates.mouth", self.mouth)
	prefs:SetBool("VM_Folder_Templates.lip", self.lip)
	prefs:SetBool("VM_Folder_Templates.teeth", self.teeth)
	prefs:SetBool("VM_Folder_Templates.tongue", self.tongue)
	prefs:SetBool("VM_Folder_Templates.eyebrow", self.eyebrow)
	prefs:SetBool("VM_Folder_Templates.eyelid", self.eyelid)
	prefs:SetBool("VM_Folder_Templates.eyelashes", self.eyelashes)
	prefs:SetBool("VM_Folder_Templates.eye", self.eye)
	prefs:SetBool("VM_Folder_Templates.pupil", self.pupil)
	prefs:SetBool("VM_Folder_Templates.iris", self.iris)
end

function VM_Folder_Templates:ResetPrefs()
	self.folderName = ''
	self.l_R_ = true
	self.a_B_ = false
	self.f_B_ = false
	self._L_R = false
	self._A_B = false
	self._F_B = false
	self.with = 1
	self.body = false
	--self.head = false
	self.neck = false
	self.shoulder = false
	self.chest = false
	self.breasts = false
	self.spine = false
	self.torso = false
	self.pelvis = false
	self.hip = false
	self.arm = false
	self.upper_Arm = false
	self.lower_Arm = false
	self.elbow = false
	self.forearm = false
	self.hand = false
	self.fingers = false
	self.leg = false
	self.upper_Leg = false
	self.lower_Leg = false
	self.thigh = false
	self.knee = false
	self.shin = false
	self.ankle = false
	self.heel = false
	self.foot = false
	self.ball = false
	self.head = false
	self.temple = false
	self.hair = false
	self.forehead = false
	self.face = false
	self.ear = false
	self.cheek = false
	self.nose = false
	self.chin = false
	self.jaw = false
	self.mouth = false
	self.lip = false
	self.teeth = false
	self.tongue = false
	self.eyebrow = false
	self.eyelid = false
	self.eyelashes = false
	self.eye = false
	self.pupil = false
	self.iris = false
end

-- **************************************************
-- Keyboard/Mouse Control
-- **************************************************

function VM_Folder_Templates:OnMouseDown(moho, mouseEvent)
	
end

function VM_Folder_Templates:OnMouseUp(moho, mouseEvent)
	
end

-- **************************************************
-- selectedPartsDialog
-- **************************************************

local selectedPartsDialog = {}

selectedPartsDialog.BODY = MOHO.MSG_BASE
selectedPartsDialog.HEAD = MOHO.MSG_BASE + 1
selectedPartsDialog.NECK = MOHO.MSG_BASE + 2
selectedPartsDialog.SHOULDER = MOHO.MSG_BASE + 3
selectedPartsDialog.CHEST = MOHO.MSG_BASE + 4
selectedPartsDialog.BREASTS = MOHO.MSG_BASE + 5
selectedPartsDialog.SPINE = MOHO.MSG_BASE + 6
selectedPartsDialog.TORSO = MOHO.MSG_BASE + 7
selectedPartsDialog.PELVIS = MOHO.MSG_BASE + 8
selectedPartsDialog.HIP = MOHO.MSG_BASE + 9
selectedPartsDialog.ARM = MOHO.MSG_BASE + 10
selectedPartsDialog.UPPER_ARM = MOHO.MSG_BASE + 11
selectedPartsDialog.LOWER_ARM = MOHO.MSG_BASE + 12
selectedPartsDialog.ELBOW = MOHO.MSG_BASE + 13
selectedPartsDialog.FOREARM = MOHO.MSG_BASE + 14
selectedPartsDialog.HAND = MOHO.MSG_BASE + 15
selectedPartsDialog.FINGERS = MOHO.MSG_BASE + 16
selectedPartsDialog.LEG = MOHO.MSG_BASE + 17
selectedPartsDialog.UPPER_LEG = MOHO.MSG_BASE + 18
selectedPartsDialog.LOWER_LEG = MOHO.MSG_BASE + 19
selectedPartsDialog.THIGH = MOHO.MSG_BASE + 20
selectedPartsDialog.KNEE = MOHO.MSG_BASE + 21
selectedPartsDialog.SHIN = MOHO.MSG_BASE + 22
selectedPartsDialog.ANKLE = MOHO.MSG_BASE + 23
selectedPartsDialog.HEEL = MOHO.MSG_BASE + 24
selectedPartsDialog.FOOT = MOHO.MSG_BASE + 25
selectedPartsDialog.BALL = MOHO.MSG_BASE + 26
selectedPartsDialog.TEMPLE = MOHO.MSG_BASE + 27
selectedPartsDialog.HAIR = MOHO.MSG_BASE + 28
selectedPartsDialog.FOREHEAD = MOHO.MSG_BASE + 29
selectedPartsDialog.FACE = MOHO.MSG_BASE + 30
selectedPartsDialog.EAR = MOHO.MSG_BASE + 31
selectedPartsDialog.CHEEK = MOHO.MSG_BASE + 32
selectedPartsDialog.NOSE = MOHO.MSG_BASE + 33
selectedPartsDialog.CHIN = MOHO.MSG_BASE + 34
selectedPartsDialog.JAW = MOHO.MSG_BASE + 35
selectedPartsDialog.MOUTH = MOHO.MSG_BASE + 36
selectedPartsDialog.LIP = MOHO.MSG_BASE + 37
selectedPartsDialog.TEETH = MOHO.MSG_BASE + 38
selectedPartsDialog.TONGUE = MOHO.MSG_BASE + 39
selectedPartsDialog.EYEBROW = MOHO.MSG_BASE + 40
selectedPartsDialog.EYELID = MOHO.MSG_BASE + 41
selectedPartsDialog.EYELASHES = MOHO.MSG_BASE + 42
selectedPartsDialog.EYE = MOHO.MSG_BASE + 43
selectedPartsDialog.PUPIL = MOHO.MSG_BASE + 44
selectedPartsDialog.IRIS = MOHO.MSG_BASE + 45

function selectedPartsDialog:new()
	local d = LM.GUI.SimpleDialog('', selectedPartsDialog)
	local l = d:GetLayout()

	l:PushH()
		l:PushV()
			d.bodyCheckbox = LM.GUI.CheckBox('Body', d.BODY)
			l:AddChild(d.bodyCheckbox, LM.GUI.ALIGN_LEFT, 0)

			--d.headCheckbox = LM.GUI.CheckBox('Head', d.HEAD)
			--l:AddChild(d.headCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.neckCheckbox = LM.GUI.CheckBox('Neck', d.NECK)
			l:AddChild(d.neckCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.shoulderCheckbox = LM.GUI.CheckBox('Shoulder', d.SHOULDER)
			l:AddChild(d.shoulderCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.chestCheckbox = LM.GUI.CheckBox('Chest', d.CHEST)
			l:AddChild(d.chestCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.breastsCheckbox = LM.GUI.CheckBox('Breasts', d.BREASTS)
			l:AddChild(d.breastsCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.spineCheckbox = LM.GUI.CheckBox('Spine', d.SPINE)
			l:AddChild(d.spineCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.torsoCheckbox = LM.GUI.CheckBox('Torso', d.TORSO)
			l:AddChild(d.torsoCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.pelvisCheckbox = LM.GUI.CheckBox('Pelvis', d.PELVIS)
			l:AddChild(d.pelvisCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.hipCheckbox = LM.GUI.CheckBox('Hip', d.HIP)
			l:AddChild(d.hipCheckbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		l:PushV()
			d.armCheckbox = LM.GUI.CheckBox('Arm', d.ARM)
			l:AddChild(d.armCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.upper_ArmCheckbox = LM.GUI.CheckBox('Upper_Arm', d.UPPER_ARM)
			l:AddChild(d.upper_ArmCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.lower_ArmCheckbox = LM.GUI.CheckBox('Lower_Arm', d.LOWER_ARM)
			l:AddChild(d.lower_ArmCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.elbowCheckbox = LM.GUI.CheckBox('Elbow', d.ELBOW)
			l:AddChild(d.elbowCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.forearmCheckbox = LM.GUI.CheckBox('Forearm', d.FOREARM)
			l:AddChild(d.forearmCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.handCheckbox = LM.GUI.CheckBox('Hand', d.HAND)
			l:AddChild(d.handCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.fingersCheckbox = LM.GUI.CheckBox('Fingers', d.FINGERS)
			l:AddChild(d.fingersCheckbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		l:PushV()
			d.legCheckbox = LM.GUI.CheckBox('Leg', d.LEG)
			l:AddChild(d.legCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.upper_LegCheckbox = LM.GUI.CheckBox('Upper_Leg', d.UPPER_LEG)
			l:AddChild(d.upper_LegCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.lower_LegCheckbox = LM.GUI.CheckBox('Lower_Leg', d.LOWER_LEG)
			l:AddChild(d.lower_LegCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.thighCheckbox = LM.GUI.CheckBox('Thigh', d.THIGH)
			l:AddChild(d.thighCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.kneeCheckbox = LM.GUI.CheckBox('Knee', d.KNEE)
			l:AddChild(d.kneeCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.shinCheckbox = LM.GUI.CheckBox('Shin', d.SHIN)
			l:AddChild(d.shinCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.ankleCheckbox = LM.GUI.CheckBox('Ankle', d.ANKLE)
			l:AddChild(d.ankleCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.heelCheckbox = LM.GUI.CheckBox('Heel', d.HEEL)
			l:AddChild(d.heelCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.footCheckbox = LM.GUI.CheckBox('Foot', d.FOOT)
			l:AddChild(d.footCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.ballCheckbox = LM.GUI.CheckBox('Ball', d.BALL)
			l:AddChild(d.ballCheckbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		l:PushV()
			d.headCheckbox = LM.GUI.CheckBox('Head', d.HEAD)
			l:AddChild(d.headCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.templeCheckbox = LM.GUI.CheckBox('Temple', d.TEMPLE)
			l:AddChild(d.templeCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.hairCheckbox = LM.GUI.CheckBox('Hair', d.HAIR)
			l:AddChild(d.hairCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.foreheadCheckbox = LM.GUI.CheckBox('Forehead', d.FOREHEAD)
			l:AddChild(d.foreheadCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.faceCheckbox = LM.GUI.CheckBox('Face', d.FACE)
			l:AddChild(d.faceCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.earCheckbox = LM.GUI.CheckBox('Ear', d.EAR)
			l:AddChild(d.earCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.cheekCheckbox = LM.GUI.CheckBox('Cheek', d.CHEEK)
			l:AddChild(d.cheekCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.noseCheckbox = LM.GUI.CheckBox('Nose', d.NOSE)
			l:AddChild(d.noseCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.chinCheckbox = LM.GUI.CheckBox('Chin', d.CHIN)
			l:AddChild(d.chinCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.jawCheckbox = LM.GUI.CheckBox('Jaw', d.JAW)
			l:AddChild(d.jawCheckbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		l:PushV()
			d.mouthCheckbox = LM.GUI.CheckBox('Mouth', d.MOUTH)
			l:AddChild(d.mouthCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.lipCheckbox = LM.GUI.CheckBox('Lip', d.LIP)
			l:AddChild(d.lipCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.teethCheckbox = LM.GUI.CheckBox('Teeth', d.TEETH)
			l:AddChild(d.teethCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.tongueCheckbox = LM.GUI.CheckBox('Tongue', d.TONGUE)
			l:AddChild(d.tongueCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.eyebrowCheckbox = LM.GUI.CheckBox('Eyebrow', d.EYEBROW)
			l:AddChild(d.eyebrowCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.eyelidCheckbox = LM.GUI.CheckBox('Eyelid', d.EYELID)
			l:AddChild(d.eyelidCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.eyelashesCheckbox = LM.GUI.CheckBox('Eyelashes', d.EYELASHES)
			l:AddChild(d.eyelashesCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.eyeCheckbox = LM.GUI.CheckBox('Eye', d.EYE)
			l:AddChild(d.eyeCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.pupilCheckbox = LM.GUI.CheckBox('Pupil', d.PUPIL)
			l:AddChild(d.pupilCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d.irisCheckbox = LM.GUI.CheckBox('Iris', d.IRIS)
			l:AddChild(d.irisCheckbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
	l:Pop()
	return d
end

function selectedPartsDialog:UpdateWidgets(moho)
	self.bodyCheckbox:SetValue(VM_Folder_Templates.body)
	--self.headCheckbox:SetValue(VM_Folder_Templates.head)
	self.neckCheckbox:SetValue(VM_Folder_Templates.neck)
	self.shoulderCheckbox:SetValue(VM_Folder_Templates.shoulder)
	self.chestCheckbox:SetValue(VM_Folder_Templates.chest)
	self.breastsCheckbox:SetValue(VM_Folder_Templates.breasts)
	self.spineCheckbox:SetValue(VM_Folder_Templates.spine)
	self.torsoCheckbox:SetValue(VM_Folder_Templates.torso)
	self.pelvisCheckbox:SetValue(VM_Folder_Templates.pelvis)
	self.hipCheckbox:SetValue(VM_Folder_Templates.hip)
	self.armCheckbox:SetValue(VM_Folder_Templates.arm)
	self.upper_ArmCheckbox:SetValue(VM_Folder_Templates.upper_Arm)
	self.lower_ArmCheckbox:SetValue(VM_Folder_Templates.lower_Arm)
	self.elbowCheckbox:SetValue(VM_Folder_Templates.elbow)
	self.forearmCheckbox:SetValue(VM_Folder_Templates.forearm)
	self.handCheckbox:SetValue(VM_Folder_Templates.hand)
	self.fingersCheckbox:SetValue(VM_Folder_Templates.fingers)
	self.legCheckbox:SetValue(VM_Folder_Templates.leg)
	self.upper_LegCheckbox:SetValue(VM_Folder_Templates.upper_Leg)
	self.lower_LegCheckbox:SetValue(VM_Folder_Templates.lower_Leg)
	self.thighCheckbox:SetValue(VM_Folder_Templates.thigh)
	self.kneeCheckbox:SetValue(VM_Folder_Templates.knee)
	self.shinCheckbox:SetValue(VM_Folder_Templates.shin)
	self.ankleCheckbox:SetValue(VM_Folder_Templates.ankle)
	self.heelCheckbox:SetValue(VM_Folder_Templates.heel)
	self.footCheckbox:SetValue(VM_Folder_Templates.foot)
	self.ballCheckbox:SetValue(VM_Folder_Templates.ball)
	self.headCheckbox:SetValue(VM_Folder_Templates.head)
	self.templeCheckbox:SetValue(VM_Folder_Templates.temple)
	self.hairCheckbox:SetValue(VM_Folder_Templates.hair)
	self.foreheadCheckbox:SetValue(VM_Folder_Templates.forehead)
	self.faceCheckbox:SetValue(VM_Folder_Templates.face)
	self.earCheckbox:SetValue(VM_Folder_Templates.ear)
	self.cheekCheckbox:SetValue(VM_Folder_Templates.cheek)
	self.noseCheckbox:SetValue(VM_Folder_Templates.nose)
	self.chinCheckbox:SetValue(VM_Folder_Templates.chin)
	self.jawCheckbox:SetValue(VM_Folder_Templates.jaw)
	self.mouthCheckbox:SetValue(VM_Folder_Templates.mouth)
	self.lipCheckbox:SetValue(VM_Folder_Templates.lip)
	self.teethCheckbox:SetValue(VM_Folder_Templates.teeth)
	self.tongueCheckbox:SetValue(VM_Folder_Templates.tongue)
	self.eyebrowCheckbox:SetValue(VM_Folder_Templates.eyebrow)
	self.eyelidCheckbox:SetValue(VM_Folder_Templates.eyelid)
	self.eyelashesCheckbox:SetValue(VM_Folder_Templates.eyelashes)
	self.eyeCheckbox:SetValue(VM_Folder_Templates.eye)
	self.pupilCheckbox:SetValue(VM_Folder_Templates.pupil)
	self.irisCheckbox:SetValue(VM_Folder_Templates.iris)
end

function selectedPartsDialog:OnOK(moho)
	VM_Folder_Templates.body = self.bodyCheckbox:Value()
	--VM_Folder_Templates.head = self.headCheckbox:Value()
	VM_Folder_Templates.neck = self.neckCheckbox:Value()
	VM_Folder_Templates.shoulder = self.shoulderCheckbox:Value()
	VM_Folder_Templates.chest = self.chestCheckbox:Value()
	VM_Folder_Templates.breasts = self.breastsCheckbox:Value()
	VM_Folder_Templates.spine = self.spineCheckbox:Value()
	VM_Folder_Templates.torso = self.torsoCheckbox:Value()
	VM_Folder_Templates.pelvis = self.pelvisCheckbox:Value()
	VM_Folder_Templates.hip = self.hipCheckbox:Value()
	VM_Folder_Templates.arm = self.armCheckbox:Value()
	VM_Folder_Templates.upper_Arm = self.upper_ArmCheckbox:Value()
	VM_Folder_Templates.lower_Arm = self.lower_ArmCheckbox:Value()
	VM_Folder_Templates.elbow = self.elbowCheckbox:Value()
	VM_Folder_Templates.forearm = self.forearmCheckbox:Value()
	VM_Folder_Templates.hand = self.handCheckbox:Value()
	VM_Folder_Templates.fingers = self.fingersCheckbox:Value()
	VM_Folder_Templates.leg = self.legCheckbox:Value()
	VM_Folder_Templates.upper_Leg = self.upper_LegCheckbox:Value()
	VM_Folder_Templates.lower_Leg = self.lower_LegCheckbox:Value()
	VM_Folder_Templates.thigh = self.thighCheckbox:Value()
	VM_Folder_Templates.knee = self.kneeCheckbox:Value()
	VM_Folder_Templates.shin = self.shinCheckbox:Value()
	VM_Folder_Templates.ankle = self.ankleCheckbox:Value()
	VM_Folder_Templates.heel = self.heelCheckbox:Value()
	VM_Folder_Templates.foot = self.footCheckbox:Value()
	VM_Folder_Templates.ball = self.ballCheckbox:Value()
	VM_Folder_Templates.head = self.headCheckbox:Value()
	VM_Folder_Templates.temple = self.templeCheckbox:Value()
	VM_Folder_Templates.hair = self.hairCheckbox:Value()
	VM_Folder_Templates.forehead = self.foreheadCheckbox:Value()
	VM_Folder_Templates.face = self.faceCheckbox:Value()
	VM_Folder_Templates.ear = self.earCheckbox:Value()
	VM_Folder_Templates.cheek = self.cheekCheckbox:Value()
	VM_Folder_Templates.nose = self.noseCheckbox:Value()
	VM_Folder_Templates.chin = self.chinCheckbox:Value()
	VM_Folder_Templates.jaw = self.jawCheckbox:Value()
	VM_Folder_Templates.mouth = self.mouthCheckbox:Value()
	VM_Folder_Templates.lip = self.lipCheckbox:Value()
	VM_Folder_Templates.teeth = self.teethCheckbox:Value()
	VM_Folder_Templates.tongue = self.tongueCheckbox:Value()
	VM_Folder_Templates.eyebrow = self.eyebrowCheckbox:Value()
	VM_Folder_Templates.eyelid = self.eyelidCheckbox:Value()
	VM_Folder_Templates.eyelashes = self.eyelashesCheckbox:Value()
	VM_Folder_Templates.eye = self.eyeCheckbox:Value()
	VM_Folder_Templates.pupil = self.pupilCheckbox:Value()
	VM_Folder_Templates.iris = self.irisCheckbox:Value()
end

function selectedPartsDialog:HandleMessage(msg)
	if msg == self.BODY then
		-- print('Message BODY received')
	elseif msg == self.HEAD then
		-- print('Message HEAD received')
	elseif msg == self.NECK then
		-- print('Message NECK received')
	elseif msg == self.SHOULDER then
		-- print('Message SHOULDER received')
	elseif msg == self.CHEST then
		-- print('Message CHEST received')
	elseif msg == self.BREASTS then
		-- print('Message BREASTS received')
	elseif msg == self.SPINE then
		-- print('Message SPINE received')
	elseif msg == self.TORSO then
		-- print('Message TORSO received')
	elseif msg == self.PELVIS then
		-- print('Message PELVIS received')
	elseif msg == self.HIP then
		-- print('Message HIP received')
	elseif msg == self.ARM then
		-- print('Message ARM received')
	elseif msg == self.UPPER_ARM then
		-- print('Message UPPER_ARM received')
	elseif msg == self.LOWER_ARM then
		-- print('Message LOWER_ARM received')
	elseif msg == self.ELBOW then
		-- print('Message ELBOW received')
	elseif msg == self.FOREARM then
		-- print('Message FOREARM received')
	elseif msg == self.HAND then
		-- print('Message HAND received')
	elseif msg == self.FINGERS then
		-- print('Message FINGERS received')
	elseif msg == self.LEG then
		-- print('Message LEG received')
	elseif msg == self.UPPER_LEG then
		-- print('Message UPPER_LEG received')
	elseif msg == self.LOWER_LEG then
		-- print('Message LOWER_LEG received')
	elseif msg == self.THIGH then
		-- print('Message THIGH received')
	elseif msg == self.KNEE then
		-- print('Message KNEE received')
	elseif msg == self.SHIN then
		-- print('Message SHIN received')
	elseif msg == self.ANKLE then
		-- print('Message ANKLE received')
	elseif msg == self.HEEL then
		-- print('Message HEEL received')
	elseif msg == self.FOOT then
		-- print('Message FOOT received')
	elseif msg == self.BALL then
		-- print('Message BALL received')
	elseif msg == self.TEMPLE then
		-- print('Message TEMPLE received')
	elseif msg == self.HAIR then
		-- print('Message HAIR received')
	elseif msg == self.FOREHEAD then
		-- print('Message FOREHEAD received')
	elseif msg == self.FACE then
		-- print('Message FACE received')
	elseif msg == self.EAR then
		-- print('Message EAR received')
	elseif msg == self.CHEEK then
		-- print('Message CHEEK received')
	elseif msg == self.NOSE then
		-- print('Message NOSE received')
	elseif msg == self.CHIN then
		-- print('Message CHIN received')
	elseif msg == self.JAW then
		-- print('Message JAW received')
	elseif msg == self.MOUTH then
		-- print('Message MOUTH received')
	elseif msg == self.LIP then
		-- print('Message LIP received')
	elseif msg == self.TEETH then
		-- print('Message TEETH received')
	elseif msg == self.TONGUE then
		-- print('Message TONGUE received')
	elseif msg == self.EYEBROW then
		-- print('Message EYEBROW received')
	elseif msg == self.EYELID then
		-- print('Message EYELID received')
	elseif msg == self.EYELASHES then
		-- print('Message EYELASHES received')
	elseif msg == self.EYE then
		-- print('Message EYE received')
	elseif msg == self.PUPIL then
		-- print('Message PUPIL received')
	elseif msg == self.IRIS then
		-- print('Message IRIS received')
	else
		
	end
end

-- **************************************************
-- pairPrefixSuffixDialog
-- **************************************************

local pairPrefixSuffixDialog = {}

pairPrefixSuffixDialog.L__R_ = MOHO.MSG_BASE
pairPrefixSuffixDialog.A__B_ = MOHO.MSG_BASE + 1
pairPrefixSuffixDialog.F__B_ = MOHO.MSG_BASE + 2
pairPrefixSuffixDialog._L__R = MOHO.MSG_BASE + 3
pairPrefixSuffixDialog._A__B = MOHO.MSG_BASE + 4
pairPrefixSuffixDialog._F__B = MOHO.MSG_BASE + 5

function pairPrefixSuffixDialog:new()
	local d = LM.GUI.SimpleDialog('', pairPrefixSuffixDialog)
	local l = d:GetLayout()

	l:PushH()
		l:PushV()
			d.l_R_Checkbox = LM.GUI.CheckBox('L_ R_', d.L__R_)
			l:AddChild(d.l_R_Checkbox, LM.GUI.ALIGN_LEFT, 0)

			d.a_B_Checkbox = LM.GUI.CheckBox('A_ B_', d.A__B_)
			l:AddChild(d.a_B_Checkbox, LM.GUI.ALIGN_LEFT, 0)

			d.f_B_Checkbox = LM.GUI.CheckBox('F_ B_', d.F__B_)
			l:AddChild(d.f_B_Checkbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
		l:PushV()
			d._L_RCheckbox = LM.GUI.CheckBox('_L _R', d._L__R)
			l:AddChild(d._L_RCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d._A_BCheckbox = LM.GUI.CheckBox('_A _B', d._A__B)
			l:AddChild(d._A_BCheckbox, LM.GUI.ALIGN_LEFT, 0)

			d._F_BCheckbox = LM.GUI.CheckBox('_F _B', d._F__B)
			l:AddChild(d._F_BCheckbox, LM.GUI.ALIGN_LEFT, 0)
		l:Pop()
	l:Pop()
	return d
end

function pairPrefixSuffixDialog:UpdateWidgets(moho)
	self.l_R_Checkbox:SetValue(VM_Folder_Templates.l_R_)
	self.a_B_Checkbox:SetValue(VM_Folder_Templates.a_B_)
	self.f_B_Checkbox:SetValue(VM_Folder_Templates.f_B_)
	self._L_RCheckbox:SetValue(VM_Folder_Templates._L_R)
	self._A_BCheckbox:SetValue(VM_Folder_Templates._A_B)
	self._F_BCheckbox:SetValue(VM_Folder_Templates._F_B)
end

function pairPrefixSuffixDialog:OnOK(moho)
	VM_Folder_Templates.l_R_ = self.l_R_Checkbox:Value()
	VM_Folder_Templates.a_B_ = self.a_B_Checkbox:Value()
	VM_Folder_Templates.f_B_ = self.f_B_Checkbox:Value()
	VM_Folder_Templates._L_R = self._L_RCheckbox:Value()
	VM_Folder_Templates._A_B = self._A_BCheckbox:Value()
	VM_Folder_Templates._F_B = self._F_BCheckbox:Value()
end

function pairPrefixSuffixDialog:HandleMessage(msg)
	if msg == self.L__R_ then
	
		if self.l_R_Checkbox:Value() == true then

			self.a_B_Checkbox:SetValue(false)
			self.f_B_Checkbox:SetValue(false)
			self._L_RCheckbox:SetValue(false)
			self._A_BCheckbox:SetValue(false)
			self._F_BCheckbox:SetValue(false)			
			
		end		
	
	elseif msg == self.A__B_ then
	
		if self.a_B_Checkbox:Value() == true then
		
			self.l_R_Checkbox:SetValue(false)
			self.f_B_Checkbox:SetValue(false)
			self._L_RCheckbox:SetValue(false)
			self._A_BCheckbox:SetValue(false)
			self._F_BCheckbox:SetValue(false)			
		
		end		
	
	elseif msg == self.F__B_ then
	
		if self.f_B_Checkbox:Value() == true then
		
			self.l_R_Checkbox:SetValue(false)
			self.a_B_Checkbox:SetValue(false)
			self._L_RCheckbox:SetValue(false)
			self._A_BCheckbox:SetValue(false)
			self._F_BCheckbox:SetValue(false)			
		
		end		

	elseif msg == self._L__R then
	
		if self._L_RCheckbox:Value() == true then
		
			self.l_R_Checkbox:SetValue(false)
			self.a_B_Checkbox:SetValue(false)
			self.f_B_Checkbox:SetValue(false)
			self._A_BCheckbox:SetValue(false)
			self._F_BCheckbox:SetValue(false)			
		
		end		
	
	elseif msg == self._A__B then
	
		if self._A_BCheckbox:Value() == true then
		
			self.l_R_Checkbox:SetValue(false)
			self.a_B_Checkbox:SetValue(false)
			self.f_B_Checkbox:SetValue(false)
			self._L_RCheckbox:SetValue(false)
			self._F_BCheckbox:SetValue(false)			
		
		end		
	
	elseif msg == self._F__B then
	
		if self._F_BCheckbox:Value() == true then
		
			self.l_R_Checkbox:SetValue(false)
			self.a_B_Checkbox:SetValue(false)
			self.f_B_Checkbox:SetValue(false)
			self._L_RCheckbox:SetValue(false)
			self._A_BCheckbox:SetValue(false)
					
		end	
	
	else
		
	end
end


-- **************************************************
-- Tool Panel Layout
-- **************************************************

VM_Folder_Templates.FOLDER_NAME_ = MOHO.MSG_BASE
VM_Folder_Templates.CHARACTER_TEMPLATE = MOHO.MSG_BASE + 1
VM_Folder_Templates.BODY = MOHO.MSG_BASE + 2
VM_Folder_Templates.ARMS = MOHO.MSG_BASE + 3
VM_Folder_Templates.LEGS = MOHO.MSG_BASE + 4
VM_Folder_Templates.HEAD = MOHO.MSG_BASE + 5
VM_Folder_Templates.FACE = MOHO.MSG_BASE + 6
VM_Folder_Templates.EYES = MOHO.MSG_BASE + 7
VM_Folder_Templates.MOUTH = MOHO.MSG_BASE + 8
VM_Folder_Templates.WITH = MOHO.MSG_BASE + 9
VM_Folder_Templates.VECTOR_LAYER = MOHO.MSG_BASE + 10
VM_Folder_Templates.SWITCH_LAYER = MOHO.MSG_BASE + 11
VM_Folder_Templates.ADD_ = MOHO.MSG_BASE + 12

function VM_Folder_Templates:DoLayout(moho, layout)
	self.folderNameInput = LM.GUI.TextControl(80, 'name', self.FOLDER_NAME_, LM.GUI.FIELD_TEXT, 'Folder Name ')
	layout:AddChild(self.folderNameInput, LM.GUI.ALIGN_LEFT, 0)

	self.dlog = pairPrefixSuffixDialog:new()
	self.pairPrefixSuffixPopup = LM.GUI.PopupDialog('Pair Prefix-Suffix', false, 0)
	self.pairPrefixSuffixPopup:SetDialog(self.dlog)
	layout:AddChild(self.pairPrefixSuffixPopup, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.characterTemplateButton = LM.GUI.Button('Character Template', self.CHARACTER_TEMPLATE)
	layout:AddChild(self.characterTemplateButton, LM.GUI.ALIGN_LEFT, 0)

	self.bodyButton = LM.GUI.Button('Body', self.BODY)
	layout:AddChild(self.bodyButton, LM.GUI.ALIGN_LEFT, 0)

	self.armsButton = LM.GUI.Button('Arms', self.ARMS)
	layout:AddChild(self.armsButton, LM.GUI.ALIGN_LEFT, 0)

	self.legsButton = LM.GUI.Button('Legs', self.LEGS)
	layout:AddChild(self.legsButton, LM.GUI.ALIGN_LEFT, 0)

	self.headButton = LM.GUI.Button('Head', self.HEAD)
	layout:AddChild(self.headButton, LM.GUI.ALIGN_LEFT, 0)

	self.faceButton = LM.GUI.Button('Face', self.FACE)
	layout:AddChild(self.faceButton, LM.GUI.ALIGN_LEFT, 0)

	self.eyesButton = LM.GUI.Button('Eyes', self.EYES)
	layout:AddChild(self.eyesButton, LM.GUI.ALIGN_LEFT, 0)

	self.mouthButton = LM.GUI.Button('Mouth', self.MOUTH)
	layout:AddChild(self.mouthButton, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.boneGroupText = LM.GUI.DynamicText('Bone Group ', 0)
	layout:AddChild(self.boneGroupText, LM.GUI.ALIGN_LEFT, 0)

	self.withInput = LM.GUI.TextControl(20, '1', self.WITH, LM.GUI.FIELD_INT, 'with')
	layout:AddChild(self.withInput, LM.GUI.ALIGN_LEFT, 0)

	self.vectorLayerButton = LM.GUI.Button('Vector Layer', self.VECTOR_LAYER)
	layout:AddChild(self.vectorLayerButton, LM.GUI.ALIGN_LEFT, 0)

	self.switchLayerButton = LM.GUI.Button('Switch Layer', self.SWITCH_LAYER)
	layout:AddChild(self.switchLayerButton, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)

	self.addButton = LM.GUI.Button('Add ->', self.ADD_)
	layout:AddChild(self.addButton, LM.GUI.ALIGN_LEFT, 0)

	self.dlog = selectedPartsDialog:new()
	self.selectedPartsPopup = LM.GUI.PopupDialog('Selected Parts', false, 0)
	self.selectedPartsPopup:SetDialog(self.dlog)
	layout:AddChild(self.selectedPartsPopup, LM.GUI.ALIGN_LEFT, 0)

	layout:AddChild(LM.GUI.Divider(true), LM.GUI.ALIGN_FILL)
end

function VM_Folder_Templates:UpdateWidgets(moho)
	VM_Folder_Templates.folderNameInput:SetValue(self.folderName)

	VM_Folder_Templates.withInput:SetValue(self.with)

end

function VM_Folder_Templates:HandleMessage(moho, view, msg)
	if msg == self.FOLDER_NAME_ then
	
		-- print('Message FOLDER_NAME_ received')
	elseif msg == self.CHARACTER_TEMPLATE then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
	
		self:Create_Main_CharTemplate_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.BODY then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)	
		
		self:Create_Body_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()			
		
	elseif msg == self.ARMS then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)		
	
		self:Create_Arms_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()		
		
	elseif msg == self.LEGS then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Legs_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()			
		
	elseif msg == self.HEAD then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Head_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.FACE then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Face_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.EYES then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Eyes_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.MOUTH then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Mouth_Template_Folder(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.WITH then
	

		
	elseif msg == self.VECTOR_LAYER then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Bone_Group_With_Multiple_Vector_Layers(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.SWITCH_LAYER then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Bone_Group_With_Multiple_Switch_Layers(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	elseif msg == self.ADD_ then
	
		moho.document:SetDirty()
		moho.document:PrepUndo(nil)
		
		self:Create_Layer_From_Selected_Parts(moho)
		
		moho:UpdateUI()
		moho.layer:UpdateCurFrame()	
		
	else
		
	end
end

















-- ******************************************************************
-- ******************* Main Character Template **********************
-- ******************************************************************



function VM_Folder_Templates:Create_Main_CharTemplate_Folder(moho)


	local name = self.folderNameInput:Value(self.folderName)

	-- Create a new Bone Layer 
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_BONE, false)
	wrapperGroup:SetName(name)
	-- Add Color
	wrapperGroup:SetLabelColor(5)
	
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
	
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	
	
	
	
	function create_new_layer(name, color)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
		
		layer:SetName(name)
		
		-- Add Color
		layer:SetLabelColor(color)

		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	end
		

	create_new_layer('Face', 11)	
	create_new_layer('Head', 6)	
	create_new_layer('Neck', 6)	
	create_new_layer('Chest', 8)	
	create_new_layer('Torso', 1)	
	create_new_layer('Pelvis', 2)	
	
	
	-- Prefix
	if VM_Folder_Templates.l_R_ then
	
		create_new_layer('L_Arm', 3)	
		create_new_layer('L_Hand', 10)
		
		create_new_layer('R_Arm', 3)	
		create_new_layer('R_Hand', 10)
		
		create_new_layer('L_Leg', 4)	
		create_new_layer('L_Foot', 10)

		create_new_layer('R_Leg', 4)	
		create_new_layer('R_Foot', 10)		
		
		
		
	elseif VM_Folder_Templates.a_B_ then
	
		create_new_layer('A_Arm', 3)	
		create_new_layer('A_Hand', 10)
		
		create_new_layer('B_Arm', 3)	
		create_new_layer('B_Hand', 10)
		
		create_new_layer('A_Leg', 4)	
		create_new_layer('A_Foot', 10)

		create_new_layer('B_Leg', 4)	
		create_new_layer('B_Foot', 10)	


	elseif VM_Folder_Templates.f_B_ then
	
		create_new_layer('F_Arm', 3)	
		create_new_layer('F_Hand', 10)
		
		create_new_layer('B_Arm', 3)	
		create_new_layer('B_Hand', 10)
		
		create_new_layer('F_Leg', 4)	
		create_new_layer('F_Foot', 10)

		create_new_layer('B_Leg', 4)	
		create_new_layer('B_Foot', 10)		
	
	
	-- Suffix
	elseif VM_Folder_Templates._L_R then	

		create_new_layer('Arm_L', 3)	
		create_new_layer('Hand_L', 10)
		
		create_new_layer('Arm_R', 3)	
		create_new_layer('Hand_R', 10)
		
		create_new_layer('Leg_L', 4)	
		create_new_layer('Foot_L', 10)

		create_new_layer('Leg_R', 4)	
		create_new_layer('Foot_R', 10)		
	
	
	elseif VM_Folder_Templates._A_B then	
	
		create_new_layer('Arm_A', 3)	
		create_new_layer('Hand_A', 10)
		
		create_new_layer('Arm_B', 3)	
		create_new_layer('Hand_B', 10)
		
		create_new_layer('Leg_A', 4)	
		create_new_layer('Foot_A', 10)

		create_new_layer('Leg_B', 4)	
		create_new_layer('Foot_B', 10)		
	
	
	elseif VM_Folder_Templates._F_B then	
	
	
		create_new_layer('Arm_F', 3)	
		create_new_layer('Hand_F', 10)
		
		create_new_layer('Arm_B', 3)	
		create_new_layer('Hand_B', 10)
		
		create_new_layer('Leg_F', 4)	
		create_new_layer('Foot_F', 10)

		create_new_layer('Leg_B', 4)	
		create_new_layer('Foot_B', 10)	
	
	end
	


	moho:SetSelLayer(wrapperGroup)
	
	-- 'Hack' to release other Tools 
	moho:SetCurFrame(1)		
	moho:SetCurFrame(0)	


end


-- ******************************************************************
-- ******************************************************************
-- ******************************************************************







-- ******************************************************************
-- *******************  Generic Layer Templates  ********************
-- ******************************************************************

-- Body Template

function VM_Folder_Templates:Create_Body_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Body'
	-- local wrapperGroup = moho:CreateNewLayer(MOHO.LT_BONE, false)
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Body')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
			
	create_new_layer('Head')	
	create_new_layer('Neck')	
	create_new_layer('Shoulder')	
	create_new_layer('Chest')	
	create_new_layer('Spine')	
	create_new_layer('Torso')	
	create_new_layer('Pelvis')	
	create_new_layer('Hip')	

	
	moho:SetSelLayer(wrapperGroup)
	

end






-- Arms Template

function VM_Folder_Templates:Create_Arms_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Arms'
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Arms')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
	

	-- Prefix
	if VM_Folder_Templates.l_R_ then
	
		create_new_layer('L_Shoulder')
		create_new_layer('R_Shoulder')
	
		create_new_layer('L_Arm')	
		create_new_layer('R_Arm')	
		
		create_new_layer('L_Upper_Arm')
		create_new_layer('R_Upper_Arm')
		
		create_new_layer('L_Elbow')
		create_new_layer('R_Elbow')
		
		create_new_layer('L_Lower_Arm')
		create_new_layer('R_Lower_Arm')
		
		create_new_layer('L_Forearm')
		create_new_layer('R_Forearm')
	
		create_new_layer('L_Hand')
		create_new_layer('R_Hand')
		
		create_new_layer('L_Fingers')	
		create_new_layer('R_Fingers')	
	
		
		
	elseif VM_Folder_Templates.a_B_ then
	
		create_new_layer('A_Shoulder')
		create_new_layer('B_Shoulder')

		create_new_layer('A_Arm')	
		create_new_layer('B_Arm')

		create_new_layer('A_Upper_Arm')
		create_new_layer('B_Upper_Arm')
		
		create_new_layer('A_Elbow')
		create_new_layer('B_Elbow')
		
		create_new_layer('A_Lower_Arm')
		create_new_layer('B_Lower_Arm')
		
		create_new_layer('A_Forearm')
		create_new_layer('B_Forearm')
		
		create_new_layer('A_Hand')
		create_new_layer('B_Hand')
		
		create_new_layer('A_Fingers')	
		create_new_layer('B_Fingers')		


	elseif VM_Folder_Templates.f_B_ then
	

		create_new_layer('F_Shoulder')
		create_new_layer('B_Shoulder')

		create_new_layer('F_Arm')	
		create_new_layer('B_Arm')

		create_new_layer('F_Upper_Arm')
		create_new_layer('B_Upper_Arm')
		
		create_new_layer('F_Elbow')
		create_new_layer('B_Elbow')
		
		create_new_layer('F_Lower_Arm')
		create_new_layer('B_Lower_Arm')
		
		create_new_layer('F_Forearm')
		create_new_layer('B_Forearm')
		
		create_new_layer('F_Hand')
		create_new_layer('B_Hand')
		
		create_new_layer('F_Fingers')	
		create_new_layer('B_Fingers')



	
	-- Suffix
	elseif VM_Folder_Templates._L_R then	


		create_new_layer('Shoulder_L')
		create_new_layer('Shoulder_R')

		create_new_layer('Arm_L')	
		create_new_layer('Arm_R')

		create_new_layer('Upper_Arm_L')
		create_new_layer('Upper_Arm_R')
		
		create_new_layer('Elbow_L')
		create_new_layer('Elbow_R')
		
		create_new_layer('Lower_Arm_L')
		create_new_layer('Lower_Arm_R')
		
		create_new_layer('Forearm_L')
		create_new_layer('Forearm_R')
		
		create_new_layer('Hand_L')
		create_new_layer('Hand_R')
		
		create_new_layer('Fingers_L')	
		create_new_layer('Fingers_R')		
		
		
		
	
	elseif VM_Folder_Templates._A_B then	
	
		
		create_new_layer('Shoulder_A')
		create_new_layer('Shoulder_B')

		create_new_layer('Arm_A')	
		create_new_layer('Arm_B')

		create_new_layer('Upper_Arm_A')
		create_new_layer('Upper_Arm_B')
		
		create_new_layer('Elbow_A')
		create_new_layer('Elbow_B')
		
		create_new_layer('Lower_Arm_A')
		create_new_layer('Lower_Arm_B')
		
		create_new_layer('Forearm_A')
		create_new_layer('Forearm_B')
		
		create_new_layer('Hand_A')
		create_new_layer('Hand_B')
		
		create_new_layer('Fingers_A')	
		create_new_layer('Fingers_B')		
		
		
		
	elseif VM_Folder_Templates._F_B then	
	
	
		
		create_new_layer('Shoulder_F')
		create_new_layer('Shoulder_B')

		create_new_layer('Arm_F')	
		create_new_layer('Arm_B')

		create_new_layer('Upper_Arm_F')
		create_new_layer('Upper_Arm_B')
		
		create_new_layer('Elbow_F')
		create_new_layer('Elbow_B')
		
		create_new_layer('Lower_Arm_F')
		create_new_layer('Lower_Arm_B')
		
		create_new_layer('Forearm_F')
		create_new_layer('Forearm_B')
		
		create_new_layer('Hand_F')
		create_new_layer('Hand_B')
		
		create_new_layer('Fingers_F')	
		create_new_layer('Fingers_B')		
		
		
		
	
	end
	

	
	moho:SetSelLayer(wrapperGroup)
	

end





-- LEGS

function VM_Folder_Templates:Create_Legs_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Legs'
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Legs')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
	

	-- Prefix
	if VM_Folder_Templates.l_R_ then
	
		create_new_layer('L_Leg')
		create_new_layer('R_Leg')
	
		create_new_layer('L_Upper_Leg')	
		create_new_layer('R_Upper_Leg')	
		
		create_new_layer('L_Lower_Leg')
		create_new_layer('R_Lower_Leg')
		
		create_new_layer('L_Thigh')
		create_new_layer('R_Thigh')
		
		create_new_layer('L_Knee')
		create_new_layer('R_Knee')
		
		create_new_layer('L_Shin')
		create_new_layer('R_Shin')
	
		create_new_layer('L_Ankle')
		create_new_layer('R_Ankle')
		
		create_new_layer('L_Heel')	
		create_new_layer('R_Heel')	
	
		create_new_layer('L_Foot')	
		create_new_layer('R_Foot')			
		
		create_new_layer('L_Ball')	
		create_new_layer('R_Ball')	

		
		
	elseif VM_Folder_Templates.a_B_ then
	
		create_new_layer('A_Leg')
		create_new_layer('B_Leg')
	
		create_new_layer('A_Upper_Leg')	
		create_new_layer('B_Upper_Leg')	
		
		create_new_layer('A_Lower_Leg')
		create_new_layer('B_Lower_Leg')
		
		create_new_layer('A_Thigh')
		create_new_layer('B_Thigh')
		
		create_new_layer('A_Knee')
		create_new_layer('B_Knee')
		
		create_new_layer('A_Shin')
		create_new_layer('B_Shin')
	
		create_new_layer('A_Ankle')
		create_new_layer('B_Ankle')
		
		create_new_layer('A_Heel')	
		create_new_layer('B_Heel')	
	
		create_new_layer('A_Foot')	
		create_new_layer('B_Foot')			
		
		create_new_layer('A_Ball')	
		create_new_layer('B_Ball')		


	elseif VM_Folder_Templates.f_B_ then
	
		create_new_layer('F_Leg')
		create_new_layer('B_Leg')
	
		create_new_layer('F_Upper_Leg')	
		create_new_layer('B_Upper_Leg')	
		
		create_new_layer('F_Lower_Leg')
		create_new_layer('B_Lower_Leg')
		
		create_new_layer('F_Thigh')
		create_new_layer('B_Thigh')
		
		create_new_layer('F_Knee')
		create_new_layer('B_Knee')
		
		create_new_layer('F_Shin')
		create_new_layer('B_Shin')
	
		create_new_layer('F_Ankle')
		create_new_layer('B_Ankle')
		
		create_new_layer('F_Heel')	
		create_new_layer('B_Heel')	
	
		create_new_layer('F_Foot')	
		create_new_layer('B_Foot')			
		
		create_new_layer('F_Ball')	
		create_new_layer('B_Ball')	


	
	-- Suffix
	elseif VM_Folder_Templates._L_R then	


		create_new_layer('Leg_L')
		create_new_layer('Leg_R')
	
		create_new_layer('Upper_Leg_L')	
		create_new_layer('Upper_Leg_R')	
		
		create_new_layer('Lower_Leg_L')
		create_new_layer('Lower_Leg_R')
		
		create_new_layer('Thigh_L')
		create_new_layer('Thigh_R')
		
		create_new_layer('Knee_L')
		create_new_layer('Knee_R')
		
		create_new_layer('Shin_L')
		create_new_layer('Shin_R')
	
		create_new_layer('Ankle_L')
		create_new_layer('Ankle_R')
		
		create_new_layer('Heel_L')	
		create_new_layer('Heel_R')	
	
		create_new_layer('Foot_L')	
		create_new_layer('Foot_R')			
		
		create_new_layer('Ball_L')	
		create_new_layer('Ball_R')		
		
		
		
	
	elseif VM_Folder_Templates._A_B then	
	
		
		create_new_layer('Leg_A')
		create_new_layer('Leg_B')
	
		create_new_layer('Upper_Leg_A')	
		create_new_layer('Upper_Leg_B')	
		
		create_new_layer('Lower_Leg_A')
		create_new_layer('Lower_Leg_B')
		
		create_new_layer('Thigh_A')
		create_new_layer('Thigh_B')
		
		create_new_layer('Knee_A')
		create_new_layer('Knee_B')
		
		create_new_layer('Shin_A')
		create_new_layer('Shin_B')
	
		create_new_layer('Ankle_A')
		create_new_layer('Ankle_B')
		
		create_new_layer('Heel_A')	
		create_new_layer('Heel_B')	
	
		create_new_layer('Foot_A')	
		create_new_layer('Foot_B')			
		
		create_new_layer('Ball_A')	
		create_new_layer('Ball_B')			
		
		
		
	elseif VM_Folder_Templates._F_B then	
	
	
		
		create_new_layer('Leg_F')
		create_new_layer('Leg_B')
	
		create_new_layer('Upper_Leg_F')	
		create_new_layer('Upper_Leg_B')	
		
		create_new_layer('Lower_Leg_F')
		create_new_layer('Lower_Leg_B')
		
		create_new_layer('Thigh_F')
		create_new_layer('Thigh_B')
		
		create_new_layer('Knee_F')
		create_new_layer('Knee_B')
		
		create_new_layer('Shin_F')
		create_new_layer('Shin_B')
	
		create_new_layer('Ankle_F')
		create_new_layer('Ankle_B')
		
		create_new_layer('Heel_F')	
		create_new_layer('Heel_B')	
	
		create_new_layer('Foot_F')	
		create_new_layer('Foot_B')			
		
		create_new_layer('Ball_F')	
		create_new_layer('Ball_B')	
		
	
	end
	

	moho:SetSelLayer(wrapperGroup)
	
	
end






-- Head Template

function VM_Folder_Templates:Create_Head_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Head'
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Head')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
				
	create_new_layer('Temple')	
	create_new_layer('Hair')	
	create_new_layer('Forehead')	
	create_new_layer('Ears')	
	create_new_layer('Cheeks')
	
	

	-- Prefix
	if VM_Folder_Templates.l_R_ then
		create_new_layer('L_Ear')	
		create_new_layer('R_Ear')	
		create_new_layer('L_Cheek')	
		create_new_layer('R_Cheek')	
	
	elseif VM_Folder_Templates.a_B_ then	
		create_new_layer('A_Ear')	
		create_new_layer('B_Ear')	
		create_new_layer('A_Cheek')	
		create_new_layer('B_Cheek')
		
	elseif VM_Folder_Templates.f_B_ then
		create_new_layer('F_Ear')	
		create_new_layer('B_Ear')	
		create_new_layer('F_Cheek')	
		create_new_layer('B_Cheek')	
	
	-- Suffix
	elseif VM_Folder_Templates._L_R then
		create_new_layer('Ear_L')	
		create_new_layer('Ear_R')	
		create_new_layer('Cheek_L')	
		create_new_layer('Cheek_R')		
	
	elseif VM_Folder_Templates._A_B then
		create_new_layer('Ear_A')	
		create_new_layer('Ear_B')	
		create_new_layer('Cheek_A')	
		create_new_layer('Cheek_B')	
	
	elseif VM_Folder_Templates._F_B then	
		create_new_layer('Ear_F')	
		create_new_layer('Ear_B')	
		create_new_layer('Cheek_F')	
		create_new_layer('Cheek_B')	
	
	
	
	end
	
	create_new_layer('Nose')	
	create_new_layer('Chin')	
	create_new_layer('Jaw')	
	create_new_layer('Moustache')	
	create_new_layer('Beard')	

	
	moho:SetSelLayer(wrapperGroup)
	
	
end


--************************************************************




-- Face Template

function VM_Folder_Templates:Create_Face_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Face'
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Face')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
				
	create_new_layer('Eyebrows')	
	create_new_layer('Eyelids')	
	create_new_layer('Eyes')	
	create_new_layer('Eyelashes')	
	create_new_layer('Pupils')	
	create_new_layer('Iris')	
	
	

	-- Prefix
	if VM_Folder_Templates.l_R_ then
		create_new_layer('L_Ear')	
		create_new_layer('R_Ear')	
		create_new_layer('L_Cheek')	
		create_new_layer('R_Cheek')
		
		create_new_layer('L_Eyebrow')	
		create_new_layer('R_Eyebrow')	
		create_new_layer('L_Eyelid_Upper')	
		create_new_layer('R_Eyelid_Upper')	
		create_new_layer('L_Eyelid_Lower')	
		create_new_layer('R_Eyelid_Lower')	
		create_new_layer('L_Eye')	
		create_new_layer('R_Eye')	
		create_new_layer('L_Pupil')	
		create_new_layer('R_Pupil')	
		create_new_layer('L_Iris')	
		create_new_layer('R_Iris')	
	
	elseif VM_Folder_Templates.a_B_ then	
		create_new_layer('A_Ear')	
		create_new_layer('B_Ear')	
		create_new_layer('A_Cheek')	
		create_new_layer('B_Cheek')
		
		create_new_layer('A_Eyebrow')	
		create_new_layer('B_Eyebrow')	
		create_new_layer('A_Eyelid_Upper')	
		create_new_layer('B_Eyelid_Upper')	
		create_new_layer('A_Eyelid_Lower')	
		create_new_layer('B_Eyelid_Lower')	
		create_new_layer('A_Eye')	
		create_new_layer('B_Eye')	
		create_new_layer('A_Pupil')	
		create_new_layer('B_Pupil')	
		create_new_layer('A_Iris')	
		create_new_layer('B_Iris')			
		
	elseif VM_Folder_Templates.f_B_ then
		create_new_layer('F_Ear')	
		create_new_layer('B_Ear')	
		create_new_layer('F_Cheek')	
		create_new_layer('B_Cheek')	
		
		create_new_layer('F_Eyebrow')	
		create_new_layer('B_Eyebrow')	
		create_new_layer('F_Eyelid_Upper')	
		create_new_layer('B_Eyelid_Upper')	
		create_new_layer('F_Eyelid_Lower')	
		create_new_layer('B_Eyelid_Lower')	
		create_new_layer('F_Eye')	
		create_new_layer('B_Eye')	
		create_new_layer('F_Pupil')	
		create_new_layer('B_Pupil')	
		create_new_layer('F_Iris')	
		create_new_layer('B_Iris')		
	
	-- Suffix
	elseif VM_Folder_Templates._L_R then
		create_new_layer('Ear_L')	
		create_new_layer('Ear_R')	
		create_new_layer('Cheek_L')	
		create_new_layer('Cheek_R')	

		create_new_layer('Eyebrow_L')	
		create_new_layer('Eyebrow_R')	
		create_new_layer('Eyelid_Upper_L')	
		create_new_layer('Eyelid_Upper_R')	
		create_new_layer('Eyelid_Lower_L')	
		create_new_layer('Eyelid_Lower_R')	
		create_new_layer('Eye_L')	
		create_new_layer('Eye_R')	
		create_new_layer('Pupil_L')	
		create_new_layer('Pupil_R')	
		create_new_layer('Iris_L')	
		create_new_layer('Iris_R')	
		
	
	elseif VM_Folder_Templates._A_B then
		create_new_layer('Ear_A')	
		create_new_layer('Ear_B')	
		create_new_layer('Cheek_A')	
		create_new_layer('Cheek_B')	
		
		create_new_layer('Eyebrow_A')	
		create_new_layer('Eyebrow_B')	
		create_new_layer('Eyelid_Upper_A')	
		create_new_layer('Eyelid_Upper_B')	
		create_new_layer('Eyelid_Lower_A')	
		create_new_layer('Eyelid_Lower_B')	
		create_new_layer('Eye_A')	
		create_new_layer('Eye_B')	
		create_new_layer('Pupil_A')	
		create_new_layer('Pupil_B')	
		create_new_layer('Iris_A')	
		create_new_layer('Iris_B')		
		
	
	elseif VM_Folder_Templates._F_B then	
		create_new_layer('Ear_F')	
		create_new_layer('Ear_B')	
		create_new_layer('Cheek_F')	
		create_new_layer('Cheek_B')	
	
		create_new_layer('Eyebrow_F')	
		create_new_layer('Eyebrow_B')	
		create_new_layer('Eyelid_Upper_F')	
		create_new_layer('Eyelid_Upper_B')	
		create_new_layer('Eyelid_Lower_F')	
		create_new_layer('Eyelid_Lower_B')	
		create_new_layer('Eye_F')	
		create_new_layer('Eye_B')	
		create_new_layer('Pupil_F')	
		create_new_layer('Pupil_B')	
		create_new_layer('Iris_F')	
		create_new_layer('Iris_B')		
	
	
	
	end
	


	create_new_layer('Nose')	
	create_new_layer('Mouth')	
	create_new_layer('Lip_Upper')	
	create_new_layer('Lip_Lower')	
	create_new_layer('Teeth')	
	create_new_layer('Tongue')	
	create_new_layer('Chin')	
	create_new_layer('Jaw')	
	create_new_layer('Moustache')	
	create_new_layer('Beard')	

	
	moho:SetSelLayer(wrapperGroup)
	
		
end


--************************************************************




-- Eyes Template

function VM_Folder_Templates:Create_Eyes_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Eyes'
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Eyes')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
				
	create_new_layer('Eyebrows')	
	create_new_layer('Eyelids')		
	create_new_layer('Eyelashes')	
	create_new_layer('Pupils')	
	create_new_layer('Iris')	
	
	

	-- Prefix
	if VM_Folder_Templates.l_R_ then

		create_new_layer('L_Eyebrow')	
		create_new_layer('R_Eyebrow')	
		create_new_layer('L_Eyelid_Upper')	
		create_new_layer('R_Eyelid_Upper')	
		create_new_layer('L_Eyelid_Lower')	
		create_new_layer('R_Eyelid_Lower')	
		create_new_layer('L_Eye')	
		create_new_layer('R_Eye')	
		create_new_layer('L_Pupil')	
		create_new_layer('R_Pupil')	
		create_new_layer('L_Iris')	
		create_new_layer('R_Iris')	
	
	elseif VM_Folder_Templates.a_B_ then	

		create_new_layer('A_Eyebrow')	
		create_new_layer('B_Eyebrow')	
		create_new_layer('A_Eyelid_Upper')	
		create_new_layer('B_Eyelid_Upper')	
		create_new_layer('A_Eyelid_Lower')	
		create_new_layer('B_Eyelid_Lower')	
		create_new_layer('A_Eye')	
		create_new_layer('B_Eye')	
		create_new_layer('A_Pupil')	
		create_new_layer('B_Pupil')	
		create_new_layer('A_Iris')	
		create_new_layer('B_Iris')			
		
	elseif VM_Folder_Templates.f_B_ then

		create_new_layer('F_Eyebrow')	
		create_new_layer('B_Eyebrow')	
		create_new_layer('F_Eyelid_Upper')	
		create_new_layer('B_Eyelid_Upper')	
		create_new_layer('F_Eyelid_Lower')	
		create_new_layer('B_Eyelid_Lower')	
		create_new_layer('F_Eye')	
		create_new_layer('B_Eye')	
		create_new_layer('F_Pupil')	
		create_new_layer('B_Pupil')	
		create_new_layer('F_Iris')	
		create_new_layer('B_Iris')		
	
	-- Suffix
	elseif VM_Folder_Templates._L_R then

		create_new_layer('Eyebrow_L')	
		create_new_layer('Eyebrow_R')	
		create_new_layer('Eyelid_Upper_L')	
		create_new_layer('Eyelid_Upper_R')	
		create_new_layer('Eyelid_Lower_L')	
		create_new_layer('Eyelid_Lower_R')	
		create_new_layer('Eye_L')	
		create_new_layer('Eye_R')	
		create_new_layer('Pupil_L')	
		create_new_layer('Pupil_R')	
		create_new_layer('Iris_L')	
		create_new_layer('Iris_R')	
		
	
	elseif VM_Folder_Templates._A_B then

		create_new_layer('Eyebrow_A')	
		create_new_layer('Eyebrow_B')	
		create_new_layer('Eyelid_Upper_A')	
		create_new_layer('Eyelid_Upper_B')	
		create_new_layer('Eyelid_Lower_A')	
		create_new_layer('Eyelid_Lower_B')	
		create_new_layer('Eye_A')	
		create_new_layer('Eye_B')	
		create_new_layer('Pupil_A')	
		create_new_layer('Pupil_B')	
		create_new_layer('Iris_A')	
		create_new_layer('Iris_B')		
		
	
	elseif VM_Folder_Templates._F_B then	

		create_new_layer('Eyebrow_F')	
		create_new_layer('Eyebrow_B')	
		create_new_layer('Eyelid_Upper_F')	
		create_new_layer('Eyelid_Upper_B')	
		create_new_layer('Eyelid_Lower_F')	
		create_new_layer('Eyelid_Lower_B')	
		create_new_layer('Eye_F')	
		create_new_layer('Eye_B')	
		create_new_layer('Pupil_F')	
		create_new_layer('Pupil_B')	
		create_new_layer('Iris_F')	
		create_new_layer('Iris_B')		
	
	
	end
	

	moho:SetSelLayer(wrapperGroup)
	
	
end




--************************************************************




-- Mouth Template

function VM_Folder_Templates:Create_Mouth_Template_Folder(moho)

	-- Create a new Bone Layer Group 'Mouth'
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_GROUP, false)
	wrapperGroup:SetName('Mouth')
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
				
	create_new_layer('Lips')	
	create_new_layer('Lip_Upper')	
	create_new_layer('Lip_Lower')	
	create_new_layer('Teeth')	
	create_new_layer('Teeth_Upper')	
	create_new_layer('Teeth_Lower')	
	create_new_layer('Tongue')
	
	
	moho:SetSelLayer(wrapperGroup)
	
 	
end


--************************************************************





-- Create Bone Group with Multiple Vector layers

function VM_Folder_Templates:Create_Bone_Group_With_Multiple_Vector_Layers(moho)


	local name = self.folderNameInput:Value(self.folderName)
	
	local counter = self.withInput:Value(self.with)
	

	
	-- Create a new Bone Layer Group
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_BONE, false)
	wrapperGroup:SetName(name)
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
	
	for v = 1, counter do
	
		create_new_layer(name..'_'..v)	
	
	end
			

	
	
	moho:SetSelLayer(wrapperGroup)
	
	-- Release other Tools 
	moho:SetCurFrame(1)		
	moho:SetCurFrame(0)		
	
	
end


--************************************************************




-- Create Bone Group with Multiple Switch layers

function VM_Folder_Templates:Create_Bone_Group_With_Multiple_Switch_Layers(moho)


	local name = self.folderNameInput:Value(self.folderName)
	
	local counter = self.withInput:Value(self.with)
	

	
	-- Create a new Bone Layer Group
	local wrapperGroup = moho:CreateNewLayer(MOHO.LT_BONE, false)
	wrapperGroup:SetName(name)
		
	-- Convert to Group
	moho:LayerAsGroup(wrapperGroup)
		
	-- Enable Animated Layer Order
	wrapperGroup:EnableLayerOrdering(true)
	wrapperGroup:Expand(false)	

		
		-- Create Layer
		
	function create_new_layer(name)
		local layer = moho:CreateNewLayer(MOHO.LT_SWITCH, false)
			
		layer:SetName(name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

		moho:PlaceLayerInGroup(layer, wrapperGroup, top, false)
	
	end
	
	
	-- Create Layer
	
	for v = 1, counter do
	
		create_new_layer(name..'_'..v)	
	
	end
			

	
	
	moho:SetSelLayer(wrapperGroup)
	
	-- Release other Tools 
	moho:SetCurFrame(1)		
	moho:SetCurFrame(0)		
	
	
end



--************************************************************








-- Create layers from Selected Parts

function VM_Folder_Templates:Create_Layer_From_Selected_Parts(moho)


			
	function set_to_false()

		VM_Folder_Templates.body = false
		--VM_Folder_Templates.head = false
		VM_Folder_Templates.neck = false
		VM_Folder_Templates.shoulder = false
		VM_Folder_Templates.chest = false
		VM_Folder_Templates.breasts = false
		VM_Folder_Templates.spine = false
		VM_Folder_Templates.torso = false
		VM_Folder_Templates.pelvis = false
		VM_Folder_Templates.hip = false
		VM_Folder_Templates.arm = false
		VM_Folder_Templates.upper_Arm = false
		VM_Folder_Templates.lower_Arm = false
		VM_Folder_Templates.elbow = false
		VM_Folder_Templates.forearm = false
		VM_Folder_Templates.hand = false
		VM_Folder_Templates.fingers = false
		VM_Folder_Templates.leg = false
		VM_Folder_Templates.upper_Leg = false
		VM_Folder_Templates.lower_Leg = false
		VM_Folder_Templates.thigh = false
		VM_Folder_Templates.knee = false
		VM_Folder_Templates.shin = false
		VM_Folder_Templates.ankle = false
		VM_Folder_Templates.heel = false
		VM_Folder_Templates.foot = false
		VM_Folder_Templates.ball = false
		VM_Folder_Templates.head = false
		VM_Folder_Templates.temple = false
		VM_Folder_Templates.hair = false
		VM_Folder_Templates.forehead = false
		VM_Folder_Templates.face = false
		VM_Folder_Templates.ear = false
		VM_Folder_Templates.cheek = false
		VM_Folder_Templates.nose = false
		VM_Folder_Templates.chin = false
		VM_Folder_Templates.jaw = false
		VM_Folder_Templates.mouth = false
		VM_Folder_Templates.lip = false
		VM_Folder_Templates.teeth = false
		VM_Folder_Templates.tongue = false
		VM_Folder_Templates.eyebrow = false
		VM_Folder_Templates.eyelid = false
		VM_Folder_Templates.eyelashes = false
		VM_Folder_Templates.eye = false
		VM_Folder_Templates.pupil = false
		VM_Folder_Templates.iris = false	
			
	end			
	
	

	
	function get_part_name()
	
		for i, v in pairs(VM_Folder_Templates) do
		
			if v == true and i~='l_R_' and i~='a_B_' and i~='f_B_' and i~='_L_R' and i~='_A_B' and i~='_F_B'  then

			local name = tostring(i)
				 
			set_to_false()
			
			return name
				
			end

		end
		
	end
 
	local p_name = get_part_name()
	

	-- Create Layer
	
	function create_new_layer()
		local layer = moho:CreateNewLayer(MOHO.LT_VECTOR, false)
			
		layer:SetName(p_name)
			
		moho:SetSelLayer(layer)
		moho:UpdateUI()	

	end
 
	create_new_layer()
	
	
 	
end



--************************************************************





-- ******************************************************************
-- *******************  Generic Layer Template  *********************
-- ******************************************************************