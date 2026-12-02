-- ===== ALEXANDER HUB (OASISUI + INTRO CON DESVANECIMIENTO + SHOT TRIGGER) =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local MaterialService = game:GetService("MaterialService")
local workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
while not player do task.wait() player = Players.LocalPlayer end

local playerGui = player:WaitForChild("PlayerGui", 20)
if not playerGui then return end
task.wait(0.25)

local camera = workspace.CurrentCamera

-- ================= ESTADO GLOBAL =================
local State = {
	AutoShoot = false,
	AutoShootAgresivo = false,
	AutoShootTarget = "Cabeza",
	EquipGun = false,
	SilentAim = false,
	SilentAimFOV = false,
	SilentAimTarget = "Cabeza",
	ShowFOV = false,
	FOVRadius = 120,
	TeamCheck = true,

	ESP = false,
	ESPLines = false,
	ESPBoxes = false,
	ESPGlow = true,
	VisualColor = "Suave",

	GraphicMode = "Normal",
	IndoorLight = false,

	AutoEventFarm = false,
	AutoTPMain = false,
	AutoTPAlt = false,
	DuelType = "1v1",
	PlatformRow = "Right Platforms",

	Fly = false,
	FlySpeed = 55,
	Speed = false,
	SpeedValue = 26,
	SpeedRandom = true,

	KillAll = false,
	KillJitter = 0.8,
	KillRadius = 5,
	KillMaxDist = 400,
	KillMoveSpeed = 30,
	KillSwingSpeed = 0.3,
	KillCrosshair = false,
	KillOnlyKnife = true,
	KillInstant = false,

	Hitbox = false,
	HitboxInvisible = false,
	HitboxSize = 4.5,
	HitboxName = "Cuerpo",
	HitboxBig = false,
	HitboxBigInvisible = false,
	HitboxBigSize = 9,
	ShotTrigger = false,

	SelectedAnimPack = "Ninguno",
	MixIdle = "Ninguno",
	MixWalk = "Ninguno",
	MixRun = "Ninguno",
	MixJump = "Ninguno",
	MixFall = "Ninguno",
	MixClimb = "Ninguno",
}

local visualCurrentColor = Color3.fromRGB(165, 180, 245)
local activeAnimSet = nil
local originalAnimSet = nil
local savedHitboxSizeBeforeTrigger = nil

-- ================= SISTEMA GRÁFICO (NORMAL / BETA) =================
local ultra2Enabled = false
local realisticLightEnabled = false

if _G.DuelosU2_MapConn then
	_G.DuelosU2_MapConn:Disconnect()
	_G.DuelosU2_MapConn = nil
end
for _, child in ipairs(workspace:GetChildren()) do
	if string.find(child.Name, "DuelosU2_") then
		child:Destroy()
	end
end

local OriginalLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	GeographicLatitude = Lighting.GeographicLatitude,
	ExposureCompensation = Lighting.ExposureCompensation,
	ShadowSoftness = Lighting.ShadowSoftness,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	ColorShift_Top = Lighting.ColorShift_Top,
	ColorShift_Bottom = Lighting.ColorShift_Bottom,
	EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
	EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
	GlobalShadows = Lighting.GlobalShadows,
}

local DisabledEffects = {}
local CharacterConnections = {}
local CharDescendantConnections = {}
local ModifiedParts = {}
local WeaponLights = {}

local GRAPHIC_CONFIG = {
	clockTime = 14.2,
	latitude = 25,
	brightness = 1.9,
	exposure = 0.0,
	softness = 0.15,
	ambient = Color3.fromRGB(95, 100, 118),
	outdoorAmbient = Color3.fromRGB(125, 132, 152),
	shiftTop = Color3.fromRGB(255, 246, 232),
	shiftBottom = Color3.fromRGB(95, 102, 125),
	ccBrightness = 0.01,
	ccContrast = 0.12,
	ccSaturation = 0.08,
	ccTint = Color3.fromRGB(255, 255, 255),
	bloomIntensity = 0.14,
	bloomSize = 16,
	bloomThreshold = 1.25,
	sunIntensity = 0.10,
	sunSpread = 0.45,
	weaponLightBrightness = 1.2,
	weaponLightRange = 8,
	indoorAmbient = Color3.fromRGB(115, 120, 138),
	indoorOutdoorAmbient = Color3.fromRGB(140, 146, 166),
	indoorBrightness = 2.05,
	indoorExposure = 0.04,
}

local function configureEngine()
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	pcall(function() MaterialService.Use2022Materials = true end)
end

local function isNeutralColor(c)
	local _, s, v = c:ToHSV()
	return s < 0.14 or (v > 0.95 and s < 0.18) or v < 0.08
end

local function detectTrueWeaponColor(container)
	if not container then return Color3.fromRGB(120, 210, 255) end
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("Light") and d.Name ~= "DuelosU2_WeaponLight" then
			if not isNeutralColor(d.Color) then
				local h, s, v = d.Color:ToHSV()
				return Color3.fromHSV(h, math.clamp(s, 0.5, 1.0), math.clamp(v, 0.75, 1.0))
			end
		end
	end
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 0.95 then
			local _, s, v = d.Color:ToHSV()
			if s >= 0.2 and v >= 0.2 then
				return d.Color
			end
		end
	end
	return Color3.fromRGB(120, 210, 255)
end

local function isWeaponLikeName(name)
	local lower = string.lower(name or "")
	local keys = {
		"gun", "pistol", "revolver", "rifle", "shotgun", "sniper", "smg",
		"sword", "blade", "knife", "dagger", "axe", "hammer", "bow", "wand",
		"weapon", "weap", "duel", "sheriff", "deagle", "ak", "m4"
	}
	for _, k in ipairs(keys) do
		if string.find(lower, k, 1, true) then return true end
	end
	return false
end

local function applyWeaponLife(weaponObj)
	if not weaponObj or not ultra2Enabled then return end
	if not (weaponObj:IsA("Tool") or weaponObj:IsA("Model")) then return end
	local anchor = weaponObj:FindFirstChild("Handle") or (weaponObj:IsA("Model") and weaponObj.PrimaryPart)
	if not anchor then
		for _, d in ipairs(weaponObj:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.95 then
				anchor = d
				break
			end
		end
	end
	if anchor then
		local light = WeaponLights[weaponObj]
		if not light or not light.Parent then
			light = anchor:FindFirstChild("DuelosU2_WeaponLight")
		end
		if not light then
			light = Instance.new("PointLight")
			light.Name = "DuelosU2_WeaponLight"
			light.Shadows = false
			light.Parent = anchor
		end
		light.Color = detectTrueWeaponColor(weaponObj)
		light.Brightness = GRAPHIC_CONFIG.weaponLightBrightness
		light.Range = GRAPHIC_CONFIG.weaponLightRange
		WeaponLights[weaponObj] = light
	end
end

local function tunePart(part)
	if not part or not part:IsA("BasePart") or part.Transparency >= 0.98 then return end
	if not ModifiedParts[part] then
		ModifiedParts[part] = { CastShadow = part.CastShadow }
	end
	part.CastShadow = true
end

local function tuneCharacter(character)
	if not character or not ultra2Enabled then return end
	if CharDescendantConnections[character] then
		CharDescendantConnections[character]:Disconnect()
		CharDescendantConnections[character] = nil
	end
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			tunePart(desc)
		elseif desc:IsA("Tool") or (desc:IsA("Model") and isWeaponLikeName(desc.Name)) then
			applyWeaponLife(desc)
		end
	end
	CharDescendantConnections[character] = character.DescendantAdded:Connect(function(desc)
		if not ultra2Enabled then return end
		if desc:IsA("BasePart") then
			tunePart(desc)
		elseif desc:IsA("Tool") or (desc:IsA("Model") and isWeaponLikeName(desc.Name)) then
			applyWeaponLife(desc)
		end
	end)
end

local function scanPlayerTools(plr)
	if not plr or not ultra2Enabled then return end
	local backpack = plr:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") then applyWeaponLife(item) end
		end
	end
	if plr.Character then
		for _, item in ipairs(plr.Character:GetChildren()) do
			if item:IsA("Tool") or (item:IsA("Model") and isWeaponLikeName(item.Name)) then
				applyWeaponLife(item)
			end
		end
	end
end

local function tuneEverything()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			tunePart(obj)
		elseif obj:IsA("Tool") or (obj:IsA("Model") and isWeaponLikeName(obj.Name)) then
			applyWeaponLife(obj)
		end
	end
	if not _G.DuelosU2_MapConn then
		_G.DuelosU2_MapConn = workspace.DescendantAdded:Connect(function(desc)
			if not ultra2Enabled then return end
			if desc:IsA("BasePart") then
				tunePart(desc)
			elseif desc:IsA("Tool") or (desc:IsA("Model") and isWeaponLikeName(desc.Name)) then
				applyWeaponLife(desc)
			end
		end)
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character then tuneCharacter(plr.Character) end
		scanPlayerTools(plr)
	end
end

local function restoreAllParts()
	for char, conn in pairs(CharDescendantConnections) do
		if conn then conn:Disconnect() end
		CharDescendantConnections[char] = nil
	end
	for part, oldData in pairs(ModifiedParts) do
		if part and part.Parent then
			pcall(function() part.CastShadow = oldData.CastShadow end)
		end
	end
	table.clear(ModifiedParts)
	for _, wLight in pairs(WeaponLights) do
		if wLight and wLight.Parent then wLight:Destroy() end
	end
	table.clear(WeaponLights)
	if _G.DuelosU2_MapConn then
		_G.DuelosU2_MapConn:Disconnect()
		_G.DuelosU2_MapConn = nil
	end
end

local function hookPlayerGraphic(plr)
	if CharacterConnections[plr] then
		CharacterConnections[plr]:Disconnect()
		CharacterConnections[plr] = nil
	end
	if ultra2Enabled then
		if plr.Character then tuneCharacter(plr.Character) end
		scanPlayerTools(plr)
	end
	CharacterConnections[plr] = plr.CharacterAdded:Connect(function(char)
		task.wait(0.15)
		if ultra2Enabled then
			tuneCharacter(char)
			scanPlayerTools(plr)
		end
	end)
end

local function syncIndoorRealisticLight()
	if not ultra2Enabled then return end
	if realisticLightEnabled then
		Lighting.Ambient = GRAPHIC_CONFIG.indoorAmbient
		Lighting.OutdoorAmbient = GRAPHIC_CONFIG.indoorOutdoorAmbient
		Lighting.Brightness = GRAPHIC_CONFIG.indoorBrightness
		Lighting.ExposureCompensation = GRAPHIC_CONFIG.indoorExposure
	else
		Lighting.Ambient = GRAPHIC_CONFIG.ambient
		Lighting.OutdoorAmbient = GRAPHIC_CONFIG.outdoorAmbient
		Lighting.Brightness = GRAPHIC_CONFIG.brightness
		Lighting.ExposureCompensation = GRAPHIC_CONFIG.exposure
	end
end

local function restoreOriginalGraphics()
	ultra2Enabled = false
	realisticLightEnabled = false
	State.GraphicMode = "Normal"
	State.IndoorLight = false
	for _, child in ipairs(Lighting:GetChildren()) do
		if string.find(child.Name, "DuelosU2_") then child:Destroy() end
	end
	for _, eff in ipairs(DisabledEffects) do
		if eff and eff.Parent then eff.Enabled = true end
	end
	table.clear(DisabledEffects)
	for prop, val in pairs(OriginalLighting) do
		pcall(function() Lighting[prop] = val end)
	end
	restoreAllParts()
end

local function applyUltra2Graphics()
	ultra2Enabled = true
	State.GraphicMode = "Beta"
	local p = GRAPHIC_CONFIG
	pcall(configureEngine)
	for _, child in ipairs(Lighting:GetChildren()) do
		if not string.find(child.Name, "DuelosU2_") and child:IsA("PostEffect") and child.Enabled then
			child.Enabled = false
			table.insert(DisabledEffects, child)
		end
	end
	for _, child in ipairs(Lighting:GetChildren()) do
		if string.find(child.Name, "DuelosU2_") then child:Destroy() end
	end
	pcall(function()
		Lighting.GlobalShadows = true
		Lighting.Brightness = p.brightness
		Lighting.ClockTime = p.clockTime
		Lighting.GeographicLatitude = p.latitude
		Lighting.ExposureCompensation = p.exposure
		Lighting.ShadowSoftness = p.softness
		Lighting.Ambient = p.ambient
		Lighting.OutdoorAmbient = p.outdoorAmbient
		Lighting.ColorShift_Top = p.shiftTop
		Lighting.ColorShift_Bottom = p.shiftBottom
		Lighting.EnvironmentDiffuseScale = 0.75
		Lighting.EnvironmentSpecularScale = 0.65
	end)

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "DuelosU2_Color"
	cc.Brightness = p.ccBrightness
	cc.Contrast = p.ccContrast
	cc.Saturation = p.ccSaturation
	cc.TintColor = p.ccTint
	cc.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Name = "DuelosU2_Bloom"
	bloom.Intensity = p.bloomIntensity
	bloom.Size = p.bloomSize
	bloom.Threshold = p.bloomThreshold
	bloom.Parent = Lighting

	local sun = Instance.new("SunRaysEffect")
	sun.Name = "DuelosU2_Sun"
	sun.Intensity = p.sunIntensity
	sun.Spread = p.sunSpread
	sun.Parent = Lighting

	pcall(syncIndoorRealisticLight)
	pcall(tuneEverything)
end

Players.PlayerAdded:Connect(hookPlayerGraphic)
Players.PlayerRemoving:Connect(function(plr)
	if CharacterConnections[plr] then
		CharacterConnections[plr]:Disconnect()
		CharacterConnections[plr] = nil
	end
end)
for _, plr in ipairs(Players:GetPlayers()) do
	hookPlayerGraphic(plr)
end

-- ================= 1. SECUENCIA DE INICIO CON DESVANECIMIENTO =================
local function fadeOutGuiObject(obj, duration)
	if not obj or not obj.Parent then return end
	local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local goals = {}
	if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("TextLabel") then
		goals.BackgroundTransparency = 1
	end
	if obj:IsA("TextButton") or obj:IsA("TextLabel") then
		goals.TextTransparency = 1
	end
	if obj:IsA("UIStroke") then
		goals.Transparency = 1
	end
	if next(goals) then
		TweenService:Create(obj, info, goals):Play()
	end
	for _, desc in ipairs(obj:GetDescendants()) do
		local dGoals = {}
		if desc:IsA("Frame") or desc:IsA("TextButton") or desc:IsA("TextLabel") then
			dGoals.BackgroundTransparency = 1
		end
		if desc:IsA("TextButton") or desc:IsA("TextLabel") then
			dGoals.TextTransparency = 1
		end
		if desc:IsA("UIStroke") then
			dGoals.Transparency = 1
		end
		if next(dGoals) then
			TweenService:Create(desc, info, dGoals):Play()
		end
	end
end

local function runIntroSequence()
	for _, oldName in ipairs({ "AlexDropIntro", "AlexCleanIntro", "AlexNuevaAnimacionGui", "AlexFullIntroGui", "AlexIntroV2", "AlexIntroFlow", "AlexImprovedIntro" }) do
		local old = playerGui:FindFirstChild(oldName)
		if old then pcall(function() old:Destroy() end) end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "AlexIntroFlow"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 2147483647
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	gui.Parent = playerGui

	local fondo = Instance.new("Frame")
	fondo.Size = UDim2.fromScale(1, 1)
	fondo.BackgroundColor3 = Color3.fromRGB(9, 9, 12)
	fondo.BorderSizePixel = 0
	fondo.ZIndex = 1
	fondo.Parent = gui

	local btnComenzar = Instance.new("TextButton")
	btnComenzar.Size = UDim2.fromOffset(176, 46)
	btnComenzar.AnchorPoint = Vector2.new(0.5, 0.5)
	btnComenzar.Position = UDim2.fromScale(0.5, 0.5)
	btnComenzar.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
	btnComenzar.BorderSizePixel = 0
	btnComenzar.Font = Enum.Font.GothamBold
	btnComenzar.TextSize = 15
	btnComenzar.TextColor3 = Color3.fromRGB(240, 240, 246)
	btnComenzar.Text = "Comenzar"
	btnComenzar.ZIndex = 10
	btnComenzar.Parent = fondo
	Instance.new("UICorner", btnComenzar).CornerRadius = UDim.new(0, 9)

	local sStart = Instance.new("UIStroke", btnComenzar)
	sStart.Color = Color3.fromRGB(70, 70, 84)
	sStart.Thickness = 1

	local started = false
	btnComenzar.MouseButton1Click:Connect(function()
		if started then return end
		started = true
		btnComenzar.Active = false
		fadeOutGuiObject(btnComenzar, 0.75)
	end)

	repeat task.wait() until started
	task.wait(0.78)
	btnComenzar:Destroy()

	local pickerBox = Instance.new("Frame")
	pickerBox.Size = UDim2.fromOffset(276, 118)
	pickerBox.AnchorPoint = Vector2.new(0.5, 0.5)
	pickerBox.Position = UDim2.fromScale(0.5, 0.5)
	pickerBox.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
	pickerBox.BackgroundTransparency = 1
	pickerBox.BorderSizePixel = 0
	pickerBox.ZIndex = 10
	pickerBox.Parent = fondo
	Instance.new("UICorner", pickerBox).CornerRadius = UDim.new(0, 12)

	local pickerStroke = Instance.new("UIStroke", pickerBox)
	pickerStroke.Color = Color3.fromRGB(68, 68, 84)
	pickerStroke.Thickness = 1
	pickerStroke.Transparency = 1

	local pickerTitle = Instance.new("TextLabel")
	pickerTitle.Size = UDim2.new(1, -20, 0, 30)
	pickerTitle.Position = UDim2.new(0, 10, 0, 10)
	pickerTitle.BackgroundTransparency = 1
	pickerTitle.Font = Enum.Font.GothamBold
	pickerTitle.TextSize = 14
	pickerTitle.TextColor3 = Color3.fromRGB(242, 242, 248)
	pickerTitle.Text = "Selecciona el estilo gráfico"
	pickerTitle.TextTransparency = 1
	pickerTitle.ZIndex = 11
	pickerTitle.Parent = pickerBox

	local btnNormal = Instance.new("TextButton")
	btnNormal.Size = UDim2.new(0.45, 0, 0, 42)
	btnNormal.Position = UDim2.new(0.035, 0, 1, -54)
	btnNormal.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
	btnNormal.BackgroundTransparency = 1
	btnNormal.BorderSizePixel = 0
	btnNormal.Font = Enum.Font.GothamMedium
	btnNormal.TextSize = 13
	btnNormal.TextColor3 = Color3.fromRGB(232, 232, 238)
	btnNormal.TextTransparency = 1
	btnNormal.Text = "Gráfico Normal"
	btnNormal.ZIndex = 11
	btnNormal.Parent = pickerBox
	Instance.new("UICorner", btnNormal).CornerRadius = UDim.new(0, 8)

	local btnBeta = Instance.new("TextButton")
	btnBeta.Size = UDim2.new(0.45, 0, 0, 42)
	btnBeta.Position = UDim2.new(0.515, 0, 1, -54)
	btnBeta.BackgroundColor3 = Color3.fromRGB(92, 74, 152)
	btnBeta.BackgroundTransparency = 1
	btnBeta.BorderSizePixel = 0
	btnBeta.Font = Enum.Font.GothamBold
	btnBeta.TextSize = 13
	btnBeta.TextColor3 = Color3.fromRGB(255, 255, 255)
	btnBeta.TextTransparency = 1
	btnBeta.Text = "Gráfico Beta"
	btnBeta.ZIndex = 11
	btnBeta.Parent = pickerBox
	Instance.new("UICorner", btnBeta).CornerRadius = UDim.new(0, 8)

	TweenService:Create(pickerBox, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { BackgroundTransparency = 0 }):Play()
	TweenService:Create(pickerStroke, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { Transparency = 0 }):Play()
	TweenService:Create(pickerTitle, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { TextTransparency = 0 }):Play()
	TweenService:Create(btnNormal, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { BackgroundTransparency = 0, TextTransparency = 0 }):Play()
	TweenService:Create(btnBeta, TweenInfo.new(0.45, Enum.EasingStyle.Sine), { BackgroundTransparency = 0, TextTransparency = 0 }):Play()

	local chosenBeta = nil
	btnNormal.MouseButton1Click:Connect(function()
		if chosenBeta == nil then chosenBeta = false end
	end)
	btnBeta.MouseButton1Click:Connect(function()
		if chosenBeta == nil then chosenBeta = true end
	end)

	repeat task.wait() until chosenBeta ~= nil
	btnNormal.Active = false
	btnBeta.Active = false

	fadeOutGuiObject(pickerBox, 0.95)
	task.spawn(function()
		if chosenBeta then
			pcall(applyUltra2Graphics)
		else
			pcall(restoreOriginalGraphics)
		end
	end)
	task.wait(1.0)
	pickerBox:Destroy()

	local comenzandoLbl = Instance.new("TextLabel")
	comenzandoLbl.Size = UDim2.new(1, 0, 0, 44)
	comenzandoLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	comenzandoLbl.Position = UDim2.fromScale(0.5, 0.5)
	comenzandoLbl.BackgroundTransparency = 1
	comenzandoLbl.Font = Enum.Font.GothamBold
	comenzandoLbl.TextSize = 24
	comenzandoLbl.TextColor3 = Color3.fromRGB(240, 240, 246)
	comenzandoLbl.Text = "Comenzando..."
	comenzandoLbl.TextTransparency = 1
	comenzandoLbl.ZIndex = 10
	comenzandoLbl.Parent = fondo

	TweenService:Create(comenzandoLbl, TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { TextTransparency = 0 }):Play()
	task.wait(1.35)
	fadeOutGuiObject(comenzandoLbl, 1.0)
	task.wait(1.05)
	comenzandoLbl:Destroy()

	local letras = { "A", "L", "E", "X" }
	local slots = {}
	local totalW = 148
	local step = totalW / (#letras - 1)

	for i, ch in ipairs(letras) do
		local xOff = -totalW / 2 + (i - 1) * step
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromOffset(44, 68)
		lbl.AnchorPoint = Vector2.new(0.5, 0.5)
		lbl.Position = UDim2.new(0.5, xOff, 0.16, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextSize = 52
		lbl.TextColor3 = Color3.fromRGB(246, 246, 250)
		lbl.Text = ch
		lbl.TextTransparency = 1
		lbl.ZIndex = 10
		lbl.Parent = fondo
		table.insert(slots, { lbl = lbl, x = xOff })
	end

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.fromOffset(184, 3)
	barBg.AnchorPoint = Vector2.new(0.5, 0.5)
	barBg.Position = UDim2.new(0.5, 0, 0.56, 0)
	barBg.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	barBg.BackgroundTransparency = 1
	barBg.BorderSizePixel = 0
	barBg.ZIndex = 10
	barBg.Parent = fondo
	Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

	local barFill = Instance.new("Frame")
	barFill.Size = UDim2.new(0, 0, 1, 0)
	barFill.BackgroundColor3 = Color3.fromRGB(235, 190, 72)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 11
	barFill.Parent = barBg
	Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

	local loadTxt = Instance.new("TextLabel")
	loadTxt.Size = UDim2.new(1, 0, 0, 20)
	loadTxt.AnchorPoint = Vector2.new(0.5, 0.5)
	loadTxt.Position = UDim2.new(0.5, 0, 0.61, 0)
	loadTxt.BackgroundTransparency = 1
	loadTxt.Font = Enum.Font.Gotham
	loadTxt.TextSize = 12
	loadTxt.TextColor3 = Color3.fromRGB(168, 168, 180)
	loadTxt.Text = "A L E X  •  0%"
	loadTxt.TextTransparency = 1
	loadTxt.ZIndex = 10
	loadTxt.Parent = fondo

	for idx, item in ipairs(slots) do
		task.delay((idx - 1) * 0.10, function()
			if item.lbl and item.lbl.Parent then
				TweenService:Create(item.lbl, TweenInfo.new(0.58, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
					Position = UDim2.new(0.5, item.x, 0.48, 0)
				}):Play()
				TweenService:Create(item.lbl, TweenInfo.new(0.22), { TextTransparency = 0 }):Play()
			end
		end)
	end

	task.delay(0.35, function()
		if barBg and barBg.Parent then
			TweenService:Create(barBg, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()
			TweenService:Create(loadTxt, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()
		end
	end)

	local tAlex = os.clock()
	while (os.clock() - tAlex) < 4.5 do
		RunService.RenderStepped:Wait()
		local prog = math.clamp((os.clock() - tAlex) / 4.5, 0, 1)
		barFill.Size = UDim2.new(prog, 0, 1, 0)
		loadTxt.Text = string.format("A L E X  •  %d%%", math.floor(prog * 100 + 0.5))
	end
	barFill.Size = UDim2.new(1, 0, 1, 0)
	loadTxt.Text = "A L E X  •  100%"

	for _, item in ipairs(slots) do
		if item.lbl and item.lbl.Parent then
			fadeOutGuiObject(item.lbl, 1.05)
		end
	end
	fadeOutGuiObject(barBg, 1.05)
	fadeOutGuiObject(loadTxt, 1.05)
	task.wait(1.1)

	for _, item in ipairs(slots) do item.lbl:Destroy() end
	barBg:Destroy()
	loadTxt:Destroy()

	local gradDorado = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 228, 128)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(224, 172, 48)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 216, 98))
	})
	local blancoRole = Color3.fromRGB(246, 246, 250)

	local headerCred = Instance.new("TextLabel")
	headerCred.Size = UDim2.new(1, 0, 0, 22)
	headerCred.AnchorPoint = Vector2.new(0.5, 0.5)
	headerCred.Position = UDim2.new(0.5, 0, 0.24, 0)
	headerCred.BackgroundTransparency = 1
	headerCred.Font = Enum.Font.GothamBold
	headerCred.TextSize = 14
	headerCred.TextColor3 = Color3.fromRGB(185, 187, 195)
	headerCred.Text = "A L E X  •  CRÉDITOS"
	headerCred.TextTransparency = 1
	headerCred.ZIndex = 10
	headerCred.Parent = fondo

	local ownerRoleLbl = Instance.new("TextLabel")
	ownerRoleLbl.Size = UDim2.new(1, 0, 0, 22)
	ownerRoleLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	ownerRoleLbl.Position = UDim2.new(0.5, 0, 0.35, 0)
	ownerRoleLbl.BackgroundTransparency = 1
	ownerRoleLbl.Font = Enum.Font.GothamBold
	ownerRoleLbl.TextSize = 14
	ownerRoleLbl.TextColor3 = blancoRole
	ownerRoleLbl.Text = ""
	ownerRoleLbl.ZIndex = 10
	ownerRoleLbl.Parent = fondo

	local ownerNameLbl = Instance.new("TextLabel")
	ownerNameLbl.Size = UDim2.new(1, 0, 0, 56)
	ownerNameLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	ownerNameLbl.Position = UDim2.new(0.5, 0, 0.44, 0)
	ownerNameLbl.BackgroundTransparency = 1
	ownerNameLbl.Font = Enum.Font.GothamBlack
	ownerNameLbl.TextSize = 42
	ownerNameLbl.TextColor3 = Color3.fromRGB(252, 212, 86)
	ownerNameLbl.Text = ""
	ownerNameLbl.ZIndex = 10
	ownerNameLbl.Parent = fondo
	Instance.new("UIGradient", ownerNameLbl).Color = gradDorado

	local lineaSep = Instance.new("Frame")
	lineaSep.Size = UDim2.new(0, 0, 0, 1)
	lineaSep.AnchorPoint = Vector2.new(0.5, 0.5)
	lineaSep.Position = UDim2.new(0.5, 0, 0.525, 0)
	lineaSep.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	lineaSep.BackgroundTransparency = 0.78
	lineaSep.BorderSizePixel = 0
	lineaSep.ZIndex = 10
	lineaSep.Parent = fondo

	local adminRoleLbl = Instance.new("TextLabel")
	adminRoleLbl.Size = UDim2.new(1, 0, 0, 22)
	adminRoleLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	adminRoleLbl.Position = UDim2.new(0.5, 0, 0.59, 0)
	adminRoleLbl.BackgroundTransparency = 1
	adminRoleLbl.Font = Enum.Font.GothamBold
	adminRoleLbl.TextSize = 14
	adminRoleLbl.TextColor3 = blancoRole
	adminRoleLbl.Text = ""
	adminRoleLbl.ZIndex = 10
	adminRoleLbl.Parent = fondo

	local adminNameLbl = Instance.new("TextLabel")
	adminNameLbl.Size = UDim2.new(1, 0, 0, 52)
	adminNameLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	adminNameLbl.Position = UDim2.new(0.5, 0, 0.68, 0)
	adminNameLbl.BackgroundTransparency = 1
	adminNameLbl.Font = Enum.Font.GothamBlack
	adminNameLbl.TextSize = 38
	adminNameLbl.TextColor3 = Color3.fromRGB(238, 192, 70)
	adminNameLbl.Text = ""
	adminNameLbl.ZIndex = 10
	adminNameLbl.Parent = fondo
	Instance.new("UIGradient", adminNameLbl).Color = gradDorado

	local function typeText(lbl, fullStr, stepDelay, cursor)
		local out = ""
		for _, code in utf8.codes(fullStr) do
			out = out .. utf8.char(code)
			lbl.Text = cursor and (out .. "_") or out
			task.wait(stepDelay)
		end
		lbl.Text = out
	end

	TweenService:Create(headerCred, TweenInfo.new(0.45), { TextTransparency = 0 }):Play()

	local tCred = os.clock()
	task.spawn(function()
		task.wait(0.25)
		typeText(ownerRoleLbl, "OWNER", 0.08, false)
		task.wait(0.15)
		typeText(ownerNameLbl, "Alexander", 0.13, true)
		task.wait(0.25)
		TweenService:Create(lineaSep, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 240, 0, 1)
		}):Play()
		task.wait(0.2)
		typeText(adminRoleLbl, "ADMINISTRADOR", 0.07, false)
		task.wait(0.15)
		typeText(adminNameLbl, "Gusneiber", 0.13, true)
	end)

	while (os.clock() - tCred) < 6.5 do
		RunService.RenderStepped:Wait()
	end

	fadeOutGuiObject(fondo, 1.15)
	task.wait(1.2)
	gui:Destroy()
end

runIntroSequence()

-- ================= 2. UTILIDADES DE JUEGO Y LÓGICA COMPLETA =================
local function getVisualColor()
	if State.VisualColor == "Arcoiris" then
		return Color3.fromHSV((os.clock() * 0.24) % 1, 0.90, 1)
	elseif State.VisualColor == "Rosa" then
		return Color3.fromRGB(235, 130, 175)
	elseif State.VisualColor == "Rojo" then
		return Color3.fromRGB(225, 85, 85)
	else
		return Color3.fromRGB(165, 180, 245)
	end
end
visualCurrentColor = getVisualColor()

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AlexHub_Overlays"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = playerGui

local espFolder = Instance.new("Folder")
espFolder.Name = "AlexESPFolder"
espFolder.Parent = screenGui

local function makeDraggable(guiObject, objectToMove, callback)
	local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
	local function isClickInput(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch
	end
	guiObject.InputBegan:Connect(function(input)
		if not isClickInput(input) then return end
		local target = input.Target
		if target and target ~= guiObject then
			if target:IsA("GuiButton") or target:FindFirstAncestorOfClass("GuiButton") then return end
		end
		dragging = true; moved = false; dragStart = input.Position; startPos = objectToMove.Position
	end)
	guiObject.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input ~= dragInput or not dragging then return end
		local delta = input.Position - dragStart
		if delta.Magnitude > 6 then moved = true end
		if moved then
			objectToMove.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if not isClickInput(input) or not dragging then return end
		dragging = false
		if not moved and callback then callback() end
	end)
end

local COLORES_NEUTROS = {
	["White"] = true, ["Medium stone grey"] = true, ["Medium Stone Grey"] = true,
	["Really black"] = true, ["Really Black"] = true, ["Institutional white"] = true,
	["Institutional White"] = true, ["Ghost grey"] = true, ["Ghost Grey"] = true,
}

local function esColorVerde(c)
	if typeof(c) ~= "Color3" then return false end
	return c.G >= 0.55 and c.G > c.R and c.G > c.B and (c.G - c.R) >= 0.15 and (c.G - c.B) >= 0.15
end

local function guiTieneVerde(obj)
	if not obj then return false end
	local okBg, bg = pcall(function() return obj.BackgroundColor3 end)
	if okBg and bg and esColorVerde(bg) then return true end
	if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
		local okT, tc = pcall(function() return obj.TextColor3 end)
		if okT and tc and esColorVerde(tc) then return true end
	end
	if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
		local okI, ic = pcall(function() return obj.ImageColor3 end)
		if okI and ic and esColorVerde(ic) then return true end
	end
	return false
end

local function contenedorTieneVerde(container)
	if not container then return false end
	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("GuiObject") and guiTieneVerde(desc) then return true end
		if desc:IsA("Highlight") and (esColorVerde(desc.FillColor) or esColorVerde(desc.OutlineColor)) then return true end
		if desc:IsA("ParticleEmitter") then
			local ok, cs = pcall(function() return desc.Color end)
			if ok and cs then
				local c0 = cs.Keypoints and cs.Keypoints[1] and cs.Keypoints[1].Value
				if c0 and esColorVerde(c0) then return true end
			end
		end
		if desc:IsA("PointLight") or desc:IsA("SpotLight") then
			local ok, c = pcall(function() return desc.Color end)
			if ok and c and esColorVerde(c) then return true end
		end
	end
	return false
end

local marcaAliadoCache = {}
local ATTRS_ALIADO = {
	"IsAlly","Ally","AllyMarker","isAlly","is_ally","ally",
	"Teammate","isTeammate","is_teammate","IsTeammate",
	"Friendly","isFriendly","IsFriendly","is_friendly"
}

local function tieneMarcaAliado(targetPlayer)
	if not targetPlayer then return false end
	local now = os.clock()
	local cached = marcaAliadoCache[targetPlayer]
	if cached and (now - cached.time) < 1.0 then return cached.value end
	local resultado = false
	local char = targetPlayer.Character
	for _, attrName in ipairs(ATTRS_ALIADO) do
		local v1 = targetPlayer:GetAttribute(attrName)
		if v1 == true or v1 == "true" or v1 == "Ally" or v1 == "ally" then resultado = true; break end
		if char then
			local v2 = char:GetAttribute(attrName)
			if v2 == true or v2 == "true" or v2 == "Ally" or v2 == "ally" then resultado = true; break end
		end
	end
	if not resultado then
		local myAttr = player:GetAttribute("Team") or player:GetAttribute("team")
		local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
		if myAttr ~= nil and otherAttr ~= nil and myAttr ~= "" and otherAttr ~= "" and myAttr == otherAttr then
			resultado = true
		end
	end
	if not resultado and char then
		local head = char:FindFirstChild("Head")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if (head and contenedorTieneVerde(head)) or (hrp and contenedorTieneVerde(hrp)) then resultado = true end
	end
	marcaAliadoCache[targetPlayer] = { value = resultado, time = now }
	return resultado
end

local function isEnemy(targetPlayer)
	if not targetPlayer or targetPlayer == player then return false end
	if tieneMarcaAliado(targetPlayer) then return false end
	if not State.TeamCheck then return true end
	local myColorName = player.TeamColor and player.TeamColor.Name or "White"
	local otherColorName = targetPlayer.TeamColor and targetPlayer.TeamColor.Name or "White"
	if not COLORES_NEUTROS[myColorName] and not COLORES_NEUTROS[otherColorName] then
		return player.TeamColor ~= targetPlayer.TeamColor
	end
	if player.Team ~= nil and targetPlayer.Team ~= nil then
		return player.Team ~= targetPlayer.Team
	end
	return true
end

local function estaEnLobby()
	local char = player.Character
	if not char then return true end
	if char:FindFirstChildOfClass("ForceField") then return true end
	if player.Team then
		local tName = string.lower(player.Team.Name)
		if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
			return true
		end
	end
	return false
end

local function IsInMatchStrict()
	local gui = player:FindFirstChild("PlayerGui")
	if not gui then return false end
	local main = gui:FindFirstChild("Main") or gui
	local gameFrame = main:FindFirstChild("MainGameFrame")
	if not gameFrame or not gameFrame.Visible then return false end
	local score = gameFrame:FindFirstChild("IngameScore")
	local timer = score and score:FindFirstChild("Timer")
	if not timer or not (timer:IsA("TextLabel") or timer:IsA("TextButton") or timer:IsA("TextBox")) then return false end
	local txt = tostring(timer.Text or ""):gsub("%s", "")
	if txt == "" or string.find(txt, "-") or txt == "0:00" or txt == "00:00" or txt == "0:0" then return false end
	return txt:match("^%d+:%d%d$") ~= nil
end

local function esEnemigoValido(targetPlayer)
	if not targetPlayer or targetPlayer == player or not isEnemy(targetPlayer) then return false end
	local char = targetPlayer.Character
	if not char then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or char:FindFirstChildOfClass("ForceField") then return false end
	if targetPlayer.Team then
		local tName = string.lower(targetPlayer.Team.Name)
		if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
			return false
		end
	end
	return true
end

local function esCuchillo(item)
	if not item or not item:IsA("Tool") then return false end
	if item:FindFirstChild("Slash") or item:FindFirstChild("SlashStart") then return true end
	local nombre = string.lower(item.Name)
	return string.find(nombre, "knife") or string.find(nombre, "cuchillo") or string.find(nombre, "dagger")
end

local function esPistola(item)
	if not item or not item:IsA("Tool") then return false end
	if item:FindFirstChild("Throw", true) or item:FindFirstChild("KnifeClient", true) or item:FindFirstChild("KnifeServer", true) or esCuchillo(item) then return false end
	local nombre = string.lower(item.Name)
	local ignorar = {"combat", "fist", "wallet", "phone", "punch", "boombox", "radio", "knife", "blade", "cuchillo", "dagger", "kunai", "sword", "toy", "juguete", "pizza", "burger", "teddy", "balloon", "drink", "food", "delete"}
	for _, palabra in ipairs(ignorar) do if string.find(nombre, palabra) then return false end end
	return true
end

local function obtenerPistola()
	local char = player.Character
	if not char then return nil end
	local backpack = player:FindFirstChildOfClass("Backpack")
	for _, item in ipairs(char:GetChildren()) do if esPistola(item) then return item end end
	if backpack then for _, item in ipairs(backpack:GetChildren()) do if esPistola(item) then return item end end end
	return nil
end

local ConnectionManager = {}
ConnectionManager.__index = ConnectionManager
function ConnectionManager.new() return setmetatable({ Items = {} }, ConnectionManager) end
function ConnectionManager:Add(t) self.Items[#self.Items + 1] = t; return t end
function ConnectionManager:Cleanup()
	for i = #self.Items, 1, -1 do
		local item = self.Items[i]; self.Items[i] = nil
		local tp = typeof(item)
		if tp == "RBXScriptConnection" then pcall(function() item:Disconnect() end)
		elseif tp == "Instance" then pcall(function() item:Destroy() end)
		elseif tp == "function" then pcall(item) end
	end
end

-- Hitbox + Shot Trigger
local hitboxCajas = setmetatable({}, { __mode = "k" })
local function limpiarHitboxChar(char)
	if not char then return end
	local caja = hitboxCajas[char]
	if caja then
		if caja.Parent then pcall(function() caja:Destroy() end) end
		hitboxCajas[char] = nil
	end
end
local function limpiarHitboxes()
	for _, p in ipairs(Players:GetPlayers()) do limpiarHitboxChar(p.Character) end
	table.clear(hitboxCajas)
end
local function crearHitbox(char, size, inv, color, nombre)
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	local caja = Instance.new("Part")
	caja.Name = nombre or "Cuerpo"
	caja.Size = Vector3.new(size, size * 1.35, size)
	caja.Transparency = inv and 1 or 0.5
	caja.Color = color or Color3.fromRGB(255, 0, 0)
	caja.Material = Enum.Material.SmoothPlastic
	caja.CanCollide = false
	caja.CanTouch = false
	caja.CanQuery = true
	caja.Massless = true
	caja.CastShadow = false
	caja.Anchored = false
	caja.CFrame = hrp.CFrame
	caja.Parent = char
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hrp; weld.Part1 = caja; weld.Parent = caja
	hitboxCajas[char] = caja
	return caja
end

local function getActiveHitboxSettings()
	if State.ShotTrigger then
		return 25, false, Color3.fromRGB(255, 175, 45)
	end
	if State.HitboxBig then
		return State.HitboxBigSize, State.HitboxBigInvisible, Color3.fromRGB(0, 255, 255)
	end
	return State.HitboxSize, State.HitboxInvisible, Color3.fromRGB(255, 0, 0)
end

task.spawn(function()
	while task.wait(0.2) do
		if not (State.Hitbox or State.HitboxBig or State.ShotTrigger) then
			if next(hitboxCajas) then limpiarHitboxes() end
			continue
		end
		if not IsInMatchStrict() then continue end
		local size, inv, col = getActiveHitboxSettings()
		for _, p in ipairs(Players:GetPlayers()) do
			local c = p.Character
			if c then
				if p ~= player and esEnemigoValido(p) then
					local caja = hitboxCajas[c]
					if not caja or not caja.Parent then caja = crearHitbox(c, size, inv, col, State.HitboxName) end
					if caja then
						local tam = Vector3.new(size, size * 1.35, size)
						if caja.Size ~= tam then pcall(function() caja.Size = tam end) end
						local tr = inv and 1 or 0.5
						if caja.Transparency ~= tr then pcall(function() caja.Transparency = tr end) end
						if caja.Color ~= col then pcall(function() caja.Color = col end) end
						if caja.Name ~= State.HitboxName then pcall(function() caja.Name = State.HitboxName end) end
					end
				elseif hitboxCajas[c] then
					limpiarHitboxChar(c)
				end
			end
		end
	end
end)

-- Shot Trigger corregido: dispara cuando un enemigo válido entra en línea de mira y cerca de la mira
local function hasAnyOtherAimSystemActive()
	return State.AutoShoot or State.AutoShootAgresivo or State.SilentAim or State.SilentAimFOV
end

task.spawn(function()
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local lastShotTime = 0
	local SHOT_COOLDOWN = 0.14

	while task.wait(0.03) do
		if not State.ShotTrigger or not IsInMatchStrict() or estaEnLobby() then
			if not hasAnyOtherAimSystemActive() then
				getgenv().NexvyrTargetPart = nil
			end
			continue
		end

		local c = player.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if not c or not hrp or not hum or hum.Health <= 0 then continue end

		local arma = c:FindFirstChildOfClass("Tool")
		if not arma or not arma:FindFirstChild("Handle") or esCuchillo(arma) then
			if not hasAnyOtherAimSystemActive() then
				getgenv().NexvyrTargetPart = nil
			end
			continue
		end

		local cam = workspace.CurrentCamera
		if not cam then continue end

		local originPos = (c:FindFirstChild("Head") and c.Head.Position) or hrp.Position
		local screenCenter = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
		local maxCrosshairDist = State.ShowFOV and State.FOVRadius or 110

		-- Excluir personaje propio y todas las cajas de hitbox para comprobar visibilidad real
		local excludeList = { c }
		for _, box in pairs(hitboxCajas) do
			if box and box.Parent then
				table.insert(excludeList, box)
			end
		end

		local bestPart = nil
		local bestScore = math.huge

		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and esEnemigoValido(p) and p.Character then
				local enemyChar = p.Character
				local candidates = {
					enemyChar:FindFirstChild("Head"),
					enemyChar:FindFirstChild("UpperTorso"),
					enemyChar:FindFirstChild("Torso"),
					enemyChar:FindFirstChild("HumanoidRootPart"),
				}

				local rayFilter = table.clone(excludeList)
				table.insert(rayFilter, enemyChar)
				rayParams.FilterDescendantsInstances = rayFilter

				for _, part in ipairs(candidates) do
					if part and part:IsA("BasePart") then
						local worldPos = part.Position
						local screenPos, onScreen = cam:WorldToViewportPoint(worldPos)
						if onScreen and screenPos.Z > 0 then
							local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
							if dist2D <= maxCrosshairDist then
								local dirVec = worldPos - originPos
								local dist3D = dirVec.Magnitude
								if dist3D > 0.5 then
									local hit = workspace:Raycast(originPos, dirVec, rayParams)
									if hit == nil then
										local score = dist2D + (dist3D * 0.15)
										if score < bestScore then
											bestScore = score
											bestPart = part
										end
									end
								end
							end
						end
					end
				end
			end
		end

		if bestPart then
			getgenv().NexvyrTargetPart = bestPart
			local now = os.clock()
			if (now - lastShotTime) >= SHOT_COOLDOWN then
				lastShotTime = now
				pcall(function()
					arma:Activate()
					task.delay(0.045, function()
						if arma and arma.Parent == c then
							arma:Deactivate()
						end
					end)
				end)
			end
		elseif not hasAnyOtherAimSystemActive() then
			getgenv().NexvyrTargetPart = nil
		end
	end
end)

-- AutoTeleport Main/Alt
local PadZoneConfig = {
	["Right Platforms"] = {
		["1v1"] = { ZoneName = "PadZone1", MainPad = "Pad1", AltPad = "Pad2" },
		["2v2"] = { ZoneName = "PadZone2", MainPad = "Pad1", AltPad = "Pad2" },
		["3v3"] = { ZoneName = "PadZone3", MainPad = "Pad1", AltPad = "Pad2" },
		["4v4"] = { ZoneName = "PadZone4", MainPad = "Pad1", AltPad = "Pad2" }
	},
	["Left Platforms"] = {
		["1v1"] = { ZoneName = "PadZone5", MainPad = "Pad1", AltPad = "Pad2" },
		["2v2"] = { ZoneName = "PadZone6", MainPad = "Pad1", AltPad = "Pad2" },
		["3v3"] = { ZoneName = "PadZone7", MainPad = "Pad1", AltPad = "Pad2" },
		["4v4"] = { ZoneName = "PadZone8", MainPad = "Pad1", AltPad = "Pad2" }
	}
}

local AutoTeleportMainAlt = {}
AutoTeleportMainAlt.__index = AutoTeleportMainAlt
function AutoTeleportMainAlt.new()
	return setmetatable({
		Running = false, Connections = ConnectionManager.new(), Acc = 0, TickInterval = 0.5,
		ActiveRole = nil, DuelType = "1v1", PlatformRow = "Right Platforms",
		LastTeleport = 0, LastVote = 0, LastCancel = 0,
		TeleportCooldown = 0.5, VoteCooldown = 1, CancelCooldown = 1,
		VotedMap = nil, HighlightedPad = nil, PadColors = {}, ManualHold = false,
	}, AutoTeleportMainAlt)
end
function AutoTeleportMainAlt:GetActiveRole()
	if self.ActiveRole == "Main" then return "Main" end
	if self.ActiveRole == "Alt" then return "Alt" end
	return nil
end
function AutoTeleportMainAlt:GetRoot()
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return (r and r:IsA("BasePart")) and r or nil
end
function AutoTeleportMainAlt:GetHumanoid()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end
function AutoTeleportMainAlt:Attr(name)
	local v = player:GetAttribute(name)
	return (typeof(v) == "string" and v ~= "") and v or nil
end
function AutoTeleportMainAlt:Snapshot()
	local g = self:Attr("Game"); local m = self:Attr("Map")
	local c = player.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); local r = c and c:FindFirstChild("HumanoidRootPart")
	return { Game = g, Map = m, InGame = g ~= nil, InMap = g ~= nil and m ~= nil, Alive = h ~= nil and h.Health > 0 and r ~= nil }
end
function AutoTeleportMainAlt:IsOnMatch()
	local s = self:Snapshot()
	return s.InGame and not s.InMap and s.Alive
end
function AutoTeleportMainAlt:ResolvePad(role)
	local row = PadZoneConfig[self.PlatformRow] or PadZoneConfig["Right Platforms"]
	local cfg = row[self.DuelType] or row["1v1"]
	local zones = workspace:FindFirstChild("PadZones")
	local zone = zones and zones:FindFirstChild(cfg.ZoneName)
	local holder = zone and zone:FindFirstChild((role == "Alt") and cfg.AltPad or cfg.MainPad)
	local pad = holder and holder:FindFirstChild("Pad")
	return (pad and pad:IsA("BasePart")) and pad or nil
end
function AutoTeleportMainAlt:IsOnPad(pad)
	if not pad then return false end
	local r = self:GetRoot(); if not r then return false end
	local rel = pad.CFrame:PointToObjectSpace(r.Position); local half = pad.Size / 2
	return math.abs(rel.X) <= half.X + 0.5 and math.abs(rel.Z) <= half.Z + 0.5 and rel.Y >= -(half.Y + 6) and rel.Y <= half.Y + 14
end
function AutoTeleportMainAlt:MarkPad(pad, isAlt)
	if not pad then self:UnmarkPad(); return end
	if self.HighlightedPad == pad then return end
	self:UnmarkPad()
	self.HighlightedPad = pad
	self.PadColors[pad] = { Color = pad.Color, Transparency = pad.Transparency }
	pcall(function()
		pad.Color = isAlt and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(70, 145, 255)
		pad.Transparency = 0.5
	end)
end
function AutoTeleportMainAlt:UnmarkPad()
	if self.HighlightedPad and self.PadColors[self.HighlightedPad] then
		local pad = self.HighlightedPad; local saved = self.PadColors[pad]
		pcall(function()
			if pad.Parent then pad.Color = saved.Color; pad.Transparency = saved.Transparency end
		end)
	end
	self.HighlightedPad = nil
end
function AutoTeleportMainAlt:VoteMap()
	local s = self:Snapshot()
	if not self:IsOnMatch() or self.VotedMap == s.Game then return end
	local now = os.clock()
	if now - (self.LastVote or 0) < self.VoteCooldown then return end
	self.LastVote = now
	local pg = player:FindFirstChild("PlayerGui")
	local holder = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("MapVoting") and pg.Main.MapVoting:FindFirstChild("VotingHolder")
	local target
	if holder then
		for _, b in ipairs(holder:GetChildren()) do
			if b:IsA("ImageButton") and b.Visible and b.Name ~= "" then target = b.Name; break end
		end
	end
	local pkgs = ReplicatedStorage:FindFirstChild("Packages")
	local rf = pkgs and pkgs:FindFirstChild("Networking") and pkgs.Networking:FindFirstChild("RF/Voting/Vote")
	if target and rf and rf:IsA("RemoteFunction") then
		self.VotedMap = s.Game
		pcall(function() rf:InvokeServer(target) end)
	end
end
function AutoTeleportMainAlt:CancelQueue()
	local now = os.clock()
	if now - (self.LastCancel or 0) < self.CancelCooldown then return end
	local pkgs = ReplicatedStorage:FindFirstChild("Packages")
	local ev = pkgs and pkgs:FindFirstChild("Networking") and pkgs.Networking:FindFirstChild("RE/Match/SetStatePlr")
	if ev and ev:IsA("RemoteEvent") then
		self.LastCancel = now
		pcall(function() ev:FireServer("REMOVE") end)
	end
end
function AutoTeleportMainAlt:Teleport(pad)
	if not pad then return end
	local r = self:GetRoot(); local h = self:GetHumanoid()
	if not (r and h) then return end
	pcall(function()
		r.AssemblyAngularVelocity = Vector3.zero; r.AssemblyLinearVelocity = Vector3.zero
		self:CancelQueue()
		local pg = player:FindFirstChild("PlayerGui")
		local mgf = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("MainGameFrame")
		if mgf and mgf:IsA("GuiObject") then mgf.Visible = false end
		h:MoveTo(pad.Position)
	end)
end
function AutoTeleportMainAlt:Process()
	if not self.Running then return end
	local s = self:Snapshot()
	if s.InGame then
		self:UnmarkPad()
		local h = self:GetHumanoid(); local r = self:GetRoot()
		if h and r then pcall(function() h:MoveTo(r.Position) end) end
		self:VoteMap(); return
	end
	local role = self:GetActiveRole()
	if not role then self:UnmarkPad(); return end
	local pad = self:ResolvePad(role)
	self:MarkPad(pad, role == "Alt")
	if not pad or self:IsOnPad(pad) then return end
	local now = os.clock()
	if not self.ManualHold and now - (self.LastTeleport or 0) < self.TeleportCooldown then return end
	self.LastTeleport = now
	self:Teleport(pad)
end
function AutoTeleportMainAlt:Kick() if self.Running then self:Process() end end
function AutoTeleportMainAlt:Start()
	if self.Running then return end
	self.Running = true; self.Acc = 0; self.LastTeleport = 0; self.LastVote = 0; self.LastCancel = 0
	self.Connections:Add(player:GetAttributeChangedSignal("Game"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
	self.Connections:Add(player:GetAttributeChangedSignal("Map"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
	self.Connections:Add(player:GetAttributeChangedSignal("Team"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
	self.Connections:Add(RunService.Heartbeat:Connect(function(dt)
		if not self.Running then return end
		self.Acc = self.Acc + dt
		if self.Acc >= self.TickInterval then self.Acc = 0; self:Process() end
	end))
	self:Process()
end
function AutoTeleportMainAlt:Stop()
	if not self.Running then return end
	self.Running = false; self.Connections:Cleanup(); self.Connections = ConnectionManager.new()
	self:UnmarkPad(); self.VotedMap = nil
end
local AutoTeleportMainAltInstance = AutoTeleportMainAlt.new()

-- KillAll
local KILLALL_APPROACH_DISTANCE = 2.0
local KILLALL_APPROACH_TOLERANCE = 0.35
local KILLALL_SAFE_GROUND_THRESHOLD = 3
local KILLALL_STICK_MAX_TIME = 1.8
local KILLALL_STICK_MAX_DISTANCE = 20
local KILLALL_VOID_PROTECTION = 15
local KILLALL_HEALTH_STALL_TIME = 1.2
local KILLALL_TARGET_GRACE_TIME = 1.2
local KILLALL_PITCH_DEGREES = 90
local KILLALL_HEIGHT_OFFSET = 1.9
local KILLALL_HIDE_DEPTH = 4
local KILLALL_HIDE_DURATION = 0.5
local KILLALL_KNIFE_RANGE_Y = 6
local KILLALL_JITTER_SWITCH_MIN = 0.05
local KILLALL_JITTER_SWITCH_MAX = 0.12
local KILLALL_JITTER_LERP_SPEED = 25
local KILLALL_UNDERGROUND_DEPTH = 2.5
local KILLALL_UNDERGROUND_TOLERANCE = 1.5
local KILLALL_VALIDATION_TOLERANCE = 1.0
local KILLALL_VALIDATION_FRAMES = 3

local KillAll = {}
KillAll.__index = KillAll
function KillAll.new()
	return setmetatable({
		running = false, connections = ConnectionManager.new(), savedCollisions = {},
		swingAccumulator = 0, safePosition = nil, sticking = false, stickingStartTime = 0,
		lastEnemyHealth = nil, lastHealthChangeTime = 0, lastTargetSeenTime = 0,
		currentTarget = nil, lockedTargetPlayer = nil, lastStickTarget = nil, lastStickTargetHum = nil,
		hiding = false, hidingUntil = 0, targetFloor = nil, targetFloorY = nil, lastFloorTarget = nil,
		inKnifeRangeNow = false, forceDescent = false, jitterSide = 1, jitterCurrent = 0,
		jitterNextSwitch = 0, lastSetCFrame = nil, validFrames = 0, killActivated = false,
		crossRoot = nil, equipAt = 0,
	}, KillAll)
end
function KillAll:DisableCollisions()
	local char = player.Character; if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and p.CanCollide then
			if self.savedCollisions[p] == nil then self.savedCollisions[p] = p.CanCollide end
			p.CanCollide = false
		end
	end
end
function KillAll:RestoreCollisions()
	for p, v in pairs(self.savedCollisions) do
		if p.Parent then pcall(function() p.CanCollide = v end) end
	end
	table.clear(self.savedCollisions)
end
function KillAll:GetRoot(p)
	local c = p and p.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
	return (r and r:IsA("BasePart")) and r or nil
end
function KillAll:GetHumanoid(p)
	local c = p and p.Character; return c and c:FindFirstChildOfClass("Humanoid") or nil
end
function KillAll:GetFloorY(targetRoot)
	local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
	local hip = hum and tonumber(hum.HipHeight) or 2
	return targetRoot.Position.Y - hip - targetRoot.Size.Y / 2
end
function KillAll:GetPlatformFloorY(targetRoot)
	if not targetRoot then return nil end
	if self.lastFloorTarget == targetRoot and self.targetFloorY then return self.targetFloorY end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, targetRoot.Parent }
	local res = workspace:Raycast(targetRoot.Position + Vector3.new(0, 3, 0), Vector3.new(0, -500, 0), params)
	self.targetFloorY = res and res.Position.Y or self:GetFloorY(targetRoot)
	self.lastFloorTarget = targetRoot
	return self.targetFloorY
end
function KillAll:IsInKnifeRange(myRoot, targetRoot)
	if not myRoot or not targetRoot then return false end
	local d = targetRoot.Position - myRoot.Position
	return Vector3.new(d.X, 0, d.Z).Magnitude <= (KILLALL_APPROACH_DISTANCE + KILLALL_APPROACH_TOLERANCE) and math.abs(d.Y) <= KILLALL_KNIFE_RANGE_Y
end
function KillAll:IsLockedTargetValid()
	local lp = self.lockedTargetPlayer
	if not lp or not lp.Parent or not esEnemigoValido(lp) then return false end
	local c = lp.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local h = c and c:FindFirstChildOfClass("Humanoid")
	return (r and h and h.Health > 0) and r or false
end
function KillAll:GetClosestEnemy()
	local myRoot = self:GetRoot(player); if not myRoot then return nil end
	local locked = self:IsLockedTargetValid()
	if locked then
		if (locked.Position - myRoot.Position).Magnitude <= State.KillMaxDist then return locked end
		self.lockedTargetPlayer = nil
	end
	self.lockedTargetPlayer = nil; self.currentTarget = nil; self.crossRoot = nil
	local cam = workspace.CurrentCamera
	local center = cam and Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2) or Vector2.zero
	local best, bestDist, bestPlr = nil, nil, nil
	local bestScr, bestScrPlr = nil, nil, nil
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and esEnemigoValido(other) then
			local h = self:GetHumanoid(other); local r = self:GetRoot(other)
			if r and h and h.Health > 0 then
				local dist = (r.Position - myRoot.Position).Magnitude
				if dist <= State.KillMaxDist then
					if not bestDist or dist < bestDist then best, bestDist, bestPlr = r, dist, other end
					if State.KillCrosshair and cam then
						local head = r.Parent and r.Parent:FindFirstChild("Head")
						local sp, onScr = cam:WorldToViewportPoint(head and head.Position or r.Position)
						if onScr then
							local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
							if not bestScr or d2 < bestScr then bestScr, bestScrPlr, self.crossRoot = d2, other, r end
						end
					end
				end
			end
		end
	end
	if State.KillCrosshair and bestScrPlr and self.crossRoot then self.lockedTargetPlayer = bestScrPlr; return self.crossRoot end
	if bestPlr then self.lockedTargetPlayer = bestPlr end
	return best
end
function KillAll:ResetState()
	self.sticking = false; self.stickingStartTime = 0; self.lastEnemyHealth = nil; self.lastHealthChangeTime = 0
	self.targetFloor = nil; self.inKnifeRangeNow = false; self.forceDescent = false
	self.jitterSide = 1; self.jitterCurrent = 0; self.jitterNextSwitch = 0
	self.lastSetCFrame = nil; self.validFrames = 0; self.killActivated = false
	self:RestoreCollisions()
	local hum = self:GetHumanoid(player)
	if hum and hum.PlatformStand then pcall(function() hum.PlatformStand = false end) end
end
function KillAll:IsKnife(tool)
	if not (tool and tool:IsA("Tool")) then return false end
	if tool:FindFirstChild("fire") or tool:FindFirstChild("showBeam") then return false end
	return tool:FindFirstChild("Slash") ~= nil or tool:FindFirstChild("SlashStart") ~= nil
end
function KillAll:FindKnife()
	local c = player.Character
	if c then for _, ch in ipairs(c:GetChildren()) do if self:IsKnife(ch) then return ch, true end end end
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp then for _, ch in ipairs(bp:GetChildren()) do if self:IsKnife(ch) then return ch, false end end end
	return nil, false
end
function KillAll:EquipKnife()
	local tool, eq = self:FindKnife()
	if not tool or eq then return tool, eq end
	local h = self:GetHumanoid(player)
	if h then pcall(function() h:EquipTool(tool) end); self.equipAt = os.clock() + 0.3 end
	return tool, true
end
function KillAll:SwingKnife(dt)
	if os.clock() < (self.equipAt or 0) then return end
	self.swingAccumulator = self.swingAccumulator + dt
	if self.swingAccumulator < State.KillSwingSpeed then return end
	self.swingAccumulator = 0
	local tool, eq = self:FindKnife()
	if not tool then return end
	if not eq then self:EquipKnife(); return end
	pcall(function() tool:Activate() end)
	task.delay(0.06, function() pcall(function() if tool.Parent == player.Character then tool:Deactivate() end end) end)
end
function KillAll:UpdateJitter(dt)
	local now = os.clock()
	if now >= self.jitterNextSwitch then
		self.jitterSide = (math.random() < 0.5) and 1 or -1
		self.jitterNextSwitch = now + KILLALL_JITTER_SWITCH_MIN + math.random() * (KILLALL_JITTER_SWITCH_MAX - KILLALL_JITTER_SWITCH_MIN)
	end
	local targetOffset = self.jitterSide * State.KillJitter
	self.jitterCurrent = self.jitterCurrent + (targetOffset - self.jitterCurrent) * math.clamp(dt * KILLALL_JITTER_LERP_SPEED, 0, 1)
end
function KillAll:CheckServerValidation(myRoot)
	if self.killActivated then return true end
	if not self.lastSetCFrame then return false end
	if (myRoot.Position - self.lastSetCFrame.Position).Magnitude <= KILLALL_VALIDATION_TOLERANCE then
		self.validFrames = self.validFrames + 1
		if self.validFrames >= KILLALL_VALIDATION_FRAMES then
			self.killActivated = true; self.swingAccumulator = State.KillSwingSpeed; return true
		end
	else
		self.validFrames = 0
	end
	return false
end
function KillAll:ForceUnderground(myRoot, targetRoot)
	local floorY = self:GetPlatformFloorY(targetRoot); if not floorY then return end
	local ty = floorY - KILLALL_UNDERGROUND_DEPTH
	if myRoot.Position.Y > ty + KILLALL_UNDERGROUND_TOLERANCE then
		pcall(function()
			myRoot.CFrame = CFrame.new(myRoot.Position.X, ty, myRoot.Position.Z)
			myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero
		end)
	end
end
function KillAll:ApproachTarget(myRoot, targetRoot, dt)
	dt = dt or 0
	local myPos = myRoot.Position; local targetPos = targetRoot.Position
	local deltaXZ = Vector3.new(targetPos.X - myPos.X, 0, targetPos.Z - myPos.Z)
	local hDist = deltaXZ.Magnitude
	if hDist <= State.KillRadius or State.KillInstant then
		if not self.sticking then
			local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
			dir = (dir.Magnitude < 0.05) and Vector3.new(0, 0, 1) or dir.Unit
			local baseY = myPos.Y
			if State.KillInstant then
				local fy = self:GetPlatformFloorY(targetRoot)
				if fy then baseY = fy - KILLALL_HEIGHT_OFFSET end
			end
			local placePos = Vector3.new(targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE, baseY, targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE)
			local targetCF = CFrame.lookAt(placePos, Vector3.new(targetPos.X, baseY, targetPos.Z))
			self.lastSetCFrame = targetCF
			pcall(function()
				myRoot.CFrame = targetCF; myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero
			end)
			if State.KillInstant or self:CheckServerValidation(myRoot) then
				self.sticking = true; self.stickingStartTime = os.clock(); self.lastStickTarget = targetRoot
				self.targetFloor = nil; self.forceDescent = true
				local h = self:GetHumanoid(targetRoot.Parent)
				self.lastEnemyHealth = h and h.Health or nil; self.lastHealthChangeTime = os.clock(); self.lastStickTargetHum = h
				self.jitterCurrent = 0
				if State.KillInstant then self.killActivated = true; self.swingAccumulator = State.KillSwingSpeed end
			end
		end
		return
	end
	self.lastSetCFrame = nil; self.validFrames = 0
	local dir = deltaXZ.Unit; local perp = Vector3.new(-dir.Z, 0, dir.X)
	self:UpdateJitter(dt)
	local step = State.KillMoveSpeed * dt
	local travel = math.min(step, math.max(0, hDist - State.KillRadius))
	local maxJ = math.sqrt(math.max(0, travel * (2 * hDist - travel))) * 0.85
	local actJ = math.clamp(self.jitterCurrent * math.clamp((hDist - State.KillRadius) / 8, 0, 1), -maxJ, maxJ)
	local fy = self:GetPlatformFloorY(targetRoot)
	local newY = fy and (fy - KILLALL_UNDERGROUND_DEPTH) or myPos.Y
	local newPos = Vector3.new(myPos.X + dir.X * travel + perp.X * actJ, newY, myPos.Z + dir.Z * travel + perp.Z * actJ)
	pcall(function()
		myRoot.CFrame = CFrame.lookAt(newPos, Vector3.new(targetPos.X, newPos.Y, targetPos.Z))
		myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero
	end)
end
function KillAll:CanStickToTarget(myRoot, targetRoot)
	if not targetRoot or not targetRoot.Parent then return false end
	local tp = Players:GetPlayerFromCharacter(targetRoot.Parent)
	if not tp or not esEnemigoValido(tp) then return false end
	local th = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
	if not th or th.Health <= 0 then return false end
	return Vector3.new(myRoot.Position.X - targetRoot.Position.X, 0, myRoot.Position.Z - targetRoot.Position.Z).Magnitude <= KILLALL_STICK_MAX_DISTANCE
end
function KillAll:StickToTarget(myRoot, targetRoot)
	local targetPos = targetRoot.Position
	local th = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
	if targetRoot ~= self.lastStickTarget then self.lastStickTarget = targetRoot; self.targetFloor = nil end
	if (th and th.FloorMaterial ~= Enum.Material.Air) or not self.targetFloor then self.targetFloor = self:GetFloorY(targetRoot) end
	local myPos = myRoot.Position
	local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
	dir = (dir.Magnitude < 0.05) and Vector3.new(0, 0, 1) or dir.Unit
	local inRange = self:IsInKnifeRange(myRoot, targetRoot)
	local y = (inRange and not self.forceDescent) and myPos.Y or (self.targetFloor - KILLALL_HEIGHT_OFFSET)
	if inRange then self.forceDescent = false end
	pcall(function()
		myRoot.CFrame = CFrame.new(targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE, y, targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE) * CFrame.Angles(math.rad(KILLALL_PITCH_DEGREES), 0, 0)
		myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero
	end)
end
function KillAll:CheckEnemyHealth(targetRoot)
	local th = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
	if not th then return false end
	if self.lastEnemyHealth == nil or th.Health < self.lastEnemyHealth then
		self.lastEnemyHealth = th.Health; self.lastHealthChangeTime = os.clock(); return false
	end
	return (os.clock() - self.lastHealthChangeTime) >= KILLALL_HEALTH_STALL_TIME
end
function KillAll:Update(dt)
	if not IsInMatchStrict() then
		self:ResetState(); self.currentTarget = nil; self.lockedTargetPlayer = nil; self.lastStickTarget = nil; self.targetFloorY = nil; return
	end
	local myRoot = self:GetRoot(player)
	if not myRoot then self:ResetState(); return end
	if State.KillOnlyKnife then
		local knife, eq = self:FindKnife()
		if not knife then
			local hn = self:GetHumanoid(player)
			if hn and hn.PlatformStand then pcall(function() hn.PlatformStand = false end) end
			self.sticking = false; self.lastStickTarget = nil; self.inKnifeRangeNow = false; return
		end
		if not eq then self:EquipKnife() end
	end
	if self.lastStickTargetHum and (not self.lastStickTargetHum.Parent or self.lastStickTargetHum.Health <= 0) then
		local baseY = self.safePosition and self.safePosition.Y or myRoot.Position.Y
		pcall(function()
			myRoot.CFrame = CFrame.new(myRoot.Position.X, baseY - KILLALL_HIDE_DEPTH, myRoot.Position.Z)
			myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero
		end)
		self.hiding = true; self.hidingUntil = os.clock() + KILLALL_HIDE_DURATION
		self.lastStickTargetHum = nil; self.lastStickTarget = nil; self.sticking = false; return
	end
	if self.hiding then
		if os.clock() >= self.hidingUntil then self.hiding = false
		else pcall(function() myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero end); return end
	end
	if self.safePosition and myRoot.Position.Y < (self.safePosition.Y - KILLALL_VOID_PROTECTION) then
		pcall(function() myRoot.CFrame = CFrame.new(self.safePosition); myRoot.AssemblyLinearVelocity = Vector3.zero end)
		self:ResetState(); return
	end
	local target = self:GetClosestEnemy()
	if target then self.currentTarget = target; self.lastTargetSeenTime = os.clock() end
	if not target then
		if (os.clock() - (self.lastTargetSeenTime or 0)) < KILLALL_TARGET_GRACE_TIME and self.safePosition and myRoot.Position.Y < (self.safePosition.Y - 2) then
			pcall(function() myRoot.AssemblyLinearVelocity = Vector3.zero; myRoot.AssemblyAngularVelocity = Vector3.zero end); return
		end
		if self.safePosition and myRoot.Position.Y < (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
			pcall(function() myRoot.CFrame = CFrame.new(self.safePosition); myRoot.AssemblyLinearVelocity = Vector3.zero end)
		end
		self:ResetState(); return
	end
	self:DisableCollisions()
	if self.lastStickTarget and self:IsInKnifeRange(myRoot, self.lastStickTarget) and not self.inKnifeRangeNow then
		self.swingAccumulator = State.KillSwingSpeed; self.inKnifeRangeNow = true
	end
	self:SwingKnife(dt or 0)
	local hum = self:GetHumanoid(player)
	if hum and not hum.PlatformStand then pcall(function() hum.PlatformStand = true end) end
	if self.safePosition and myRoot.Position.Y >= (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
		self.safePosition = Vector3.new(myRoot.Position.X, self.safePosition.Y, myRoot.Position.Z)
	end
	if not self.sticking and not State.KillInstant then self:ForceUnderground(myRoot, target) end
	if self.sticking then
		if target ~= self.lastStickTarget or (os.clock() - self.stickingStartTime) > KILLALL_STICK_MAX_TIME or not self:CanStickToTarget(myRoot, target) or self:CheckEnemyHealth(target) then
			self.sticking = false; self.targetFloor = nil; self.inKnifeRangeNow = false; self.forceDescent = false
		else
			self:StickToTarget(myRoot, target); return
		end
	end
	self:ApproachTarget(myRoot, target, dt or 0)
end
function KillAll:Start()
	if self.running then return end
	self.running = true
	local myRoot = self:GetRoot(player)
	if myRoot then
		local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances = { player.Character }
		local res = workspace:Raycast(myRoot.Position + Vector3.new(0, 5, 0), Vector3.new(0, -500, 0), params)
		self.safePosition = res and Vector3.new(myRoot.Position.X, res.Position.Y + 3, myRoot.Position.Z) or myRoot.Position
	end
	self.connections:Add(RunService.Heartbeat:Connect(function(dt) if self.running then self:Update(dt) end end))
end
function KillAll:Stop()
	if not self.running then return end
	local myRoot = self:GetRoot(player)
	if myRoot and self.safePosition then pcall(function() myRoot.CFrame = CFrame.new(self.safePosition); myRoot.AssemblyLinearVelocity = Vector3.zero end) end
	self.running = false; self.connections:Cleanup(); self.connections = ConnectionManager.new(); self:ResetState()
end
local KillAllInstance = KillAll.new()

-- Fly
local flyEnabled = false
local flyConn = nil
local flySavedCollide = {}
local flyInput = { f = false, b = false, l = false, r = false, u = false, d = false }
local flyButtons = {}
local FLY_ACCENT = Color3.fromRGB(120, 40, 255)
local FLY_BTN, FLY_PAD = 46, 8

local flyTouchGui = Instance.new("ScreenGui")
flyTouchGui.Name = "AlexFlyControls"
flyTouchGui.ResetOnSpawn = false
flyTouchGui.DisplayOrder = 998
flyTouchGui.Parent = playerGui

local function resetBotones(reg) for _, r in ipairs(reg) do pcall(r) end end
local function makeFlyPanel(w, h, pos, accent)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromOffset(w, h); frame.Position = pos
	frame.BackgroundColor3 = Color3.fromRGB(17, 0, 60); frame.BackgroundTransparency = 0.2; frame.BorderSizePixel = 0; frame.Visible = false; frame.Parent = flyTouchGui
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
	local s = Instance.new("UIStroke", frame); s.Color = accent; s.Thickness = 1.5; s.Transparency = 0.2
	makeDraggable(frame, frame)
	local c = Instance.new("Frame")
	c.Size = UDim2.fromOffset(26, 26); c.AnchorPoint = Vector2.new(0.5, 0.5); c.Position = UDim2.fromScale(0.5, 0.5)
	c.BackgroundColor3 = accent; c.BackgroundTransparency = 0.55; c.BorderSizePixel = 0; c.ZIndex = 0; c.Parent = frame
	Instance.new("UICorner", c).CornerRadius = UDim.new(1, 0)
	return frame
end
local function makeHoldButton(parent, sym, anc, pos, accent, reg, onDown, onUp)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(FLY_BTN, FLY_BTN); b.AnchorPoint = anc; b.Position = pos
	b.BackgroundColor3 = accent; b.BackgroundTransparency = 0.08; b.BorderSizePixel = 0; b.AutoButtonColor = false
	b.Font = Enum.Font.GothamBold; b.TextSize = 20; b.TextColor3 = Color3.new(1, 1, 1); b.Text = sym; b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	local borde = Instance.new("UIStroke", b); borde.Color = Color3.new(1, 1, 1); borde.Thickness = 1; borde.Transparency = 0.7
	local held = false
	local function esClick(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
	local function pintar(act)
		b.BackgroundColor3 = act and accent:Lerp(Color3.new(1, 1, 1), 0.45) or accent
		borde.Transparency = act and 0.15 or 0.7
	end
	local function soltar()
		if not held then return end; held = false; onUp(); pintar(false)
	end
	b.InputBegan:Connect(function(i) if esClick(i) and not held then held = true; onDown(); pintar(true) end end)
	b.InputEnded:Connect(function(i) if esClick(i) then soltar() end end)
	UserInputService.InputEnded:Connect(function(i) if esClick(i) then soltar() end end)
	table.insert(reg, soltar)
	return b
end
local flyMoveFrame = makeFlyPanel(150, 150, UDim2.new(0, 16, 0.5, -75), FLY_ACCENT)
makeHoldButton(flyMoveFrame, "▲", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), FLY_ACCENT, flyButtons, function() flyInput.f = true end, function() flyInput.f = false end)
makeHoldButton(flyMoveFrame, "◀", Vector2.new(0, 0.5), UDim2.new(0, FLY_PAD, 0.5, 0), FLY_ACCENT, flyButtons, function() flyInput.l = true end, function() flyInput.l = false end)
makeHoldButton(flyMoveFrame, "▶", Vector2.new(1, 0.5), UDim2.new(1, -FLY_PAD, 0.5, 0), FLY_ACCENT, flyButtons, function() flyInput.r = true end, function() flyInput.r = false end)
makeHoldButton(flyMoveFrame, "▼", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), FLY_ACCENT, flyButtons, function() flyInput.b = true end, function() flyInput.b = false end)
local flyVertFrame = makeFlyPanel(62, 150, UDim2.new(0, 174, 0.5, -75), FLY_ACCENT)
makeHoldButton(flyVertFrame, "⬆", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), FLY_ACCENT, flyButtons, function() flyInput.u = true end, function() flyInput.u = false end)
makeHoldButton(flyVertFrame, "⬇", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), FLY_ACCENT, flyButtons, function() flyInput.d = true end, function() flyInput.d = false end)

local function flySetCollisions(state)
	local c = player.Character; if not c then return end
	if state then
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") then
				if flySavedCollide[p] == nil then flySavedCollide[p] = p.CanCollide end
				p.CanCollide = false
			end
		end
	else
		for p, v in pairs(flySavedCollide) do if p.Parent then pcall(function() p.CanCollide = v end) end end
		table.clear(flySavedCollide)
	end
end
local function flyStop()
	if not flyEnabled then return end
	flyEnabled = false; State.Fly = false
	if flyConn then flyConn:Disconnect(); flyConn = nil end
	for k in pairs(flyInput) do flyInput[k] = false end
	resetBotones(flyButtons); flySetCollisions(false)
	flyMoveFrame.Visible = false; flyVertFrame.Visible = false
	local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if h then pcall(function() h.PlatformStand = false end) end
end
local function flyStart()
	if flyEnabled then return end
	local c = player.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local h = c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end
	flyEnabled = true; State.Fly = true; resetBotones(flyButtons); flySetCollisions(true)
	pcall(function() h.PlatformStand = true end)
	r.AssemblyLinearVelocity = Vector3.zero; r.AssemblyAngularVelocity = Vector3.zero
	flyMoveFrame.Visible = true; flyVertFrame.Visible = true
	flyConn = RunService.RenderStepped:Connect(function(dt)
		if not flyEnabled then return end
		local cc = player.Character; local rr = cc and cc:FindFirstChild("HumanoidRootPart"); local hh = cc and cc:FindFirstChildOfClass("Humanoid")
		if not rr or not hh or hh.Health <= 0 then flyStop(); return end
		local cam = workspace.CurrentCamera; local move = Vector3.zero
		if flyInput.f or UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
		if flyInput.b or UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
		if flyInput.r or UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
		if flyInput.l or UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
		if not (flyInput.f or flyInput.b or flyInput.l or flyInput.r) and hh.MoveDirection.Magnitude > 0.05 then
			move += Vector3.new(hh.MoveDirection.X, 0, hh.MoveDirection.Z)
		end
		if flyInput.u or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
		if flyInput.d or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
		if move.Magnitude > 0.05 then
			local mult = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and 2 or 1
			rr.CFrame = rr.CFrame + move.Unit * State.FlySpeed * mult * dt
		end
		rr.AssemblyLinearVelocity = Vector3.zero; rr.AssemblyAngularVelocity = Vector3.zero
		if not hh.PlatformStand then hh.PlatformStand = true end
	end)
end

-- Speed
local speedOriginalWalk = setmetatable({}, { __mode = "k" })
local speedVarActual = 0
local speedVarTimer = 0
local function speedRestaurar(char)
	char = char or player.Character; if not char then return end
	local h = char:FindFirstChildOfClass("Humanoid")
	if h then pcall(function() h.WalkSpeed = speedOriginalWalk[char] or 16 end) end
	speedOriginalWalk[char] = nil
end
RunService.Heartbeat:Connect(function(dt)
	if not State.Speed then return end
	local c = player.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); local r = c and c:FindFirstChild("HumanoidRootPart")
	if not h or not r or h.Health <= 0 or flyEnabled or h.PlatformStand then return end
	if speedOriginalWalk[c] == nil then speedOriginalWalk[c] = h.WalkSpeed end
	if h.WalkSpeed ~= speedOriginalWalk[c] then h.WalkSpeed = speedOriginalWalk[c] end
	local obj = State.SpeedValue
	if State.SpeedRandom then
		speedVarTimer = speedVarTimer + dt
		if speedVarTimer >= 0.9 then speedVarTimer = 0; speedVarActual = (math.random() * 2 - 1) * 1.5 end
		obj = math.max(16, State.SpeedValue + speedVarActual)
	end
	if h.MoveDirection.Magnitude > 0.1 then
		local extra = math.max(0, obj - h.WalkSpeed)
		if extra > 0 then r.CFrame = r.CFrame + Vector3.new(h.MoveDirection.X, 0, h.MoveDirection.Z).Unit * extra * dt end
	end
end)

-- Aimbot / Silent Aim / Auto Shoot / Equip Gun
getgenv().NexvyrTargetPart = nil
local oldNamecall
if hookmetamethod and getnamecallmethod and checkcaller then
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		local method = getnamecallmethod()
		if not checkcaller() and getgenv().NexvyrTargetPart then
			if method == "Raycast" and self == workspace then
				local target = getgenv().NexvyrTargetPart
				if target and target.Parent then
					local origin, direction, p3 = ...
					if typeof(direction) == "Vector3" and direction.Magnitude > 20 then
						local camPos = workspace.CurrentCamera.CFrame.Position
						if (origin - camPos).Magnitude >= 1 then
							return oldNamecall(self, origin, (target.Position - origin).Unit * 5000, p3)
						end
					end
				else getgenv().NexvyrTargetPart = nil end
			elseif self == workspace and typeof(method) == "string" and method:sub(1, 13) == "FindPartOnRay" then
				local target = getgenv().NexvyrTargetPart
				if target and target.Parent then
					local ray, p2, p3, p4 = ...
					if typeof(ray) == "Ray" and ray.Direction.Magnitude > 20 then
						local camPos = workspace.CurrentCamera.CFrame.Position
						if (ray.Origin - camPos).Magnitude >= 1 then
							return oldNamecall(self, Ray.new(ray.Origin, (target.Position - ray.Origin).Unit * 5000), p2, p3, p4)
						end
					end
				else getgenv().NexvyrTargetPart = nil end
			end
		end
		return oldNamecall(self, ...)
	end)
end

task.spawn(function()
	local gunRayParams = RaycastParams.new(); gunRayParams.FilterType = Enum.RaycastFilterType.Exclude
	while task.wait(0.1) do
		if not State.EquipGun or not IsInMatchStrict() then continue end
		local c = player.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); local r = c and c:FindFirstChild("HumanoidRootPart")
		if not c or not h or h.Health <= 0 or not r then continue end
		local originPos = (c:FindFirstChild("Head") and c.Head.Position) or r.Position
		local hayVisible = false
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and esEnemigoValido(p) and p.Character then
				local tp = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("UpperTorso") or p.Character:FindFirstChild("Torso") or p.Character:FindFirstChild("HumanoidRootPart")
				if tp and tp:IsA("BasePart") then
					gunRayParams.FilterDescendantsInstances = { c, p.Character }
					if not workspace:Raycast(originPos, tp.Position - originPos, gunRayParams) and IsInMatchStrict() then
						hayVisible = true; break
					end
				end
			end
		end
		if not hayVisible then continue end
		local pistola = obtenerPistola()
		if pistola and pistola.Parent ~= c then pcall(function() h:EquipTool(pistola) end) end
		task.wait(0.35)
		c = player.Character; h = c and c:FindFirstChildOfClass("Humanoid")
		if c and h then pcall(function() h:UnequipTools() end) end
		task.wait(1.9)
	end
end)

task.spawn(function()
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
	while task.wait(0.1) do
		if (State.AutoShoot or State.AutoShootAgresivo) and not estaEnLobby() then
			local c = player.Character
			if not c or not c:FindFirstChild("HumanoidRootPart") then continue end
			local arma = c:FindFirstChildOfClass("Tool")
			if not arma or not arma:FindFirstChild("Handle") or esCuchillo(arma) then
				if not State.ShotTrigger then getgenv().NexvyrTargetPart = nil end
				continue
			end
			local closest, bestD = nil, math.huge
			local myPos = c.HumanoidRootPart.Position; local headPos = c:FindFirstChild("Head") and c.Head.Position or myPos
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and isEnemy(p) and p.Character then
					local eh = p.Character:FindFirstChildOfClass("Humanoid")
					if eh and eh.Health > 0 then
						params.FilterDescendantsInstances = { c, p.Character }
						local function checkPart(part)
							local dist = (part.Position - myPos).Magnitude
							if dist < bestD then
								local s = part.Size
								local offs = { Vector3.zero, Vector3.new(0, s.Y / 2.1, 0), Vector3.new(0, -s.Y / 2.1, 0) }
								for _, off in ipairs(offs) do
									if not workspace:Raycast(headPos, (part.CFrame * off) - headPos, params) then
										bestD = dist; closest = part; break
									end
								end
							end
						end
						if State.AutoShootAgresivo or State.AutoShootTarget == "Cuerpo Completo" then
							for _, part in ipairs(p.Character:GetChildren()) do if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then checkPart(part) end end
						elseif State.AutoShootTarget == "Cabeza" then
							local hd = p.Character:FindFirstChild("Head"); if hd and hd:IsA("BasePart") then checkPart(hd) end
						else
							for _, n in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart" }) do local pt = p.Character:FindFirstChild(n); if pt and pt:IsA("BasePart") then checkPart(pt) end end
						end
					end
				end
			end
			if closest then
				getgenv().NexvyrTargetPart = closest
				pcall(function() arma:Activate(); task.delay(0.05, function() if arma.Parent == c then arma:Deactivate() end end) end)
				task.wait(0.2)
			elseif not State.ShotTrigger then
				getgenv().NexvyrTargetPart = nil
			end
		end
	end
end)

task.spawn(function()
	local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Exclude
	while task.wait(0.1) do
		if (State.SilentAim or State.SilentAimFOV) and not estaEnLobby() then
			local c = player.Character
			if not c or not c:FindFirstChild("HumanoidRootPart") then continue end
			local closest, bestCenter, bestDist = nil, math.huge, math.huge
			local myPos = c.HumanoidRootPart.Position; local headPos = c:FindFirstChild("Head") and c.Head.Position or myPos
			local vc = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and isEnemy(p) and p.Character then
					local eh = p.Character:FindFirstChildOfClass("Humanoid")
					if eh and eh.Health > 0 then
						local parts = {}
						if State.SilentAimTarget == "Cabeza" then
							local hd = p.Character:FindFirstChild("Head"); if hd then table.insert(parts, hd) end
						elseif State.SilentAimTarget == "Torso" then
							for _, n in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart" }) do local pt = p.Character:FindFirstChild(n); if pt and pt:IsA("BasePart") then table.insert(parts, pt) end end
						else
							for _, pt in ipairs(p.Character:GetChildren()) do if pt:IsA("BasePart") and pt.Name ~= "HumanoidRootPart" then table.insert(parts, pt) end end
						end
						params.FilterDescendantsInstances = { c, p.Character }
						for _, pt in ipairs(parts) do
							local df = (pt.Position - myPos).Magnitude
							local p2d, onScr = camera:WorldToViewportPoint(pt.Position)
							local dc = (Vector2.new(p2d.X, p2d.Y) - vc).Magnitude
							local ok = (State.SilentAimFOV and onScr and dc <= State.FOVRadius and dc < bestCenter) or (State.SilentAim and not State.SilentAimFOV and df < bestDist)
							if ok and not workspace:Raycast(headPos, pt.Position - headPos, params) then
								bestCenter = dc; bestDist = df; closest = pt
							end
						end
					end
				end
			end
			if closest then getgenv().NexvyrTargetPart = closest
			elseif not State.AutoShoot and not State.AutoShootAgresivo and not State.ShotTrigger then getgenv().NexvyrTargetPart = nil end
		end
	end
end)

-- ESP & FOV
local ATRIBUTOS_PARTIDA = { "Game", "Match", "Map", "Arena", "Round", "Room", "InstanceId", "ServerMatch" }
local function mismaPartidaConJugador(targetPlayer)
	if not targetPlayer or targetPlayer == player or not IsInMatchStrict() then return false end
	local myChar = player.Character; local theirChar = targetPlayer.Character
	if not myChar or not theirChar then return false end
	for _, attr in ipairs(ATRIBUTOS_PARTIDA) do
		local mv = player:GetAttribute(attr); if mv == nil then mv = myChar:GetAttribute(attr) end
		local tv = targetPlayer:GetAttribute(attr); if tv == nil then tv = theirChar:GetAttribute(attr) end
		if mv ~= nil and mv ~= "" and tv ~= nil and tv ~= "" then
			if tostring(mv) ~= tostring(tv) then return false end
		elseif (mv ~= nil and mv ~= "") ~= (tv ~= nil and tv ~= "") then
			return false
		end
	end
	if player:GetAttribute("InLobby") == false and targetPlayer:GetAttribute("InLobby") == true then return false end
	return true
end

local serverDeadCharacters = setmetatable({}, { __mode = "k" })
local activeESPs = {}
local MAX_ESP_DISTANCE = 600

local function esObjetivoValidoESP(targetPlayer)
	if not mismaPartidaConJugador(targetPlayer) or not isEnemy(targetPlayer) then return false end
	local c = targetPlayer.Character
	if not c or serverDeadCharacters[c] then return false end
	local h = c:FindFirstChildOfClass("Humanoid"); local r = c:FindFirstChild("HumanoidRootPart"); local hd = c:FindFirstChild("Head")
	if not h or h.Health <= 0 or not r or not hd or c:FindFirstChildOfClass("ForceField") then return false end
	if targetPlayer.Team then
		local tName = string.lower(targetPlayer.Team.Name)
		if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then return false end
	end
	return true
end

local function cleanESP(targetPlayer)
	if activeESPs[targetPlayer] then
		if activeESPs[targetPlayer].Highlight then pcall(function() activeESPs[targetPlayer].Highlight:Destroy() end) end
		activeESPs[targetPlayer] = nil
	end
end

local function watchDeath(char)
	if not char then return end
	task.spawn(function()
		local h = char:WaitForChild("Humanoid", 10); if not h then return end
		if h.Health <= 0 then serverDeadCharacters[char] = true; local p = Players:GetPlayerFromCharacter(char); if p then cleanESP(p) end; return end
		h.Died:Connect(function() serverDeadCharacters[char] = true; local p = Players:GetPlayerFromCharacter(char); if p then cleanESP(p) end end)
	end)
end
for _, p in ipairs(Players:GetPlayers()) do if p ~= player then if p.Character then watchDeath(p.Character) end; p.CharacterAdded:Connect(watchDeath) end end
Players.PlayerAdded:Connect(function(p) if p ~= player then if p.Character then watchDeath(p.Character) end; p.CharacterAdded:Connect(watchDeath) end end)

local visOverlayGui = Instance.new("ScreenGui")
visOverlayGui.Name = "AlexVisOverlayGui"; visOverlayGui.ResetOnSpawn = false; visOverlayGui.IgnoreGuiInset = true; visOverlayGui.DisplayOrder = 997; visOverlayGui.Parent = playerGui

local fovRingFrame = Instance.new("Frame")
fovRingFrame.AnchorPoint = Vector2.new(0.5, 0.5); fovRingFrame.BackgroundTransparency = 1; fovRingFrame.BorderSizePixel = 0; fovRingFrame.Visible = false; fovRingFrame.Parent = visOverlayGui
Instance.new("UICorner", fovRingFrame).CornerRadius = UDim.new(1, 0)
local fovRingStroke = Instance.new("UIStroke", fovRingFrame); fovRingStroke.Thickness = 1.2; fovRingStroke.Transparency = 0.25

local uiLines, uiBoxes = {}, {}
local function getOrCreateLine(p)
	if not uiLines[p] then
		local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.BorderSizePixel = 0; f.BackgroundTransparency = 0.35; f.Visible = false; f.Parent = visOverlayGui
		uiLines[p] = f
	end
	return uiLines[p]
end
local function getOrCreateBox(p)
	if not uiBoxes[p] then
		local sq = Instance.new("Frame"); sq.BackgroundTransparency = 1; sq.BorderSizePixel = 0; sq.Visible = false; sq.Parent = visOverlayGui
		Instance.new("UICorner", sq).CornerRadius = UDim.new(0, 4)
		local st = Instance.new("UIStroke", sq); st.Thickness = 1.2; st.Transparency = 0.2
		uiBoxes[p] = sq
	end
	return uiBoxes[p]
end
local function hidePlayerVisuals(p)
	if uiLines[p] then uiLines[p].Visible = false end
	if uiBoxes[p] then uiBoxes[p].Visible = false end
end
local function destroyPlayerVisuals(p)
	if uiLines[p] then pcall(function() uiLines[p]:Destroy() end); uiLines[p] = nil end
	if uiBoxes[p] then pcall(function() uiBoxes[p]:Destroy() end); uiBoxes[p] = nil end
end

task.spawn(function()
	while task.wait(0.15) do
		local col = getVisualColor()
		if State.ESP and IsInMatchStrict() then
			local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local mp = mr and mr.Position
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player then
					local c = p.Character
					if esObjetivoValidoESP(p) and c then
						local hrp = c:FindFirstChild("HumanoidRootPart")
						local dist = (mp and hrp) and (hrp.Position - mp).Magnitude or 0
						if dist <= MAX_ESP_DISTANCE then
							if activeESPs[p] and activeESPs[p].Char ~= c then cleanESP(p) end
							if not activeESPs[p] then
								local hl = Instance.new("Highlight")
								hl.FillColor = col; hl.FillTransparency = 0.92; hl.OutlineTransparency = 0.22; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
								hl.Adornee = c; hl.Parent = espFolder
								activeESPs[p] = { Highlight = hl, Char = c }
							end
							activeESPs[p].Highlight.Enabled = State.ESPGlow
							activeESPs[p].Highlight.OutlineColor = col
							activeESPs[p].Highlight.FillColor = col
						else cleanESP(p) end
					else cleanESP(p) end
				end
			end
		else
			for _, p in ipairs(Players:GetPlayers()) do cleanESP(p) end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	visualCurrentColor = getVisualColor()
	local col = visualCurrentColor
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	if State.ShowFOV then
		fovRingFrame.Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2)
		fovRingFrame.Size = UDim2.fromOffset(math.max(16, State.FOVRadius * 2), math.max(16, State.FOVRadius * 2))
		fovRingStroke.Color = col; fovRingFrame.Visible = true
	else fovRingFrame.Visible = false end
	local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local mp = mr and mr.Position
	local orig = Vector2.new(vp.X / 2, vp.Y - 12)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			local c = p.Character; local hrp = c and c:FindFirstChild("HumanoidRootPart"); local hd = c and c:FindFirstChild("Head")
			local dist = (mp and hrp) and (hrp.Position - mp).Magnitude or 0
			if esObjetivoValidoESP(p) and hrp and hd and cam and dist <= MAX_ESP_DISTANCE then
				local rp, rVis = cam:WorldToViewportPoint(hrp.Position)
				local tp = cam:WorldToViewportPoint(hd.Position + Vector3.new(0, 0.7, 0))
				local bp = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.0, 0))
				if rVis and rp.Z > 0 then
					local tPt = Vector2.new(rp.X, bp.Y)
					if State.ESPLines then
						local ln = getOrCreateLine(p); local diff = tPt - orig
						ln.Size = UDim2.fromOffset(math.max(2, diff.Magnitude), 1)
						ln.Position = UDim2.fromOffset((orig.X + tPt.X) / 2, (orig.Y + tPt.Y) / 2)
						ln.Rotation = math.deg(math.atan2(diff.Y, diff.X)); ln.BackgroundColor3 = col; ln.Visible = true
					elseif uiLines[p] then uiLines[p].Visible = false end
					if State.ESPBoxes then
						local bh = math.clamp(math.abs(bp.Y - tp.Y), 16, 520); local bw = math.clamp(bh * 0.54, 12, 360)
						local sq = getOrCreateBox(p); sq.Position = UDim2.fromOffset(rp.X - bw / 2, math.min(tp.Y, bp.Y)); sq.Size = UDim2.fromOffset(bw, bh)
						local st = sq:FindFirstChildOfClass("UIStroke"); if st then st.Color = col end; sq.Visible = true
					elseif uiBoxes[p] then uiBoxes[p].Visible = false end
				else hidePlayerVisuals(p) end
			else hidePlayerVisuals(p) end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) cleanESP(p); destroyPlayerVisuals(p) end)

-- AutoFarm Evento
task.spawn(function()
	while task.wait(0.05) do
		if not State.AutoEventFarm then continue end
		pcall(function()
			local net = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
			local rf = net and net:FindFirstChild("RE/Events/CollectEventSpawnable")
			if rf then rf:FireServer() end
		end)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local container = workspace:FindFirstChild("SpawnablesClient")
		if hrp and container then
			for _, obj in ipairs(container:GetChildren()) do
				if not State.AutoEventFarm then break end
				local tp = obj:FindFirstChild("Touch")
				if tp and firetouchinterest then
					pcall(function() firetouchinterest(hrp, tp, 0); firetouchinterest(hrp, tp, 1) end)
				end
			end
		end
	end
end)

-- Animaciones
local animationData = {
	["Old School"] = { Walk = 10921244891, Run = 10921240218, Jump = 10921242013, Fall = 10921241244, SwimIdle = 10921244018, Swim = 10921243048, Idle = 10921230744, Idle2 = 10921232093, Climb = 10921229866 },
	["Adidas Sports"] = { Walk = 18537392113, Run = 18537384940, Jump = 18537380791, Fall = 18537367238, SwimIdle = 18537387180, Swim = 18537389531, Idle = 18537376492, Idle2 = 18537371272, Climb = 18537363391 },
	["Adidas Community"] = { Walk = 122150855457006, Run = 82598234841035, Jump = 75290611992385, Fall = 98600215928904, SwimIdle = 109346520324160, Swim = 133308483266208, Idle = 122257458498464, Idle2 = 102357151005774, Climb = 88763136693023 },
	["Adidas Aura"] = { Walk = 83842218823011, Run = 118320322718866, Jump = 109996626521204, Fall = 95603166884636, SwimIdle = 94922130551805, Swim = 134530128383903, Idle = 110211186840347, Idle2 = 114191137265065, Climb = 97824616490448 },
	["Wicked Popular"] = { Walk = 92072849924640, Run = 72301599441680, Jump = 104325245285198, Fall = 121152442762481, Idle = 118832222982049, Idle2 = 76049494037641, SwimIdle = 113199415118199, Swim = 99384245425157, Climb = 131326830509784 },
	["Elder"] = { Walk = 10921111375, Run = 10921104374, Jump = 10921107367, Fall = 10921105765, SwimIdle = 10921110146, Swim = 10921108971, Idle = 10921101664, Idle2 = 10921102574, Climb = 10921100400 },
	["Zombie"] = { Walk = 10921355261, Run = 616163682, Jump = 10921351278, Fall = 10921350320, SwimIdle = 10921353442, Swim = 10921352344, Idle = 10921344533, Idle2 = 10921345304, Climb = 10921343576 },
	["Mage"] = { Walk = 10921152678, Run = 10921148209, Jump = 10921149743, Fall = 10921148939, SwimIdle = 10921121151661, Swim = 10921150788, Idle = 10921144709, Idle2 = 10921145797, Climb = 10921143404 },
	["Catwalk Glam"] = { Walk = 109168724482748, Run = 81024476153754, Jump = 116936326516985, Fall = 92294537340807, SwimIdle = 98854111361360, Swim = 134591743181628, Idle = 133806214992291, Idle2 = 94970088341563, Climb = 119377220967554 },
	["Astronaut"] = { Walk = 10921046031, Run = 10921039308, Jump = 10921042494, Fall = 10921040576, SwimIdle = 10921045006, Swim = 10921044000, Idle = 10921034824, Idle2 = 10921036806, Climb = 10921032124 },
	['Wicked "Dancing Through Life"'] = { Walk = 73718308412641, Run = 135515454877967, Jump = 78508480717326, Fall = 78147885297412, SwimIdle = 129183123083281, Swim = 110657013921774, Idle = 92849173543269, Idle2 = 132238900951109, Climb = 129447497744818 },
	["Werewolf"] = { Walk = 10921342074, Run = 10921336997, Fall = 10921337907, SwimIdle = 10921341319, Swim = 10921340419, Idle = 10921330408, Idle2 = 10921321367, Climb = 10921329322 },
	["Superhero"] = { Walk = 10921298616, Run = 10921291831, Jump = 10921294559, Fall = 10921293373, SwimIdle = 10921297391, Swim = 10921295495, Idle = 10921288909, Idle2 = 10921290167, Climb = 10921286811 },
	["Toy"] = { Walk = 10921312010, Run = 10921306285, Jump = 10921308158, Fall = 10921307372, SwimIdle = 10921310341, Swim = 10921309319, Idle = 10921301576, Climb = 10921300839 },
	["No Boundaries"] = { Walk = 18747074203, Run = 18747070484, Jump = 18747069148, Fall = 18747062535, SwimIdle = 18747071682, Swim = 18747073181, Idle = 18747067405, Idle2 = 18747063918, Climb = 18747060903 },
	["NFL"] = { Walk = 110358958299415, Run = 117333533048078, Jump = 119846112151352, Fall = 129773241321032, SwimIdle = 79090109939093, Swim = 132697394189921, Idle = 92080889861410, Idle2 = 74451233229259, Climb = 134630013742019 },
	["Amazon Unboxed"] = { Walk = 90478085024465, Run = 134824450619865, Jump = 121454505477205, Fall = 94788218468396, SwimIdle = 129126268464847, Swim = 105962919001086, Idle = 98281136301627, Climb = 121145883950231 },
	["Vampire"] = { Walk = 10921326949, Run = 10921320299, Jump = 10921322186, Fall = 10921321317, SwimIdle = 10921325443, Swim = 10921324408, Idle = 10921315373, Climb = 10921314188 },
	["Ninja"] = { Walk = 656121766, Run = 656118852, Jump = 656117878, Fall = 656115606, SwimIdle = 656121397, Swim = 656119721, Idle = 656117400, Idle2 = 656118341, Climb = 656114359 },
	["Robot"] = { Walk = 616095330, Run = 616091570, Jump = 616090535, Fall = 616087089, SwimIdle = 616094091, Swim = 616092998, Idle = 616088211, Idle2 = 616089559, Climb = 616086039 },
	["Levitation"] = { Walk = 616013216, Run = 616010382, Jump = 616008936, Fall = 616005863, SwimIdle = 616012453, Swim = 616011509, Idle = 616006778, Idle2 = 616008087, Climb = 616003713 },
	["Stylish"] = { Walk = 616146177, Run = 616140816, Jump = 616139451, Fall = 616134815, SwimIdle = 616144772, Swim = 616143378, Idle = 616136790, Idle2 = 616138447, Climb = 616133594 },
	["Bubbly"] = { Walk = 910034870, Run = 910025107, Jump = 910016857, Fall = 910001910, SwimIdle = 910030921, Swim = 910028158, Idle = 910004836, Idle2 = 910009958, Climb = 909997997 },
	["Cartoon"] = { Walk = 742640026, Run = 742638842, Jump = 742637942, Fall = 742637151, SwimIdle = 742639812, Swim = 742639220, Idle = 742637544, Idle2 = 742638445, Climb = 742636889 }
}

local function applyCustomAnims(customData)
	if not customData then return end
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local animate = char:FindFirstChild("Animate")
	if not hum or not animate then return end

	if not originalAnimSet then
		local function getAnim(folderName, animName)
			local f = animate:FindFirstChild(folderName)
			local a = f and f:FindFirstChild(animName)
			local id = (a and a:IsA("Animation") and a.AnimationId:match("%d+"))
			return id and tonumber(id) or nil
		end
		originalAnimSet = {
			Idle = getAnim("idle", "Animation1") or 507766666,
			Idle2 = getAnim("idle", "Animation2") or 507766951,
			Walk = getAnim("walk", "WalkAnim") or 507777826,
			Run = getAnim("run", "RunAnim") or 507767714,
			Jump = getAnim("jump", "JumpAnim") or 507765000,
			Climb = getAnim("climb", "ClimbAnim") or 507765644,
			Fall = getAnim("fall", "FallAnim") or 507767968,
			Swim = getAnim("swim", "Swim") or 507784897,
			SwimIdle = getAnim("swimidle", "SwimIdle") or 507785072,
		}
	end

	for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
		track:Stop(0)
	end

	animate.Disabled = true
	task.wait(0.05)

	local function setAnim(folderName, animName, animId)
		if not animId then return end
		local f = animate:FindFirstChild(folderName)
		local a = f and f:FindFirstChild(animName)
		if a and a:IsA("Animation") then
			a.AnimationId = "rbxassetid://" .. tostring(animId)
		end
	end

	setAnim("idle", "Animation1", customData.Idle)
	setAnim("idle", "Animation2", customData.Idle2 or customData.Idle)
	setAnim("walk", "WalkAnim", customData.Walk)
	setAnim("run", "RunAnim", customData.Run)
	setAnim("jump", "JumpAnim", customData.Jump)
	setAnim("climb", "ClimbAnim", customData.Climb)
	setAnim("fall", "FallAnim", customData.Fall)
	setAnim("swim", "Swim", customData.Swim)
	setAnim("swimidle", "SwimIdle", customData.SwimIdle or customData.Swim)

	task.wait(0.05)
	animate.Disabled = false
	hum:ChangeState(Enum.HumanoidStateType.Landed)
	task.wait(0.05)
	hum:ChangeState(Enum.HumanoidStateType.Running)
end

player.CharacterAdded:Connect(function(newChar)
	table.clear(flySavedCollide)
	speedOriginalWalk[newChar] = nil
	speedVarActual = 0; speedVarTimer = 0
	for p in pairs(marcaAliadoCache) do marcaAliadoCache[p] = nil end
	if flyEnabled then task.spawn(function() task.wait(0.6); if flyEnabled then flyStart() end end) end
	if activeAnimSet then
		task.spawn(function()
			task.wait(0.8)
			if activeAnimSet then applyCustomAnims(activeAnimSet) end
		end)
	end
end)

-- ================= 3. INTERFAZ OASISUI CONECTADA =================
local OasisUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Mold53/OasisUI/main/dist/OasisUI.lua"))()

local Window = OasisUI:CreateWindow({
	Title = "Alexander",
	Subtitle = "A • Hub",
	Icon = "A",
	Folder = "AlexanderHub",
	Theme = "Amethyst",
	ToggleKey = Enum.KeyCode.RightShift,
})

local CombatTab = Window:Tab({ Title = "Combat", Icon = "crosshair" })
local VisualsTab = Window:Tab({ Title = "Visuales", Icon = "eye" })
local MoveTab = Window:Tab({ Title = "Movimiento", Icon = "zap" })
local KillTab = Window:Tab({ Title = "Kill All", Icon = "swords" })
local FarmTab = Window:Tab({ Title = "AutoFarm", Icon = "repeat" })
local AnimTab = Window:Tab({ Title = "Animaciones", Icon = "sparkles" })

-- Combat (Silent Aim, FOV y Equipar pistola)
local AimMod = CombatTab:Module({
	Title = "Silent Aim & FOV",
	Description = "Redirección de disparos y control de FOV",
	Icon = "target",
	Flag = "CombatSilent",
	Callback = function(enabled)
		State.SilentAim = enabled
		if not enabled and not State.SilentAimFOV and not State.AutoShoot and not State.AutoShootAgresivo and not State.ShotTrigger then
			getgenv().NexvyrTargetPart = nil
		end
	end
})

AimMod:Toggle({
	Title = "Silent Aim (Con FOV)",
	Flag = "SilentAimFOV",
	Default = false,
	Callback = function(v)
		State.SilentAimFOV = v
		if not v and not State.SilentAim and not State.AutoShoot and not State.AutoShootAgresivo and not State.ShotTrigger then
			getgenv().NexvyrTargetPart = nil
		end
	end
})

AimMod:Dropdown({
	Title = "Parte Silent Aim",
	Options = { "Cabeza", "Torso", "Cuerpo Completo" },
	Default = "Cabeza",
	Flag = "SilentAimPart",
	Callback = function(v) State.SilentAimTarget = v end
})

AimMod:Toggle({
	Title = "Mostrar Círculo FOV",
	Flag = "ShowFOV",
	Default = false,
	Callback = function(v) State.ShowFOV = v end
})

AimMod:Slider({
	Title = "Tamaño del FOV",
	Min = 10,
	Max = 800,
	Default = 120,
	Flag = "FOVSize",
	Callback = function(v) State.FOVRadius = v end
})

AimMod:Toggle({
	Title = "Equipar pistola",
	Flag = "EquipGun",
	Default = false,
	Callback = function(v) State.EquipGun = v end
})

-- Visuales y Gráficos
local EspMod = VisualsTab:Module({
	Title = "ESP Jugadores",
	Description = "Resaltado, líneas, cajas y tonos visuales",
	Icon = "eye",
	Flag = "ESPMain",
	Callback = function(v)
		State.ESP = v
		if not v then
			for _, p in ipairs(Players:GetPlayers()) do cleanESP(p) end
		end
	end
})

EspMod:Toggle({
	Title = "Líneas suaves",
	Flag = "ESPLines",
	Default = false,
	Callback = function(v)
		State.ESPLines = v
		if not v then for _, p in ipairs(Players:GetPlayers()) do if uiLines[p] then uiLines[p].Visible = false end end end
	end
})

EspMod:Toggle({
	Title = "Cajas limpias",
	Flag = "ESPBoxes",
	Default = false,
	Callback = function(v)
		State.ESPBoxes = v
		if not v then for _, p in ipairs(Players:GetPlayers()) do if uiBoxes[p] then uiBoxes[p].Visible = false end end end
	end
})

EspMod:Toggle({
	Title = "Contorno sutil",
	Flag = "ESPGlow",
	Default = true,
	Callback = function(v) State.ESPGlow = v end
})

EspMod:Dropdown({
	Title = "Tono Visual",
	Options = { "Suave", "Rosa", "Rojo", "Arcoiris" },
	Default = "Suave",
	Flag = "VisualColor",
	Callback = function(v)
		State.VisualColor = v
		visualCurrentColor = getVisualColor()
	end
})

local GrafMod = VisualsTab:Module({
	Title = "Estilo Gráfico",
	Description = "Activa o desactiva Gráfico Beta",
	Icon = "sun",
	Flag = "GraphicMode",
	Callback = function(v)
		if v then
			applyUltra2Graphics()
		else
			restoreOriginalGraphics()
		end
	end
})

GrafMod:Toggle({
	Title = "Iluminación Interior",
	Flag = "IndoorLight",
	Default = false,
	Callback = function(v)
		State.IndoorLight = v
		realisticLightEnabled = v
		if v and not ultra2Enabled then
			applyUltra2Graphics()
		else
			syncIndoorRealisticLight()
		end
	end
})

-- Movimiento (Fly + Speed)
local FlyMod = MoveTab:Module({
	Title = "Fly",
	Description = "Vuelo libre con panel táctil y teclado",
	Icon = "wind",
	Flag = "FlyToggle",
	Callback = function(v)
		if v then flyStart() else flyStop() end
	end
})

FlyMod:Slider({
	Title = "Velocidad de vuelo",
	Min = 10,
	Max = 300,
	Default = 55,
	Flag = "FlySpeed",
	Callback = function(v) State.FlySpeed = v end
})

local SpeedMod = MoveTab:Module({
	Title = "Speed",
	Description = "Movimiento extra por CFrame con variación",
	Icon = "gauge",
	Flag = "SpeedToggle",
	Callback = function(v)
		State.Speed = v
		if not v then speedRestaurar() end
	end
})

SpeedMod:Slider({
	Title = "Velocidad",
	Min = 16,
	Max = 60,
	Default = 26,
	Flag = "SpeedValue",
	Callback = function(v) State.SpeedValue = v end
})

SpeedMod:Toggle({
	Title = "Variación aleatoria",
	Flag = "SpeedRandom",
	Default = true,
	Callback = function(v)
		State.SpeedRandom = v
		speedVarActual = 0
	end
})

-- Kill All + Hitbox (con Auto Shoot y Shot Trigger)
local KillMod = KillTab:Module({
	Title = "Kill All",
	Description = "Ataque automático a enemigos en partida",
	Icon = "swords",
	Flag = "KillAllToggle",
	Callback = function(v)
		State.KillAll = v
		if v then KillAllInstance:Start() else KillAllInstance:Stop() end
	end
})

KillMod:Slider({ Title = "Radio de Activación", Min = 2, Max = 10, Default = 5, Flag = "KillRadius", Callback = function(v) State.KillRadius = v end })
KillMod:Slider({ Title = "Distancia máxima", Min = 50, Max = 2000, Default = 400, Flag = "KillMaxDist", Callback = function(v) State.KillMaxDist = v end })
KillMod:Slider({ Title = "Velocidad recorrido", Min = 15, Max = 80, Default = 30, Flag = "KillMoveSpeed", Callback = function(v) State.KillMoveSpeed = v end })
KillMod:Toggle({ Title = "Priorizar mira", Flag = "KillCrosshair", Default = false, Callback = function(v) State.KillCrosshair = v end })
KillMod:Toggle({ Title = "Solo con cuchillo", Flag = "KillOnlyKnife", Default = true, Callback = function(v) State.KillOnlyKnife = v end })
KillMod:Toggle({ Title = "Modo instantáneo", Flag = "KillInstant", Default = false, Callback = function(v) State.KillInstant = v end })

local HitboxMod = KillTab:Module({
	Title = "Hitbox",
	Description = "Ajustes de hitbox, Auto Shoot y Shot Trigger",
	Icon = "box",
	Flag = "HitboxToggle",
	Callback = function(v)
		State.Hitbox = v
		if not v and not State.HitboxBig and not State.ShotTrigger then limpiarHitboxes() end
	end
})

HitboxMod:Toggle({
	Title = "Shot Trigger",
	Flag = "ShotTrigger",
	Default = false,
	Callback = function(v)
		State.ShotTrigger = v
		if v then
			if savedHitboxSizeBeforeTrigger == nil then
				savedHitboxSizeBeforeTrigger = State.HitboxSize
			end
			State.HitboxSize = 25
		else
			if savedHitboxSizeBeforeTrigger ~= nil then
				State.HitboxSize = savedHitboxSizeBeforeTrigger
				savedHitboxSizeBeforeTrigger = nil
			end
			if not State.Hitbox and not State.HitboxBig then
				limpiarHitboxes()
			end
			if not hasAnyOtherAimSystemActive() then
				getgenv().NexvyrTargetPart = nil
			end
		end
	end
})

HitboxMod:Toggle({
	Title = "Auto Shoot",
	Flag = "AutoShootHitbox",
	Default = false,
	Callback = function(v)
		State.AutoShoot = v
		if not v and not State.AutoShootAgresivo and not State.SilentAim and not State.SilentAimFOV and not State.ShotTrigger then
			getgenv().NexvyrTargetPart = nil
		end
	end
})

HitboxMod:Toggle({
	Title = "Auto Shoot (Agresivo)",
	Flag = "AutoShootAgrHitbox",
	Default = false,
	Callback = function(v)
		State.AutoShootAgresivo = v
		if not v and not State.AutoShoot and not State.SilentAim and not State.SilentAimFOV and not State.ShotTrigger then
			getgenv().NexvyrTargetPart = nil
		end
	end
})

HitboxMod:Dropdown({
	Title = "Target Auto Shoot",
	Options = { "Cabeza", "Torso", "Cuerpo Completo" },
	Default = "Cabeza",
	Flag = "TargetAutoShootHitbox",
	Callback = function(v) State.AutoShootTarget = v end
})

HitboxMod:Toggle({ Title = "Caja invisible", Flag = "HitboxInv", Default = false, Callback = function(v) State.HitboxInvisible = v end })
HitboxMod:Slider({ Title = "Tamaño de la caja", Min = 2, Max = 30, Default = 4.5, Flag = "HitboxSize", Callback = function(v)
	State.HitboxSize = v
	if not State.ShotTrigger then
		savedHitboxSizeBeforeTrigger = v
	end
end })
HitboxMod:Dropdown({
	Title = "Nombre del hitbox",
	Options = { "Cuerpo", "Head", "UpperTorso", "HumanoidRootPart" },
	Default = "Cuerpo",
	Flag = "HitboxName",
	Callback = function(v) State.HitboxName = v end
})
HitboxMod:Toggle({
	Title = "Hitbox Gigante",
	Flag = "HitboxBig",
	Default = false,
	Callback = function(v)
		State.HitboxBig = v
		if not v and not State.Hitbox and not State.ShotTrigger then limpiarHitboxes() end
	end
})
HitboxMod:Toggle({ Title = "Caja gigante invisible", Flag = "HitboxBigInv", Default = false, Callback = function(v) State.HitboxBigInvisible = v end })
HitboxMod:Slider({ Title = "Tamaño gigante", Min = 4, Max = 30, Default = 9, Flag = "HitboxBigSize", Callback = function(v) State.HitboxBigSize = v end })

-- AutoFarm y Racha
local FarmMod = FarmTab:Module({
	Title = "AutoFarm & Racha",
	Description = "Evento y plataformas Main/Alt",
	Icon = "repeat",
	Flag = "FarmEvento",
	Callback = function(v) State.AutoEventFarm = v end
})

FarmMod:Toggle({
	Title = "Auto Teleport (Main)",
	Flag = "TPMain",
	Default = false,
	Callback = function(v)
		State.AutoTPMain = v
		if v then
			State.AutoTPAlt = false
			AutoTeleportMainAltInstance.ActiveRole = "Main"
			AutoTeleportMainAltInstance:Stop()
			AutoTeleportMainAltInstance:Start()
		elseif AutoTeleportMainAltInstance.ActiveRole == "Main" then
			AutoTeleportMainAltInstance.ActiveRole = nil
			AutoTeleportMainAltInstance:Stop()
		end
	end
})

FarmMod:Toggle({
	Title = "Auto Teleport (Alt)",
	Flag = "TPAlt",
	Default = false,
	Callback = function(v)
		State.AutoTPAlt = v
		if v then
			State.AutoTPMain = false
			AutoTeleportMainAltInstance.ActiveRole = "Alt"
			AutoTeleportMainAltInstance:Stop()
			AutoTeleportMainAltInstance:Start()
		elseif AutoTeleportMainAltInstance.ActiveRole == "Alt" then
			AutoTeleportMainAltInstance.ActiveRole = nil
			AutoTeleportMainAltInstance:Stop()
		end
	end
})

FarmMod:Dropdown({
	Title = "Tipo de Duelo",
	Options = { "1v1", "2v2", "3v3", "4v4" },
	Default = "1v1",
	Flag = "DuelType",
	Callback = function(v)
		State.DuelType = v
		AutoTeleportMainAltInstance.DuelType = v
		AutoTeleportMainAltInstance:Kick()
	end
})

FarmMod:Dropdown({
	Title = "Fila de Plataformas",
	Options = { "Right Platforms", "Left Platforms" },
	Default = "Right Platforms",
	Flag = "PlatformRow",
	Callback = function(v)
		State.PlatformRow = v
		AutoTeleportMainAltInstance.PlatformRow = v
		AutoTeleportMainAltInstance:Kick()
	end
})

-- Animaciones
local animNames = { "Ninguno" }
for name in pairs(animationData) do
	table.insert(animNames, name)
end
table.sort(animNames)

local AnimMod = AnimTab:Module({
	Title = "Paquetes de Animación",
	Description = "Aplica paquetes completos o restaura por defecto",
	Icon = "sparkles",
	Flag = "AnimPackMod",
	Callback = function(enabled)
		if enabled and State.SelectedAnimPack ~= "Ninguno" then
			activeAnimSet = animationData[State.SelectedAnimPack]
			applyCustomAnims(activeAnimSet)
		elseif not enabled then
			activeAnimSet = nil
			applyCustomAnims(originalAnimSet or {
				Idle = 507766666, Idle2 = 507766951, Walk = 507777826,
				Run = 507767714, Jump = 507765000, Climb = 507765644,
				Fall = 507767968, Swim = 507784897, SwimIdle = 507785072
			})
		end
	end
})

AnimMod:Dropdown({
	Title = "Paquete completo",
	Options = animNames,
	Default = "Ninguno",
	Flag = "SelectedAnimPack",
	Callback = function(v)
		State.SelectedAnimPack = v
		if v ~= "Ninguno" then
			activeAnimSet = animationData[v]
			applyCustomAnims(activeAnimSet)
		end
	end
})

local MixMod = AnimTab:Module({
	Title = "Mezclador por Parte",
	Description = "Combina animaciones distintas para cada estado",
	Icon = "sliders",
	Flag = "AnimMixerMod",
	Callback = function(enabled)
		if enabled then
			local mixed = {}
			if State.MixIdle ~= "Ninguno" then
				mixed.Idle = animationData[State.MixIdle].Idle
				mixed.Idle2 = animationData[State.MixIdle].Idle2
			end
			for _, partKey in ipairs({ "Walk", "Run", "Jump", "Fall", "Climb" }) do
				local chosen = State["Mix" .. partKey]
				if chosen and chosen ~= "Ninguno" then
					mixed[partKey] = animationData[chosen][partKey]
				end
			end
			if next(mixed) then
				activeAnimSet = mixed
				applyCustomAnims(activeAnimSet)
			end
		end
	end
})

MixMod:Dropdown({ Title = "Reposo (Idle)", Options = animNames, Default = "Ninguno", Flag = "MixIdle", Callback = function(v) State.MixIdle = v end })
MixMod:Dropdown({ Title = "Caminar (Walk)", Options = animNames, Default = "Ninguno", Flag = "MixWalk", Callback = function(v) State.MixWalk = v end })
MixMod:Dropdown({ Title = "Correr (Run)", Options = animNames, Default = "Ninguno", Flag = "MixRun", Callback = function(v) State.MixRun = v end })
MixMod:Dropdown({ Title = "Saltar (Jump)", Options = animNames, Default = "Ninguno", Flag = "MixJump", Callback = function(v) State.MixJump = v end })
MixMod:Dropdown({ Title = "Caer (Fall)", Options = animNames, Default = "Ninguno", Flag = "MixFall", Callback = function(v) State.MixFall = v end })
MixMod:Dropdown({ Title = "Escalar (Climb)", Options = animNames, Default = "Ninguno", Flag = "MixClimb", Callback = function(v) State.MixClimb = v end })

-- Atajos extra (K para KillAll, F para Fly)
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.K then
		State.KillAll = not State.KillAll
		if State.KillAll then KillAllInstance:Start() else KillAllInstance:Stop() end
	elseif input.KeyCode == Enum.KeyCode.F then
		if flyEnabled then flyStop() else flyStart() end
	end
end)

OasisUI:Notify({
	Title = "Alexander",
	Content = "Listo. Shot Trigger corregido y conectado. RightShift para abrir/cerrar.",
	Type = "Success",
	Duration = 4
})
