-- ===== A L E X =====
Players = game:GetService("Players")
RunService = game:GetService("RunService")
UserInputService = game:GetService("UserInputService")
ReplicatedStorage = game:GetService("ReplicatedStorage")
TweenService = game:GetService("TweenService")
MarketplaceService = game:GetService("MarketplaceService")
HttpService = game:GetService("HttpService")
workspace = game:GetService("Workspace")
TeleportService = game:GetService("TeleportService")
SoundService = game:GetService("SoundService")
Lighting = game:GetService("Lighting")
MaterialService = game:GetService("MaterialService")
VirtualUser = game:GetService("VirtualUser")

player = Players.LocalPlayer
while not player do task.wait() player = Players.LocalPlayer end

camera = workspace.CurrentCamera
mouse = player:GetMouse()

fovVisiblePreference = false
fovRadius = 120
autoShootEnabled = false
autoShootAgresivoEnabled = false
autoShootTargetPart = "Cabeza"
silentAimManualEnabled = false
silentAimFovEnabled = false
silentAimTargetPart = "Cabeza"
teamCheckEnabled = true
espEnabled = false
espLinesEnabled = false
espBoxesEnabled = false
visualColorMode = "Suave"
visualCurrentColor = Color3.fromRGB(165, 180, 245)
espSettings = { Glow = true }
KillAllEnabled = false
hitboxEnabled = false
hitboxInvisible = false
hitboxSize = 4.5
hitboxNombre = "Cuerpo"
hitboxColor = Color3.fromRGB(255, 0, 0)
hitboxBigEnabled = false
hitboxBigInvisible = false
hitboxBigSize = 9
hitboxBigColor = Color3.fromRGB(0, 255, 255)
speedEnabled = false
speedValue = 26
speedVariacion = true
speedVarActual = 0
speedVarTimer = 0

animacionActualActiva = nil
misAnimacionesOriginales = nil
UIElements = {}
NotificationsEnabled = false

Keybinds = { ToggleUI = "RightControl", ToggleKillAll = "K", ToggleFly = "F" }

-- ================= GRÁFICO BETA MEJORADO (SIN QUEMAR EN BLANCO) =================
GRAPHIC_KEY = "alexander50"
graficoKeyUnlocked = false
ultra2Enabled = false
realisticLightEnabled = false
currentWindSpeed = 20
currentWindDir = Vector3.new(0.8, 0.12, -0.58).Unit

if _G.DuelosU2_MapConn then
	_G.DuelosU2_MapConn:Disconnect()
	_G.DuelosU2_MapConn = nil
end
if _G.DuelosU2_LoopConn then
	_G.DuelosU2_LoopConn:Disconnect()
	_G.DuelosU2_LoopConn = nil
end
for _, child in ipairs(workspace:GetChildren()) do
	if string.find(child.Name, "DuelosU2_") then
		child:Destroy()
	end
end

OriginalLighting = {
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

DisabledEffects = {}
HiddenAtmospheres = {}
CharacterConnections = {}
CharDescendantConnections = {}
ToolConnections = {}
ModifiedParts = {}
WeaponLights = {}
WeaponPulseData = {}
WeaponEffects = {}

GRAPHIC_CONFIG = {
	clockTime = 16.6,
	latitude = 26,
	brightness = 1.65,
	exposure = -0.05,
	softness = 0.22,
	ambient = Color3.fromRGB(78, 84, 108),
	outdoorAmbient = Color3.fromRGB(110, 118, 148),
	shiftTop = Color3.fromRGB(245, 212, 182),
	shiftBottom = Color3.fromRGB(76, 86, 124),
	ccBrightness = -0.02,
	ccContrast = 0.14,
	ccSaturation = 0.10,
	ccTint = Color3.fromRGB(246, 248, 255),
	bloomIntensity = 0.22,
	bloomSize = 20,
	bloomThreshold = 1.05,
	sunIntensity = 0.16,
	sunSpread = 0.65,
	atmDensity = 0.14,
	atmOffset = 0.08,
	atmColor = Color3.fromRGB(190, 202, 232),
	atmDecay = Color3.fromRGB(98, 110, 152),
	atmGlare = 0.12,
	atmHaze = 0.45,
	dofFar = 0.08,
	dofNear = 0.0,
	dofFocus = 48,
	dofRadius = 56,
	cloudCover = 0.52,
	cloudDensity = 0.62,
	cloudColor = Color3.fromRGB(232, 236, 246),
	waterColor = Color3.fromRGB(36, 108, 176),
	charMetalRef = 0.36,
	charFabricRef = 0.05,
	charSkinPlasticRef = 0.04,
	charGlassRef = 0.32,
	weaponMetalRef = 0.48,
	weaponGlassRef = 0.42,
	weaponSurfaceRef = 0.12,
	weaponLightBrightness = 1.6,
	weaponLightRange = 11,
	mapMetalRef = 0.28,
	mapGlassRef = 0.28,
	mapSurfaceRef = 0.02,
	indoorAmbient = Color3.fromRGB(96, 102, 128),
	indoorOutdoorAmbient = Color3.fromRGB(122, 130, 160),
	indoorBrightness = 1.75,
	indoorExposure = 0.0,
	windSpeed = 20,
	windDir = Vector3.new(0.8, 0.12, -0.58).Unit,
	breezeRate = 26,
	breezeColor = Color3.fromRGB(218, 228, 245),
}

breezeAnchor = Instance.new("Part")
breezeAnchor.Name = "DuelosU2_BreezeAnchor"
breezeAnchor.Anchored = true
breezeAnchor.CanCollide = false
breezeAnchor.CanQuery = false
breezeAnchor.CanTouch = false
breezeAnchor.Transparency = 1
breezeAnchor.Size = Vector3.new(1, 1, 1)
breezeAnchor.Parent = workspace

breezeEmitter = Instance.new("ParticleEmitter")
breezeEmitter.Name = "DuelosU2_BreezeEmitter"
breezeEmitter.Enabled = false
breezeEmitter.LightEmission = 0.1
breezeEmitter.LightInfluence = 0.85
breezeEmitter.Lifetime = NumberRange.new(2.0, 3.2)
breezeEmitter.Rate = 0
breezeEmitter.Rotation = NumberRange.new(0, 360)
breezeEmitter.RotSpeed = NumberRange.new(-42, 42)
breezeEmitter.Speed = NumberRange.new(12, 22)
breezeEmitter.SpreadAngle = Vector2.new(26, 14)
breezeEmitter.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.04),
	NumberSequenceKeypoint.new(0.5, 0.08),
	NumberSequenceKeypoint.new(1, 0.02),
})
breezeEmitter.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.25, 0.72),
	NumberSequenceKeypoint.new(0.75, 0.76),
	NumberSequenceKeypoint.new(1, 1),
})
breezeEmitter.Parent = breezeAnchor

indoorFillAnchor = Instance.new("Part")
indoorFillAnchor.Name = "DuelosU2_IndoorFillAnchor"
indoorFillAnchor.Anchored = true
indoorFillAnchor.CanCollide = false
indoorFillAnchor.CanQuery = false
indoorFillAnchor.CanTouch = false
indoorFillAnchor.Transparency = 1
indoorFillAnchor.Size = Vector3.new(1, 1, 1)
indoorFillAnchor.Parent = workspace

indoorFillLight = Instance.new("PointLight")
indoorFillLight.Name = "DuelosU2_IndoorFillLight"
indoorFillLight.Enabled = false
indoorFillLight.Shadows = false
indoorFillLight.Color = Color3.fromRGB(224, 232, 248)
indoorFillLight.Brightness = 0.75
indoorFillLight.Range = 24
indoorFillLight.Parent = indoorFillAnchor

function configureBreeze(active)
	if not active then
		breezeEmitter.Enabled = false
		breezeEmitter.Rate = 0
		return
	end
	currentWindSpeed = GRAPHIC_CONFIG.windSpeed
	currentWindDir = GRAPHIC_CONFIG.windDir
	breezeEmitter.Color = ColorSequence.new(GRAPHIC_CONFIG.breezeColor)
	breezeEmitter.Speed = NumberRange.new(currentWindSpeed * 0.65, currentWindSpeed * 1.15)
	breezeEmitter.Rate = GRAPHIC_CONFIG.breezeRate
	breezeEmitter.Enabled = true
end

function configureEngine()
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	pcall(function() Lighting.LightingStyle = Enum.LightingStyle.Realistic end)
	pcall(function() MaterialService.Use2022Materials = true end)
end

function isNeutralColor(c)
	local _, s, v = c:ToHSV()
	return s < 0.14 or (v > 0.95 and s < 0.18) or v < 0.08
end

function detectTrueWeaponColor(container)
	if not container then return Color3.fromRGB(95, 210, 255) end
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("Light") and d.Name ~= "DuelosU2_WeaponLight" then
			if not isNeutralColor(d.Color) then
				local h, s, v = d.Color:ToHSV()
				return Color3.fromHSV(h, math.clamp(s, 0.55, 1.0), math.clamp(v, 0.78, 1.0))
			end
		end
	end
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
			if d.Name ~= "DuelosU2_WeaponAura" and d.Name ~= "DuelosU2_WeaponSpark" then
				local c = d.Color.Keypoints[1] and d.Color.Keypoints[1].Value
				if c and not isNeutralColor(c) then
					local h, s, v = c:ToHSV()
					return Color3.fromHSV(h, math.clamp(s, 0.55, 1.0), math.clamp(v, 0.78, 1.0))
				end
			end
		end
	end
	local bestColor = nil
	local bestScore = -1
	for _, d in ipairs(container:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 0.95 then
			local c = d.Color
			local _, s, v = c:ToHSV()
			if s >= 0.14 and v >= 0.12 then
				local neonBonus = (d.Material == Enum.Material.Neon) and 0.9 or 0
				local meshBonus = (d:IsA("MeshPart") or d:FindFirstChildOfClass("SpecialMesh")) and 0.3 or 0
				local score = (s * 1.6) + (v * 0.35) + neonBonus + meshBonus
				if score > bestScore then
					bestScore = score
					bestColor = c
				end
			end
		end
	end
	if bestColor then
		local h, s, v = bestColor:ToHSV()
		return Color3.fromHSV(h, math.clamp(s, 0.55, 1.0), math.clamp(v, 0.78, 1.0))
	end
	return Color3.fromRGB(95, 210, 255)
end

function isWeaponLikeName(name)
	local lower = string.lower(name or "")
	local keys = {
		"gun", "pistol", "revolver", "rifle", "shotgun", "sniper", "smg",
		"sword", "blade", "knife", "dagger", "axe", "hammer", "bow", "wand",
		"weapon", "weap", "duel", "sheriff", "deagle", "ak", "m4", "galaxy", "void"
	}
	for _, k in ipairs(keys) do
		if string.find(lower, k, 1, true) then return true end
	end
	return false
end

function enhanceWeaponEffectsOnly(weaponObj)
	if not weaponObj then return end
	if not WeaponEffects[weaponObj] then
		WeaponEffects[weaponObj] = {}
	end
	for _, desc in ipairs(weaponObj:GetDescendants()) do
		if desc:IsA("ParticleEmitter") and desc.Name ~= "DuelosU2_WeaponAura" and desc.Name ~= "DuelosU2_WeaponSpark" then
			if not WeaponEffects[weaponObj][desc] then
				WeaponEffects[weaponObj][desc] = {
					LightEmission = desc.LightEmission,
					Rate = desc.Rate
				}
			end
			pcall(function()
				desc.LightEmission = 0.65
				if desc.Rate > 0 then
					desc.Rate = math.min(desc.Rate * 1.35, 80)
				end
			end)
		elseif desc:IsA("Trail") or desc:IsA("Beam") then
			if not WeaponEffects[weaponObj][desc] then
				WeaponEffects[weaponObj][desc] = {
					LightEmission = desc.LightEmission,
					WidthScale = desc.WidthScale
				}
			end
			pcall(function()
				desc.LightEmission = 0.65
				if desc:IsA("Trail") then
					desc.WidthScale = NumberSequence.new(1.25)
				end
			end)
		end
	end
end

function applyWeaponLife(weaponObj)
	if not weaponObj or not ultra2Enabled then return end
	if not (weaponObj:IsA("Tool") or weaponObj:IsA("Model")) then return end
	local effectCol = detectTrueWeaponColor(weaponObj)
	local anchor = weaponObj:FindFirstChild("Handle") or (weaponObj:IsA("Model") and weaponObj.PrimaryPart)
	if not anchor then
		for _, d in ipairs(weaponObj:GetDescendants()) do
			if d:IsA("BasePart") and d.Transparency < 0.95 then
				anchor = d
				break
			end
		end
	end

	for _, desc in ipairs(weaponObj:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Transparency < 0.98 then
			if not ModifiedParts[desc] then
				ModifiedParts[desc] = { CastShadow = desc.CastShadow, Reflectance = desc.Reflectance }
			end
			desc.CastShadow = true
			local mat = desc.Material
			if mat == Enum.Material.Metal or mat == Enum.Material.CorrodedMetal or mat == Enum.Material.DiamondPlate then
				desc.Reflectance = math.max(desc.Reflectance, GRAPHIC_CONFIG.weaponMetalRef)
			elseif mat == Enum.Material.Glass then
				desc.Reflectance = math.max(desc.Reflectance, GRAPHIC_CONFIG.weaponGlassRef)
			elseif mat == Enum.Material.Neon then
				desc.Reflectance = math.max(desc.Reflectance, 0.15)
			else
				desc.Reflectance = math.max(desc.Reflectance, GRAPHIC_CONFIG.weaponSurfaceRef)
			end
		end
	end

	enhanceWeaponEffectsOnly(weaponObj)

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
		light.Color = effectCol
		light.Brightness = GRAPHIC_CONFIG.weaponLightBrightness
		light.Range = GRAPHIC_CONFIG.weaponLightRange
		WeaponLights[weaponObj] = light
		WeaponPulseData[weaponObj] = {
			light = light,
			base = GRAPHIC_CONFIG.weaponLightBrightness,
			phase = (tick() % 6.28),
		}

		local aura = anchor:FindFirstChild("DuelosU2_WeaponAura")
		if not aura then
			aura = Instance.new("ParticleEmitter")
			aura.Name = "DuelosU2_WeaponAura"
			aura.LightEmission = 0.65
			aura.LightInfluence = 0.35
			aura.Lifetime = NumberRange.new(0.28, 0.52)
			aura.Rate = 24
			aura.Speed = NumberRange.new(1.5, 3.5)
			aura.SpreadAngle = Vector2.new(180, 180)
			aura.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.22),
				NumberSequenceKeypoint.new(0.5, 0.12),
				NumberSequenceKeypoint.new(1, 0),
			})
			aura.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(0.7, 0.55),
				NumberSequenceKeypoint.new(1, 1),
			})
			aura.Parent = anchor
		end
		aura.Color = ColorSequence.new(effectCol)
		aura.Enabled = true

		local spark = anchor:FindFirstChild("DuelosU2_WeaponSpark")
		if not spark then
			spark = Instance.new("ParticleEmitter")
			spark.Name = "DuelosU2_WeaponSpark"
			spark.LightEmission = 0.7
			spark.LightInfluence = 0.3
			spark.Lifetime = NumberRange.new(0.18, 0.35)
			spark.Rate = 16
			spark.Speed = NumberRange.new(2.5, 5.5)
			spark.SpreadAngle = Vector2.new(180, 180)
			spark.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.1),
				NumberSequenceKeypoint.new(1, 0),
			})
			spark.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(1, 1),
			})
			spark.Parent = anchor
		end
		spark.Color = ColorSequence.new(Color3.new(1, 1, 1), effectCol)
		spark.Enabled = true
	end

	if not ToolConnections[weaponObj] then
		ToolConnections[weaponObj] = weaponObj.DescendantAdded:Connect(function(desc)
			if ultra2Enabled and (desc:IsA("BasePart") or desc:IsA("MeshPart") or desc:IsA("SpecialMesh") or desc:IsA("ParticleEmitter") or desc:IsA("Trail")) then
				applyWeaponLife(weaponObj)
			end
		end)
	end
end

function tunePart(part, category)
	if not part or not part:IsA("BasePart") then return end
	if part == breezeAnchor or part == indoorFillAnchor or part.Transparency >= 0.98 then return end
	if not ModifiedParts[part] then
		ModifiedParts[part] = { CastShadow = part.CastShadow, Reflectance = part.Reflectance }
	end
	part.CastShadow = true
	local mat = part.Material
	if category == "character" then
		if mat == Enum.Material.Metal or mat == Enum.Material.CorrodedMetal or mat == Enum.Material.DiamondPlate then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.charMetalRef)
		elseif mat == Enum.Material.Glass then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.charGlassRef)
		elseif mat == Enum.Material.Fabric or mat == Enum.Material.Leather then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.charFabricRef)
		else
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.charSkinPlasticRef)
		end
	elseif category == "weapon" then
		if mat == Enum.Material.Metal or mat == Enum.Material.CorrodedMetal or mat == Enum.Material.DiamondPlate then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.weaponMetalRef)
		elseif mat == Enum.Material.Glass then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.weaponGlassRef)
		elseif mat ~= Enum.Material.Neon then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.weaponSurfaceRef)
		end
	else
		if mat == Enum.Material.Metal or mat == Enum.Material.CorrodedMetal or mat == Enum.Material.DiamondPlate then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.mapMetalRef)
		elseif mat == Enum.Material.Glass then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.mapGlassRef)
		elseif mat == Enum.Material.Wood or mat == Enum.Material.WoodPlanks or mat == Enum.Material.Cobblestone or mat == Enum.Material.Brick or mat == Enum.Material.Slate or mat == Enum.Material.Concrete or mat == Enum.Material.Sandstone or mat == Enum.Material.Rock or mat == Enum.Material.Marble or mat == Enum.Material.Granite then
			part.Reflectance = math.max(part.Reflectance, GRAPHIC_CONFIG.mapSurfaceRef)
		end
	end
end

function tuneCharacter(character)
	if not character or not ultra2Enabled then return end
	if CharDescendantConnections[character] then
		CharDescendantConnections[character]:Disconnect()
		CharDescendantConnections[character] = nil
	end
	for _, desc in ipairs(character:GetDescendants()) do
		if desc:IsA("BasePart") then
			tunePart(desc, "character")
		elseif desc:IsA("Tool") or (desc:IsA("Model") and isWeaponLikeName(desc.Name)) then
			applyWeaponLife(desc)
		end
	end
	CharDescendantConnections[character] = character.DescendantAdded:Connect(function(desc)
		if not ultra2Enabled then return end
		if desc:IsA("BasePart") then
			tunePart(desc, "character")
		elseif desc:IsA("Tool") or (desc:IsA("Model") and isWeaponLikeName(desc.Name)) then
			applyWeaponLife(desc)
		end
	end)
end

function scanPlayerTools(plr)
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

function tuneEverything()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			local model = obj:FindFirstAncestorOfClass("Model")
			local isChar = model and Players:GetPlayerFromCharacter(model) ~= nil
			local isTool = obj:FindFirstAncestorOfClass("Tool") ~= nil
			if not isChar then tunePart(obj, isTool and "weapon" or "map") end
		elseif obj:IsA("Tool") or (obj:IsA("Model") and isWeaponLikeName(obj.Name)) then
			applyWeaponLife(obj)
		end
	end
	local cam = workspace.CurrentCamera
	if cam then
		for _, desc in ipairs(cam:GetDescendants()) do
			if desc:IsA("Model") and isWeaponLikeName(desc.Name) then applyWeaponLife(desc) end
		end
	end
	if not _G.DuelosU2_MapConn then
		_G.DuelosU2_MapConn = workspace.DescendantAdded:Connect(function(desc)
			if not ultra2Enabled then return end
			if desc:IsA("BasePart") then
				local model = desc:FindFirstAncestorOfClass("Model")
				local isChar = model and Players:GetPlayerFromCharacter(model) ~= nil
				local isTool = desc:FindFirstAncestorOfClass("Tool") ~= nil
				if not isChar then tunePart(desc, isTool and "weapon" or "map") end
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

function restoreAllParts()
	for char, conn in pairs(CharDescendantConnections) do
		if conn then conn:Disconnect() end
		CharDescendantConnections[char] = nil
	end
	for part, oldData in pairs(ModifiedParts) do
		if part and part.Parent then
			pcall(function()
				part.CastShadow = oldData.CastShadow
				part.Reflectance = oldData.Reflectance
			end)
		end
	end
	table.clear(ModifiedParts)
	for wObj, effMap in pairs(WeaponEffects) do
		if wObj and wObj.Parent then
			for eff, oldEff in pairs(effMap) do
				if eff and eff.Parent then
					pcall(function()
						if oldEff.LightEmission ~= nil then eff.LightEmission = oldEff.LightEmission end
						if oldEff.Rate ~= nil then eff.Rate = oldEff.Rate end
						if oldEff.WidthScale ~= nil and eff:IsA("Trail") then eff.WidthScale = oldEff.WidthScale end
					end)
				end
			end
		end
	end
	table.clear(WeaponEffects)
	for _, wLight in pairs(WeaponLights) do
		if wLight and wLight.Parent then wLight:Destroy() end
	end
	table.clear(WeaponLights)
	table.clear(WeaponPulseData)
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "DuelosU2_WeaponAura" or obj.Name == "DuelosU2_WeaponSpark" then
			pcall(function() obj:Destroy() end)
		end
	end
	for _, conn in pairs(ToolConnections) do
		if conn then conn:Disconnect() end
	end
	table.clear(ToolConnections)
	if _G.DuelosU2_MapConn then
		_G.DuelosU2_MapConn:Disconnect()
		_G.DuelosU2_MapConn = nil
	end
end

function hookPlayerGraphic(plr)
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

function syncIndoorRealisticLight()
	if not ultra2Enabled then
		indoorFillLight.Enabled = false
		return
	end
	if realisticLightEnabled then
		Lighting.Ambient = GRAPHIC_CONFIG.indoorAmbient
		Lighting.OutdoorAmbient = GRAPHIC_CONFIG.indoorOutdoorAmbient
		Lighting.Brightness = GRAPHIC_CONFIG.indoorBrightness
		Lighting.ExposureCompensation = GRAPHIC_CONFIG.indoorExposure
		indoorFillLight.Enabled = true
	else
		Lighting.Ambient = GRAPHIC_CONFIG.ambient
		Lighting.OutdoorAmbient = GRAPHIC_CONFIG.outdoorAmbient
		Lighting.Brightness = GRAPHIC_CONFIG.brightness
		Lighting.ExposureCompensation = GRAPHIC_CONFIG.exposure
		indoorFillLight.Enabled = false
	end
end

function restoreOriginalGraphics()
	ultra2Enabled = false
	realisticLightEnabled = false
	configureBreeze(false)
	indoorFillLight.Enabled = false
	for _, child in ipairs(Lighting:GetChildren()) do
		if string.find(child.Name, "DuelosU2_") then child:Destroy() end
	end
	for _, eff in ipairs(DisabledEffects) do
		if eff and eff.Parent then eff.Enabled = true end
	end
	table.clear(DisabledEffects)
	for atm, density in pairs(HiddenAtmospheres) do
		if atm and atm.Parent then atm.Density = density end
	end
	table.clear(HiddenAtmospheres)
	for prop, val in pairs(OriginalLighting) do
		pcall(function() Lighting[prop] = val end)
	end
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		local clouds = terrain:FindFirstChild("DuelosU2_Clouds")
		if clouds then clouds:Destroy() end
	end
	restoreAllParts()
end

function applyUltra2Graphics()
	ultra2Enabled = true
	local p = GRAPHIC_CONFIG
	pcall(configureEngine)
	for _, child in ipairs(Lighting:GetChildren()) do
		if not string.find(child.Name, "DuelosU2_") then
			if child:IsA("PostEffect") and child.Enabled then
				child.Enabled = false
				table.insert(DisabledEffects, child)
			elseif child:IsA("Atmosphere") and HiddenAtmospheres[child] == nil then
				HiddenAtmospheres[child] = child.Density
				pcall(function() child.Density = 0 end)
			end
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
		Lighting.EnvironmentDiffuseScale = 0.85
		Lighting.EnvironmentSpecularScale = 0.85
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

	local atm = Instance.new("Atmosphere")
	atm.Name = "DuelosU2_Atmosphere"
	atm.Density = p.atmDensity
	atm.Offset = p.atmOffset
	atm.Color = p.atmColor
	atm.Decay = p.atmDecay
	atm.Glare = p.atmGlare
	atm.Haze = p.atmHaze
	atm.Parent = Lighting

	local dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "DuelosU2_DoF"
	dof.FarIntensity = p.dofFar
	dof.NearIntensity = p.dofNear
	dof.FocusDistance = p.dofFocus
	dof.InFocusRadius = p.dofRadius
	dof.Parent = Lighting

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			terrain.WaterReflectance = 0.85
			terrain.WaterTransparency = 0.85
			terrain.WaterWaveSize = 0.16
			terrain.WaterWaveSpeed = 9
			terrain.WaterColor = p.waterColor
		end)
		local oldClouds = terrain:FindFirstChild("DuelosU2_Clouds")
		if oldClouds then oldClouds:Destroy() end
		local clouds = Instance.new("Clouds")
		clouds.Name = "DuelosU2_Clouds"
		clouds.Cover = p.cloudCover
		clouds.Density = p.cloudDensity
		clouds.Color = p.cloudColor
		clouds.Parent = terrain
	end

	pcall(syncIndoorRealisticLight)
	pcall(configureBreeze, true)
	pcall(tuneEverything)

	if _G.DuelosU2_LoopConn then
		_G.DuelosU2_LoopConn:Disconnect()
		_G.DuelosU2_LoopConn = nil
	end

	_G.DuelosU2_LoopConn = RunService.RenderStepped:Connect(function()
		if not ultra2Enabled then return end
		local cam = workspace.CurrentCamera
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if cam then
			local centerPos = cam.CFrame.Position + cam.CFrame.LookVector * 14
			breezeAnchor.CFrame = CFrame.lookAt(centerPos, centerPos + currentWindDir)
			local fillPos = (root and (root.Position + Vector3.new(0, 5.5, 0)))
				or (cam.CFrame.Position + cam.CFrame.LookVector * 7)
			indoorFillAnchor.CFrame = CFrame.new(fillPos)
		end
		if cam and root and dof and dof.Parent then
			local dist = (cam.CFrame.Position - root.Position).Magnitude
			dof.FocusDistance = math.clamp(dist + 14, 18, 140)
		end
		local t = tick()
		for wObj, data in pairs(WeaponPulseData) do
			if wObj and wObj.Parent and data.light and data.light.Parent then
				local isEquipped = wObj.Parent:IsA("Model") and Players:GetPlayerFromCharacter(wObj.Parent) ~= nil
				local mult = isEquipped and 1.15 or 0.75
				local pulse = 0.88 + 0.12 * math.sin(t * 3.6 + data.phase)
				data.light.Brightness = data.base * pulse * mult
			end
		end
	end)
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

function getVisualColor()
    if visualColorMode == "Arcoiris" then
        local hue = (os.clock() * 0.24) % 1
        return Color3.fromHSV(hue, 0.90, 1)
    elseif visualColorMode == "Rosa" then
        return Color3.fromRGB(235, 130, 175)
    elseif visualColorMode == "Rojo" then
        return Color3.fromRGB(225, 85, 85)
    else
        return Color3.fromRGB(165, 180, 245)
    end
end

visualCurrentColor = getVisualColor()

function notify(title, text)
    warn("[" .. tostring(title) .. "] " .. tostring(text))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = tostring(title),
            Text = tostring(text),
            Duration = 6
        })
    end)
end

screenGui = Instance.new("ScreenGui")
screenGui.Name = "AlexHub_Overlays"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = player:WaitForChild("PlayerGui")

espFolder = Instance.new("Folder")
espFolder.Name = "AlexESPFolder"
espFolder.Parent = screenGui

function makeDraggable(guiObject, objectToMove, callback)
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
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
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

NotifContainer = Instance.new("Frame")
NotifContainer.Name = "AlexMinimalNotifs"
NotifContainer.Size = UDim2.new(0, 300, 0.5, 0)
NotifContainer.AnchorPoint = Vector2.new(1, 1)
NotifContainer.Position = UDim2.new(1, -20, 1, -20)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = screenGui

layout = Instance.new("UIListLayout", NotifContainer)
layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)

function showBottomMessage(text)
    if not NotificationsEnabled then return end
end

-- ================= ANALIZAR (10s) -> GRÁFICO NORMAL / GRÁFICO BETA -> MENÚ (SIN BLOQUEOS) =================
analysisFinished = false
analyzingInProgress = false
analysisReadyToContinue = false

analysisGui = Instance.new("ScreenGui")
analysisGui.Name = "AlexAnalysisButtonGui"
analysisGui.ResetOnSpawn = false
analysisGui.IgnoreGuiInset = false
analysisGui.DisplayOrder = 1500
analysisGui.Parent = player:WaitForChild("PlayerGui")

analyzeBtn = Instance.new("TextButton")
analyzeBtn.Name = "AnalizarButton"
analyzeBtn.Size = UDim2.fromOffset(140, 40)
analyzeBtn.Position = UDim2.new(0.5, 0, 0.16, 0)
analyzeBtn.AnchorPoint = Vector2.new(0.5, 0.5)
analyzeBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
analyzeBtn.BorderSizePixel = 0
analyzeBtn.AutoButtonColor = true
analyzeBtn.Font = Enum.Font.GothamMedium
analyzeBtn.TextSize = 14
analyzeBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
analyzeBtn.Text = "Analizar"
analyzeBtn.Parent = analysisGui

analyzeBtnCorner = Instance.new("UICorner", analyzeBtn)
analyzeBtnCorner.CornerRadius = UDim.new(0, 8)

analyzeBtnStroke = Instance.new("UIStroke", analyzeBtn)
analyzeBtnStroke.Color = Color3.fromRGB(75, 75, 75)
analyzeBtnStroke.Thickness = 1

choiceFrame = Instance.new("Frame")
choiceFrame.Name = "GraphicChoiceFrame"
choiceFrame.Size = UDim2.fromOffset(250, 96)
choiceFrame.Position = UDim2.new(0.5, 0, 0.22, 0)
choiceFrame.AnchorPoint = Vector2.new(0.5, 0.5)
choiceFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
choiceFrame.BorderSizePixel = 0
choiceFrame.Visible = false
choiceFrame.Parent = analysisGui

choiceCorner = Instance.new("UICorner", choiceFrame)
choiceCorner.CornerRadius = UDim.new(0, 10)

choiceStroke = Instance.new("UIStroke", choiceFrame)
choiceStroke.Color = Color3.fromRGB(80, 80, 92)
choiceStroke.Thickness = 1

choiceTitle = Instance.new("TextLabel")
choiceTitle.Size = UDim2.new(1, -16, 0, 28)
choiceTitle.Position = UDim2.new(0, 8, 0, 6)
choiceTitle.BackgroundTransparency = 1
choiceTitle.Font = Enum.Font.GothamBold
choiceTitle.TextSize = 13
choiceTitle.TextColor3 = Color3.fromRGB(240, 240, 245)
choiceTitle.Text = "Elige el estilo gráfico:"
choiceTitle.Parent = choiceFrame

normalBtn = Instance.new("TextButton")
normalBtn.Size = UDim2.new(0.46, 0, 0, 38)
normalBtn.Position = UDim2.new(0.03, 0, 1, -46)
normalBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
normalBtn.BorderSizePixel = 0
normalBtn.Font = Enum.Font.GothamMedium
normalBtn.TextSize = 12
normalBtn.TextColor3 = Color3.fromRGB(235, 235, 240)
normalBtn.Text = "Gráfico Normal"
normalBtn.Parent = choiceFrame
Instance.new("UICorner", normalBtn).CornerRadius = UDim.new(0, 7)

betaBtn = Instance.new("TextButton")
betaBtn.Size = UDim2.new(0.46, 0, 0, 38)
betaBtn.Position = UDim2.new(0.51, 0, 1, -46)
betaBtn.BackgroundColor3 = Color3.fromRGB(95, 78, 152)
betaBtn.BorderSizePixel = 0
betaBtn.Font = Enum.Font.GothamBold
betaBtn.TextSize = 12
betaBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
betaBtn.Text = "Gráfico Beta"
betaBtn.Parent = choiceFrame
Instance.new("UICorner", betaBtn).CornerRadius = UDim.new(0, 7)

local function finishStartupFlow(useBeta)
	if analysisFinished then return end
	analysisFinished = true
	normalBtn.Active = false
	betaBtn.Active = false
	choiceFrame.Visible = false
	if analysisGui and analysisGui.Parent then
		pcall(function() analysisGui:Destroy() end)
	end
	if useBeta then
		task.spawn(function()
			pcall(applyUltra2Graphics)
		end)
	else
		task.spawn(function()
			pcall(restoreOriginalGraphics)
		end)
	end
	analysisReadyToContinue = true
end

analyzeBtn.MouseButton1Click:Connect(function()
	if analyzingInProgress or analysisFinished then return end
	analyzingInProgress = true
	analyzeBtn.Active = false

	task.spawn(function()
		for rem = 10, 1, -1 do
			if analysisFinished then return end
			analyzeBtn.Text = "Analizando " .. tostring(rem) .. "s"
			task.wait(1)
		end
		if not analysisFinished then
			analyzeBtn.Visible = false
			choiceFrame.Visible = true
		end
	end)
end)

normalBtn.MouseButton1Click:Connect(function()
	finishStartupFlow(false)
end)

betaBtn.MouseButton1Click:Connect(function()
	finishStartupFlow(true)
end)

while not analysisReadyToContinue do
	task.wait(0.05)
end

_load = loadstring or load
_version = "1.6.68"
uiFileName = "AlexHub_UI_" .. _version .. ".lua"
timeFileName = "AlexHub_UI_" .. _version .. ".time"

if not _load then
    notify("A L E X", "Tu ejecutor no tiene loadstring/load.")
    return
end

UI_MIRRORS = {
    "https://cdn.jsdelivr.net/gh/Footagesus/WindUI@main/main.lua",
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/main.lua",
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
    "https://cdn.statically.io/gh/Footagesus/WindUI/main/main.lua",
    "https://github.com/Footagesus/WindUI/raw/main/main.lua",
}

function httpGetTexto(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and #res > 2000 then return res end

    local ok2, res2 = pcall(function() return game:HttpGet(url, true) end)
    if ok2 and type(res2) == "string" and #res2 > 2000 then return res2 end

    local okReq, reqRes = pcall(function()
        if syn and syn.request then
            return syn.request({ Url = url, Method = "GET" }).Body
        elseif http_request then
            return http_request({ Url = url, Method = "GET" }).Body
        elseif request then
            return request({ Url = url, Method = "GET" }).Body
        end
    end)
    if okReq and type(reqRes) == "string" and #reqRes > 2000 then return reqRes end

    return nil
end

function construirDesdeCodigo(code)
    if type(code) ~= "string" or #code < 2000 then return nil, "respuesta vacía" end
    if not string.find(code, "CreateWindow", 1, true) then return nil, "no parece ser WindUI" end
    local fn, err = _load(code)
    if not fn then return nil, "loadstring falló: " .. tostring(err) end
    local okRun, res = pcall(fn)
    if not okRun then return nil, "error al ejecutar: " .. tostring(res) end
    if type(res) ~= "table" then return nil, "la librería no devolvió tabla" end
    return res
end

cargado = false
erroresCarga = {}

if type(getgenv().WindUI) == "table" then
    WindUI = getgenv().WindUI
    cargado = true
end

if not cargado and isfile and readfile and isfile(uiFileName) then
    local okRead, code = pcall(readfile, uiFileName)
    if okRead and code then
        local lib, err = construirDesdeCodigo(code)
        if lib then
            WindUI = lib
            cargado = true
        else
            pcall(function() if delfile then delfile(uiFileName) end end)
            table.insert(erroresCarga, "cache roto -> " .. tostring(err))
        end
    end
end

if not cargado then
    for _, url in ipairs(UI_MIRRORS) do
        if cargado then break end
        local code = httpGetTexto(url)
        if code then
            local lib, err = construirDesdeCodigo(code)
            if lib then
                WindUI = lib
                cargado = true
                if writefile then
                    pcall(writefile, uiFileName, code)
                    pcall(writefile, timeFileName, tostring(os.time()))
                end
            else
                table.insert(erroresCarga, url .. " -> " .. tostring(err))
            end
        else
            table.insert(erroresCarga, url .. " -> sin respuesta")
        end
        task.wait(0.15)
    end
end

if not cargado then
    local api = httpGetTexto("https://api.github.com/repos/Footagesus/WindUI/releases/latest")
    local tag = api and api:match('"tag_name"%s*:%s*"([^"]+)"')
    if tag then
        local url = "https://github.com/Footagesus/WindUI/releases/download/" .. tag .. "/main.lua"
        local code = httpGetTexto(url)
        if code then
            local lib, err = construirDesdeCodigo(code)
            if lib then
                WindUI = lib
                cargado = true
                if writefile then
                    pcall(writefile, uiFileName, code)
                    pcall(writefile, timeFileName, tostring(os.time()))
                end
            else
                table.insert(erroresCarga, url .. " -> " .. tostring(err))
            end
        else
            table.insert(erroresCarga, url .. " -> sin respuesta")
        end
    end
end

if not cargado or type(WindUI) ~= "table" then
    notify("A L E X", "No se pudo cargar la interfaz. Revisa conexión o ejecutor.")
    for _, e in ipairs(erroresCarga) do warn("[WindUI] " .. e) end
    return
end

okWindow, Window = pcall(function()
    return WindUI:CreateWindow({
        Title = "A L E X",
        Author = "TikTok: alex@11",
        Folder = "Alex_WindUI",
        Acrylic = false,
        Transparent = false,
        NewElements = true,
        HideSearchBar = true,
        OpenButton = {
            Title = "A L E X",
            IconSize = 0,
            CornerRadius = UDim.new(1),
            StrokeThickness = 1.5,
            Enabled = true,
            Draggable = true,
            Scale = 0.78
        },
        Topbar = { Height = 40, ButtonsType = "Default" }
    })
end)

if not okWindow or not Window then
    notify("A L E X", "Error creando la ventana: " .. tostring(Window))
    return
end

MainSection = Window:Section({ Title = "Funciones Principales", Icon = "solar:star-bold", Opened = true })
TrollSection = Window:Section({ Title = "Configs", Icon = "solar:widget-bold", Opened = true })
OwnersSection = Window:Section({ Title = "Owners", Icon = "solar:crown-bold" })

Tabs = {
    Inicio = MainSection:Tab({ Title = "Inicio", Icon = "solar:home-bold" }),
    Aim = MainSection:Tab({ Title = "Aimbot", Icon = "solar:target-bold" }),
    Vis = MainSection:Tab({ Title = "Visuales", Icon = "solar:eye-bold" }),
    Grafico = MainSection:Tab({ Title = "Grafico", Icon = "solar:sun-bold" }),
    Farm = MainSection:Tab({ Title = "AutoFarm", Icon = "solar:dollar-bold" }),
    Fly = MainSection:Tab({ Title = "Fly", Icon = "solar:rocket-bold" }),
    Speed = MainSection:Tab({ Title = "Speed", Icon = "solar:walking-bold" }),
    KillAll = MainSection:Tab({ Title = "Kill All", Icon = "solar:danger-triangle-bold" }),
    RachaFarm = MainSection:Tab({ Title = "Racha Farm", Icon = "solar:flame-bold" }),
    Animaciones = MainSection:Tab({ Title = "Animaciones", Icon = "solar:smile-circle-bold" }),
    Guardado = TrollSection:Tab({ Title = "Guardado", Icon = "solar:diskette-bold" }),
    Owners = OwnersSection:Tab({ Title = "Owners", Icon = "solar:crown-bold" })
}

COLORES_NEUTROS = {
    ["White"] = true,
    ["Medium stone grey"] = true,
    ["Medium Stone Grey"] = true,
    ["Really black"] = true,
    ["Really Black"] = true,
    ["Institutional white"] = true,
    ["Institutional White"] = true,
    ["Ghost grey"] = true,
    ["Ghost Grey"] = true,
}

function esColorVerde(c)
    if typeof(c) ~= "Color3" then return false end
    return c.G >= 0.55 and c.G > c.R and c.G > c.B and (c.G - c.R) >= 0.15 and (c.G - c.B) >= 0.15
end

function guiTieneVerde(obj)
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

function contenedorTieneVerde(container)
    if not container then return false end
    for _, desc in ipairs(container:GetDescendants()) do
        if desc:IsA("GuiObject") and guiTieneVerde(desc) then
            return true
        end
        if desc:IsA("Highlight") then
            if esColorVerde(desc.FillColor) or esColorVerde(desc.OutlineColor) then
                return true
            end
        end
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
        if desc:IsA("BillboardGui") then
            for _, sub in ipairs(desc:GetDescendants()) do
                if sub:IsA("GuiObject") and guiTieneVerde(sub) then return true end
            end
        end
    end
    return false
end

marcaAliadoCache = {}
MARCA_CACHE_TTL = 1.0

function invalidarMarcaAliado(targetPlayer)
    if targetPlayer then marcaAliadoCache[targetPlayer] = nil end
end

ATTRS_ALIADO = {
    "IsAlly","Ally","AllyMarker","isAlly","is_ally","ally",
    "Teammate","isTeammate","is_teammate","IsTeammate",
    "Friendly","isFriendly","IsFriendly","is_friendly"
}

function tieneMarcaAliado(targetPlayer)
    if not targetPlayer then return false end
    local now = os.clock()
    local cached = marcaAliadoCache[targetPlayer]
    if cached and (now - cached.time) < MARCA_CACHE_TTL then
        return cached.value
    end

    local resultado = false
    local char = targetPlayer.Character

    for _, attrName in ipairs(ATTRS_ALIADO) do
        local v1 = targetPlayer:GetAttribute(attrName)
        if v1 == true or v1 == "true" or v1 == "Ally" or v1 == "ally" then
            resultado = true; break
        end
        if char then
            local v2 = char:GetAttribute(attrName)
            if v2 == true or v2 == "true" or v2 == "Ally" or v2 == "ally" then
                resultado = true; break
            end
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
        if head then
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("BillboardGui") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Highlight") and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
                if child:IsA("Attachment") and contenedorTieneVerde(child) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, child in ipairs(hrp:GetChildren()) do
                if child:IsA("BillboardGui") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Attachment") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Highlight") and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Highlight") then
                if esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if head and contenedorTieneVerde(head) then resultado = true end
        if not resultado and hrp and contenedorTieneVerde(hrp) then resultado = true end
    end

    marcaAliadoCache[targetPlayer] = { value = resultado, time = now }
    return resultado
end

function isEnemy(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end
    if tieneMarcaAliado(targetPlayer) then return false end
    if not teamCheckEnabled then return true end

    local myColorName = player.TeamColor and player.TeamColor.Name or "White"
    local otherColorName = targetPlayer.TeamColor and targetPlayer.TeamColor.Name or "White"
    local myColorNeutral = COLORES_NEUTROS[myColorName] == true
    local otherColorNeutral = COLORES_NEUTROS[otherColorName] == true
    if not myColorNeutral and not otherColorNeutral then
        if player.TeamColor == targetPlayer.TeamColor then
            return false
        else
            return true
        end
    end

    if player.Team ~= nil and targetPlayer.Team ~= nil then
        if player.Team == targetPlayer.Team then return false end
        return true
    end

    local myAttr = player:GetAttribute("Team") or player:GetAttribute("team")
    local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
    if myAttr ~= nil and otherAttr ~= nil and myAttr ~= "" and otherAttr ~= "" then
        return myAttr ~= otherAttr
    end

    return true
end

function estaEnLobby()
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

function IsInMatchStrict()
    local gui = player:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main") or gui

    local gameFrame = main:FindFirstChild("MainGameFrame")
    if not gameFrame or not gameFrame.Visible then return false end

    local score = gameFrame:FindFirstChild("IngameScore")
    local timer = score and score:FindFirstChild("Timer")
    if not timer then return false end
    if not (timer:IsA("TextLabel") or timer:IsA("TextButton") or timer:IsA("TextBox")) then
        return false
    end

    local txt = tostring(timer.Text or ""):gsub("%s", "")
    if txt == "" then return false end
    if string.find(txt, "-") then return false end
    if txt == "0:00" or txt == "00:00" or txt == "0:0" then return false end

    return txt:match("^%d+:%d%d$") ~= nil
end

function esEnemigoValido(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end
    if not isEnemy(targetPlayer) then return false end
    local char = targetPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if char:FindFirstChildOfClass("ForceField") then return false end
    if targetPlayer.Team then
        local tName = string.lower(targetPlayer.Team.Name)
        if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
            return false
        end
    end
    return true
end

function esCuchillo(item)
    if not item or not item:IsA("Tool") then return false end
    if item:FindFirstChild("Slash") or item:FindFirstChild("SlashStart") then return true end
    local nombre = string.lower(item.Name)
    if string.find(nombre, "knife") or string.find(nombre, "cuchillo") or string.find(nombre, "dagger") then return true end
    return false
end

function esPistola(item)
    if not item or not item:IsA("Tool") then return false end
    if item:FindFirstChild("Throw", true) or item:FindFirstChild("KnifeClient", true) or item:FindFirstChild("KnifeServer", true) then return false end
    if esCuchillo(item) then return false end
    local nombre = string.lower(item.Name)
    local ignorar = {"combat", "fist", "wallet", "phone", "punch", "boombox", "radio", "knife", "blade", "cuchillo", "dagger", "kunai", "sword", "toy", "juguete", "pizza", "burger", "teddy", "balloon", "drink", "food", "delete"}
    for _, palabra in ipairs(ignorar) do if string.find(nombre, palabra) then return false end end
    return true
end

function obtenerPistola()
    local char = player.Character
    if not char then return nil end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if char then for _, item in ipairs(char:GetChildren()) do if esPistola(item) then return item end end end
    if backpack then for _, item in ipairs(backpack:GetChildren()) do if esPistola(item) then return item end end end
    return nil
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end)
Players.PlayerRemoving:Connect(function(p) invalidarMarcaAliado(p) end)
player.CharacterAdded:Connect(function() for p in pairs(marcaAliadoCache) do marcaAliadoCache[p] = nil end end)

ConnectionManager = {}
ConnectionManager.__index = ConnectionManager

function ConnectionManager.new() return setmetatable({ Items = {} }, ConnectionManager) end
function ConnectionManager:Add(task) self.Items[#self.Items + 1] = task; return task end
function ConnectionManager:Cleanup()
    for i = #self.Items, 1, -1 do
        local item = self.Items[i]
        self.Items[i] = nil
        local t = typeof(item)
        if t == "RBXScriptConnection" then pcall(function() item:Disconnect() end)
        elseif t == "Instance" then pcall(function() item:Destroy() end)
        elseif t == "function" then pcall(item) end
    end
end

-- ================= HITBOX =================
hitboxCajas = setmetatable({}, { __mode = "k" })

function limpiarHitboxChar(char)
    if not char then return end
    local caja = hitboxCajas[char]
    if caja then
        if caja.Parent then pcall(function() caja:Destroy() end) end
        hitboxCajas[char] = nil
    end
end

function limpiarHitboxes()
    for _, p in ipairs(Players:GetPlayers()) do
        limpiarHitboxChar(p.Character)
    end
    table.clear(hitboxCajas)
end

function crearHitbox(char, size, inv, color, nombre)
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
    weld.Part0 = hrp
    weld.Part1 = caja
    weld.Parent = caja

    hitboxCajas[char] = caja
    return caja
end

task.spawn(function()
    while task.wait(0.2) do
        if not (hitboxEnabled or hitboxBigEnabled) then
            if next(hitboxCajas) then limpiarHitboxes() end
            continue
        end

        if not IsInMatchStrict() then continue end

        local usarGrande = hitboxBigEnabled
        local size = usarGrande and hitboxBigSize or hitboxSize
        local inv = usarGrande and hitboxBigInvisible or hitboxInvisible
        local col = usarGrande and hitboxBigColor or hitboxColor

        for _, p in ipairs(Players:GetPlayers()) do
            local c = p.Character
            if c then
                if p ~= player and esEnemigoValido(p) then
                    local caja = hitboxCajas[c]
                    if not caja or not caja.Parent then
                        caja = crearHitbox(c, size, inv, col, hitboxNombre)
                    end
                    if caja then
                        local tamano = Vector3.new(size, size * 1.35, size)
                        if caja.Size ~= tamano then pcall(function() caja.Size = tamano end) end
                        local trans = inv and 1 or 0.5
                        if caja.Transparency ~= trans then pcall(function() caja.Transparency = trans end) end
                        if caja.Color ~= col then pcall(function() caja.Color = col end) end
                        if caja.Name ~= hitboxNombre then pcall(function() caja.Name = hitboxNombre end) end
                    end
                elseif hitboxCajas[c] then
                    limpiarHitboxChar(c)
                end
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    limpiarHitboxChar(p.Character)
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterRemoving:Connect(function() limpiarHitboxChar(p.Character) end)
end)

PadZoneConfig = {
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

AutoTeleportMainAlt = {}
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
    local char = player.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

function AutoTeleportMainAlt:GetHumanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function AutoTeleportMainAlt:Attr(name)
    local v = player:GetAttribute(name)
    if typeof(v) == "string" and v ~= "" then return v end
    return nil
end

function AutoTeleportMainAlt:Snapshot()
    local gameAttr = self:Attr("Game")
    local mapAttr = self:Attr("Map")
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local alive = hum ~= nil and hum.Health > 0 and root ~= nil
    return { Game = gameAttr, Map = mapAttr, InGame = gameAttr ~= nil, InMap = gameAttr ~= nil and mapAttr ~= nil, Alive = alive }
end

function AutoTeleportMainAlt:IsOnMatch()
    local s = self:Snapshot()
    return s and s.InGame == true and s.InMap ~= true and s.Alive
end

function AutoTeleportMainAlt:ResolvePad(role)
    local rowConfig = PadZoneConfig[self.PlatformRow] or PadZoneConfig["Right Platforms"]
    local cfg = rowConfig[self.DuelType] or rowConfig["1v1"]
    local padZones = workspace:FindFirstChild("PadZones")
    if not padZones then return nil end
    local zone = padZones:FindFirstChild(cfg.ZoneName)
    if not zone then return nil end
    local padName = (role == "Alt") and cfg.AltPad or cfg.MainPad
    local holder = zone:FindFirstChild(padName)
    if not holder then return nil end
    local pad = holder:FindFirstChild("Pad")
    if pad and pad:IsA("BasePart") then return pad end
    return nil
end

function AutoTeleportMainAlt:IsOnPad(pad)
    if not pad then return false end
    local root = self:GetRoot()
    if not root then return false end
    local rel = pad.CFrame:PointToObjectSpace(root.Position)
    local half = pad.Size / 2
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
        local pad = self.HighlightedPad
        local saved = self.PadColors[pad]
        pcall(function()
            if pad.Parent then
                pad.Color = saved.Color
                pad.Transparency = saved.Transparency
            end
        end)
    end
    self.HighlightedPad = nil
end

function AutoTeleportMainAlt:FindVoteRemote()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local net = pkgs and pkgs:FindFirstChild("Networking")
    local r = net and net:FindFirstChild("RF/Voting/Vote")
    if r and r:IsA("RemoteFunction") then return r end
    return nil
end

function AutoTeleportMainAlt:FindVisibleMapVote()
    local pg = player:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local mv = main and main:FindFirstChild("MapVoting")
    local holder = mv and mv:FindFirstChild("VotingHolder")
    if not holder then return nil end
    for _, b in ipairs(holder:GetChildren()) do
        if b:IsA("ImageButton") and b.Visible and b.Name ~= "" then return b.Name end
    end
    return nil
end

function AutoTeleportMainAlt:VoteMap()
    local s = self:Snapshot()
    if not self:IsOnMatch() then return end
    if self.VotedMap == s.Game then return end
    local now = os.clock()
    if now - (self.LastVote or 0) < self.VoteCooldown then return end
    self.LastVote = now
    local target = self:FindVisibleMapVote()
    local rf = self:FindVoteRemote()
    if not (target and rf) then return end
    self.VotedMap = s.Game
    pcall(function() rf:InvokeServer(target) end)
end

function AutoTeleportMainAlt:FindSetStateRemote()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local net = pkgs and pkgs:FindFirstChild("Networking")
    local r = net and net:FindFirstChild("RE/Match/SetStatePlr")
    if r and r:IsA("RemoteEvent") then return r end
    return nil
end

function AutoTeleportMainAlt:CancelQueue()
    local now = os.clock()
    if now - (self.LastCancel or 0) < self.CancelCooldown then return end
    local ev = self:FindSetStateRemote()
    if not ev then return end
    self.LastCancel = now
    pcall(function() ev:FireServer("REMOVE") end)
end

function AutoTeleportMainAlt:HideGameFrame()
    local pg = player:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local mgf = main and main:FindFirstChild("MainGameFrame")
    if mgf and mgf:IsA("GuiObject") then pcall(function() mgf.Visible = false end) end
end

function AutoTeleportMainAlt:HoldCenter()
    local hum = self:GetHumanoid()
    local root = self:GetRoot()
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
end

function AutoTeleportMainAlt:Teleport(pad)
    if not pad then return end
    local root = self:GetRoot()
    local hum = self:GetHumanoid()
    if not (root and hum) then return end
    pcall(function()
        root.AssemblyAngularVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        self:CancelQueue()
        self:HideGameFrame()
        hum:MoveTo(pad.Position)
    end)
end

function AutoTeleportMainAlt:Process()
    if not self.Running then return end
    local s = self:Snapshot()
    if s.InGame then
        self:UnmarkPad(); self:HoldCenter(); self:VoteMap(); return
    end
    local role = self:GetActiveRole()
    if not role then self:UnmarkPad(); return end
    local pad = self:ResolvePad(role)
    self:MarkPad(pad, role == "Alt")
    if not pad then return end
    if self:IsOnPad(pad) then return end
    local now = os.clock()
    if not self.ManualHold and now - (self.LastTeleport or 0) < self.TeleportCooldown then return end
    self.LastTeleport = now
    self:Teleport(pad)
end

function AutoTeleportMainAlt:Kick() if self.Running then self:Process() end end

function AutoTeleportMainAlt:Start()
    if self.Running then return end
    self.Running = true
    self.Acc = 0; self.LastTeleport = 0; self.LastVote = 0; self.LastCancel = 0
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
    self.Running = false
    self.Connections:Cleanup()
    self.Connections = ConnectionManager.new()
    self:UnmarkPad()
    self.VotedMap = nil
end

AutoTeleportMainAltInstance = AutoTeleportMainAlt.new()

KILLALL_MOVE_SPEED               = 30
KILLALL_APPROACH_DISTANCE        = 2.0
KILLALL_APPROACH_TOLERANCE       = 0.35
KILLALL_SWING_INTERVAL           = 0.3
KILLALL_SAFE_GROUND_THRESHOLD    = 3
KILLALL_STICK_MAX_TIME           = 1.8
KILLALL_STICK_MAX_DISTANCE       = 20
KILLALL_VOID_PROTECTION          = 15
KILLALL_HEALTH_STALL_TIME        = 1.2
KILLALL_TARGET_GRACE_TIME        = 1.2
KILLALL_PITCH_DEGREES            = 90
KILLALL_HEIGHT_OFFSET            = 1.9
KILLALL_HIDE_DEPTH               = 4
KILLALL_HIDE_DURATION            = 0.5
KILLALL_KNIFE_RANGE_Y            = 6
KILLALL_PREDICTION_TIME          = 0.08

KILLALL_JITTER_AMPLITUDE         = 0.8
KILLALL_JITTER_SWITCH_MIN        = 0.05
KILLALL_JITTER_SWITCH_MAX        = 0.12
KILLALL_JITTER_LERP_SPEED        = 25

KILLALL_UNDERGROUND_DEPTH        = 2.5
KILLALL_UNDERGROUND_TOLERANCE    = 1.5

KILLALL_TRIGGER_RADIUS           = 5.0
KILLALL_VALIDATION_TOLERANCE     = 1.0
KILLALL_VALIDATION_FRAMES        = 3

KILLALL_MAX_TARGET_DISTANCE      = 400
KILLALL_CROSSHAIR_PRIORITY       = false
KILLALL_REQUIRE_KNIFE            = true
KILLALL_INSTANT_MODE             = false

KillAll = {}
KillAll.__index = KillAll

function KillAll.new()
    return setmetatable({
        running = false,
        connections = ConnectionManager.new(),
        savedCollisions = {},
        swingAccumulator = 0,
        safePosition = nil,
        sticking = false,
        stickingStartTime = 0,
        lastEnemyHealth = nil,
        lastHealthChangeTime = 0,
        lastTargetSeenTime = 0,
        currentTarget = nil,
        lockedTargetPlayer = nil,
        lastStickTarget = nil,
        lastStickTargetHum = nil,
        hiding = false,
        hidingUntil = 0,
        targetFloor = nil,
        targetFloorY = nil,
        lastFloorTarget = nil,
        inKnifeRangeNow = false,
        forceDescent = false,
        jitterSide = 1,
        jitterCurrent = 0,
        jitterNextSwitch = 0,
        lastSetCFrame = nil,
        validFrames = 0,
        killActivated = false,
        crossRoot = nil,
        equipAt = 0,
    }, KillAll)
end

function KillAll:DisableCollisions()
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            if self.savedCollisions[part] == nil then
                self.savedCollisions[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end

function KillAll:RestoreCollisions()
    for part, value in pairs(self.savedCollisions) do
        if part.Parent then
            pcall(function() part.CanCollide = value end)
        end
    end
    table.clear(self.savedCollisions)
end

function KillAll:GetRoot(p)
    local char = p and p.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

function KillAll:GetHumanoid(p)
    local char = p and p.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function KillAll:GetFloorY(targetRoot)
    local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    local hip = hum and tonumber(hum.HipHeight) or 2
    return targetRoot.Position.Y - hip - targetRoot.Size.Y / 2
end

function KillAll:GetPlatformFloorY(targetRoot)
    if not targetRoot then return nil end
    if self.lastFloorTarget == targetRoot and self.targetFloorY then
        return self.targetFloorY
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character, targetRoot.Parent }
    local origin = targetRoot.Position + Vector3.new(0, 3, 0)
    local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)
    if result then
        self.targetFloorY = result.Position.Y
        self.lastFloorTarget = targetRoot
        return self.targetFloorY
    end
    self.targetFloorY = self:GetFloorY(targetRoot)
    self.lastFloorTarget = targetRoot
    return self.targetFloorY
end

function KillAll:IsInKnifeRange(myRoot, targetRoot)
    if not myRoot or not targetRoot then return false end
    local delta = targetRoot.Position - myRoot.Position
    local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
    local vertical = math.abs(delta.Y)
    return horizontal <= (KILLALL_APPROACH_DISTANCE + KILLALL_APPROACH_TOLERANCE) and vertical <= KILLALL_KNIFE_RANGE_Y
end

function KillAll:IsLockedTargetValid()
    local lp = self.lockedTargetPlayer
    if not lp then return false end
    if not lp.Parent then return false end
    if not esEnemigoValido(lp) then return false end
    local char = lp.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    if hum.Health <= 0 then return false end
    return root
end

function KillAll:GetClosestEnemy()
    local myRoot = self:GetRoot(player)
    if not myRoot then return nil end

    local lockedRoot = self:IsLockedTargetValid()
    if lockedRoot then
        if (lockedRoot.Position - myRoot.Position).Magnitude <= KILLALL_MAX_TARGET_DISTANCE then
            return lockedRoot
        end
        self.lockedTargetPlayer = nil
    end

    self.lockedTargetPlayer = nil
    self.currentTarget = nil
    self.crossRoot = nil

    local cam = workspace.CurrentCamera
    local center = cam and Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2) or Vector2.zero

    local best, bestDist, bestPlayer = nil, nil, nil
    local bestScreen, bestScreenPlayer = nil, nil, nil

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and esEnemigoValido(other) then
            local hum = self:GetHumanoid(other)
            local root = self:GetRoot(other)
            if root and hum and hum.Health > 0 then
                local dist = (root.Position - myRoot.Position).Magnitude
                if dist <= KILLALL_MAX_TARGET_DISTANCE then
                    if not bestDist or dist < bestDist then
                        best, bestDist, bestPlayer = root, dist, other
                    end
                    if KILLALL_CROSSHAIR_PRIORITY and cam then
                        local head = root.Parent and root.Parent:FindFirstChild("Head")
                        local probe = head and head.Position or root.Position
                        local sp, onScreen = cam:WorldToViewportPoint(probe)
                        if onScreen then
                            local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if not bestScreen or d2 < bestScreen then
                                bestScreen = d2
                                bestScreenPlayer = other
                                self.crossRoot = root
                            end
                        end
                    end
                end
            end
        end
    end

    if KILLALL_CROSSHAIR_PRIORITY and bestScreenPlayer and self.crossRoot then
        self.lockedTargetPlayer = bestScreenPlayer
        return self.crossRoot
    end

    if bestPlayer then
        self.lockedTargetPlayer = bestPlayer
    end

    return best
end

function KillAll:IsInMatch()
    return IsInMatchStrict()
end

function KillAll:ResetState()
    self.sticking = false
    self.stickingStartTime = 0
    self.lastEnemyHealth = nil
    self.lastHealthChangeTime = 0
    self.targetFloor = nil
    self.inKnifeRangeNow = false
    self.forceDescent = false
    self.jitterSide = 1
    self.jitterCurrent = 0
    self.jitterNextSwitch = 0
    self.lastSetCFrame = nil
    self.validFrames = 0
    self.killActivated = false
    self:RestoreCollisions()
    local hum = self:GetHumanoid(player)
    if hum and hum.PlatformStand then
        pcall(function() hum.PlatformStand = false end)
    end
end

function KillAll:ReturnToSafePosition(myRoot)
    if not self.safePosition or not myRoot then return end
    local currentY = myRoot.Position.Y
    if currentY < (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

function KillAll:ForceReturnToSafe(myRoot)
    if not self.safePosition or not myRoot then return end
    pcall(function()
        myRoot.CFrame = CFrame.new(self.safePosition)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:IsFallingIntoVoid(myRoot)
    if not self.safePosition or not myRoot then return false end
    return myRoot.Position.Y < (self.safePosition.Y - KILLALL_VOID_PROTECTION)
end

function KillAll:HideBelowMap()
    local myRoot = self:GetRoot(player)
    if not myRoot then return end
    local baseY = self.safePosition and self.safePosition.Y or myRoot.Position.Y
    local hideY = baseY - KILLALL_HIDE_DEPTH
    local currentX, currentZ = myRoot.Position.X, myRoot.Position.Z
    pcall(function()
        myRoot.CFrame = CFrame.new(currentX, hideY, currentZ)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
    self.hiding = true
    self.hidingUntil = os.clock() + KILLALL_HIDE_DURATION
end

function KillAll:IsKnife(tool)
    if not (tool and tool:IsA("Tool")) then return false end
    if tool:FindFirstChild("fire") or tool:FindFirstChild("showBeam") then return false end
    return tool:FindFirstChild("Slash") ~= nil or tool:FindFirstChild("SlashStart") ~= nil
end

function KillAll:FindKnife()
    local char = player.Character
    if char then
        for _, child in ipairs(char:GetChildren()) do
            if self:IsKnife(child) then return child, true end
        end
    end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            if self:IsKnife(child) then return child, false end
        end
    end
    return nil, false
end

function KillAll:EquipKnife()
    local tool, equipped = self:FindKnife()
    if not tool or equipped then return tool, equipped end
    local hum = self:GetHumanoid(player)
    if not hum then return tool, equipped end
    pcall(function() hum:EquipTool(tool) end)
    self.equipAt = os.clock() + 0.3
    return tool, true
end

function KillAll:SwingKnife(dt)
    if os.clock() < (self.equipAt or 0) then return end

    self.swingAccumulator = self.swingAccumulator + dt
    if self.swingAccumulator < KILLALL_SWING_INTERVAL then return end
    self.swingAccumulator = 0

    local tool, equipped = self:FindKnife()
    if not tool then return end

    if not equipped then
        self:EquipKnife()
        return
    end

    pcall(function() tool:Activate() end)
    task.delay(0.06, function()
        pcall(function() if tool.Parent == player.Character then tool:Deactivate() end end)
    end)
end

function KillAll:UpdateJitter(dt)
    local now = os.clock()
    if now >= self.jitterNextSwitch then
        self.jitterSide = (math.random() < 0.5) and 1 or -1
        self.jitterNextSwitch = now + KILLALL_JITTER_SWITCH_MIN + math.random() * (KILLALL_JITTER_SWITCH_MAX - KILLALL_JITTER_SWITCH_MIN)
    end
    local targetOffset = self.jitterSide * KILLALL_JITTER_AMPLITUDE
    self.jitterCurrent = self.jitterCurrent + (targetOffset - self.jitterCurrent) * math.clamp(dt * KILLALL_JITTER_LERP_SPEED, 0, 1)
end

function KillAll:CheckServerValidation(myRoot)
    if self.killActivated then return true end
    if not self.lastSetCFrame then return false end
    local desiredPos = self.lastSetCFrame.Position
    local actualPos = myRoot.Position
    local diff = (actualPos - desiredPos).Magnitude

    if diff <= KILLALL_VALIDATION_TOLERANCE then
        self.validFrames = self.validFrames + 1
        if self.validFrames >= KILLALL_VALIDATION_FRAMES then
            self.killActivated = true
            self.swingAccumulator = KILLALL_SWING_INTERVAL
            return true
        end
    else
        self.validFrames = 0
    end
    return false
end

function KillAll:ForceUnderground(myRoot, targetRoot)
    if not myRoot or not targetRoot then return end
    local floorY = self:GetPlatformFloorY(targetRoot)
    if not floorY then return end
    local targetY = floorY - KILLALL_UNDERGROUND_DEPTH
    if myRoot.Position.Y > targetY + KILLALL_UNDERGROUND_TOLERANCE then
        pcall(function()
            myRoot.CFrame = CFrame.new(myRoot.Position.X, targetY, myRoot.Position.Z)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

function KillAll:ApproachTarget(myRoot, targetRoot, dt)
    dt = dt or 0
    local myPos = myRoot.Position
    local targetPos = targetRoot.Position

    local deltaXZ = Vector3.new(targetPos.X - myPos.X, 0, targetPos.Z - myPos.Z)
    local hDist = deltaXZ.Magnitude

    if hDist <= KILLALL_TRIGGER_RADIUS or KILLALL_INSTANT_MODE then
        if not self.sticking then
            local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
            if dir.Magnitude < 0.05 then
                dir = Vector3.new(0, 0, 1)
            else
                dir = dir.Unit
            end

            local baseY = myPos.Y
            if KILLALL_INSTANT_MODE then
                local floorY = self:GetPlatformFloorY(targetRoot)
                if floorY then baseY = floorY - KILLALL_HEIGHT_OFFSET end
            end

            local placePos = Vector3.new(targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE, baseY, targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE)
            local lookTarget = Vector3.new(targetPos.X, baseY, targetPos.Z)
            local targetCF = CFrame.lookAt(placePos, lookTarget)

            self.lastSetCFrame = targetCF
            pcall(function()
                myRoot.CFrame = targetCF
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)

            if KILLALL_INSTANT_MODE or self:CheckServerValidation(myRoot) then
                self.sticking = true
                self.stickingStartTime = os.clock()
                self.lastStickTarget = targetRoot
                self.targetFloor = nil
                self.forceDescent = true
                local hum = self:GetHumanoid(targetRoot.Parent)
                self.lastEnemyHealth = hum and hum.Health or nil
                self.lastHealthChangeTime = os.clock()
                self.lastStickTargetHum = hum
                self.jitterCurrent = 0
                if KILLALL_INSTANT_MODE then
                    self.killActivated = true
                    self.swingAccumulator = KILLALL_SWING_INTERVAL
                end
            end
        end
        return
    end

    self.lastSetCFrame = nil
    self.validFrames = 0

    local dir = deltaXZ.Unit
    local perp = Vector3.new(-dir.Z, 0, dir.X)

    self:UpdateJitter(dt)

    local step = KILLALL_MOVE_SPEED * dt
    local travel = math.min(step, math.max(0, hDist - KILLALL_TRIGGER_RADIUS))

    local maxJitterByDistance = math.sqrt(math.max(0, travel * (2 * hDist - travel))) * 0.85
    local jitterFactor = math.clamp((hDist - KILLALL_TRIGGER_RADIUS) / 8, 0, 1)
    local desiredJitter = self.jitterCurrent * jitterFactor
    local actualJitter = math.clamp(desiredJitter, -maxJitterByDistance, maxJitterByDistance)

    local baseX = myPos.X + dir.X * travel
    local baseZ = myPos.Z + dir.Z * travel
    local newX = baseX + perp.X * actualJitter
    local newZ = baseZ + perp.Z * actualJitter

    local floorY = self:GetPlatformFloorY(targetRoot)
    local newY = floorY and (floorY - KILLALL_UNDERGROUND_DEPTH) or myPos.Y

    local newPos = Vector3.new(newX, newY, newZ)
    local lookTarget = Vector3.new(targetPos.X, newPos.Y, targetPos.Z)
    local newCFrame = CFrame.lookAt(newPos, lookTarget)

    pcall(function()
        myRoot.CFrame = newCFrame
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CanStickToTarget(myRoot, targetRoot)
    if not targetRoot or not targetRoot.Parent then return false end

    local targetPlayer = Players:GetPlayerFromCharacter(targetRoot.Parent)
    if not targetPlayer or not esEnemigoValido(targetPlayer) then return false end

    local targetHum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return false end

    local distHorizontal = (Vector3.new(myRoot.Position.X, 0, myRoot.Position.Z) - Vector3.new(targetRoot.Position.X, 0, targetRoot.Position.Z)).Magnitude
    if distHorizontal > KILLALL_STICK_MAX_DISTANCE then return false end

    return true
end

function KillAll:StickToTarget(myRoot, targetRoot)
    local targetPos = targetRoot.Position
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    local onGround  = targetHum and targetHum.FloorMaterial ~= Enum.Material.Air

    if targetRoot ~= self.lastStickTarget then
        self.lastStickTarget = targetRoot
        self.targetFloor     = nil
    end

    if onGround or not self.targetFloor then
        self.targetFloor = self:GetFloorY(targetRoot)
    end

    local myPos = myRoot.Position
    local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
    if dir.Magnitude < 0.05 then
        dir = Vector3.new(0, 0, 1)
    else
        dir = dir.Unit
    end

    local x = targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE
    local z = targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE

    local inRange = self:IsInKnifeRange(myRoot, targetRoot)
    local y
    if inRange and not self.forceDescent then
        y = myPos.Y
    else
        y = self.targetFloor - KILLALL_HEIGHT_OFFSET
        if inRange then
            self.forceDescent = false
        end
    end

    pcall(function()
        myRoot.CFrame = CFrame.new(x, y, z) * CFrame.Angles(math.rad(KILLALL_PITCH_DEGREES), 0, 0)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CheckEnemyHealth(targetRoot)
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    if not targetHum then return false end

    local currentHealth = targetHum.Health

    if self.lastEnemyHealth == nil then
        self.lastEnemyHealth = currentHealth
        self.lastHealthChangeTime = os.clock()
        return false
    end

    if currentHealth < self.lastEnemyHealth then
        self.lastEnemyHealth = currentHealth
        self.lastHealthChangeTime = os.clock()
        return false
    end

    if (os.clock() - self.lastHealthChangeTime) >= KILLALL_HEALTH_STALL_TIME then
        return true
    end

    return false
end

function KillAll:Update(dt)
    if not self:IsInMatch() then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        self.lastFloorTarget = nil
        self.targetFloorY = nil
        return
    end

    local myRoot = self:GetRoot(player)
    if not myRoot then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        return
    end

    if KILLALL_REQUIRE_KNIFE then
        local knife, equipada = self:FindKnife()
        if not knife then
            local humNoKnife = self:GetHumanoid(player)
            if humNoKnife and humNoKnife.PlatformStand then
                pcall(function() humNoKnife.PlatformStand = false end)
            end
            self.sticking = false
            self.lastStickTarget = nil
            self.inKnifeRangeNow = false
            return
        end
        if not equipada then
            self:EquipKnife()
        end
    end

    if self.lastStickTargetHum then
        local hum = self.lastStickTargetHum
        if not hum.Parent or hum.Health <= 0 then
            self:HideBelowMap()
            self.inKnifeRangeNow      = false
            self.forceDescent         = false
            self.lastStickTargetHum   = nil
            self.lastStickTarget      = nil
            self.sticking             = false
            self.stickingStartTime    = 0
            self.lastEnemyHealth      = nil
            self.lastHealthChangeTime = 0
            self.targetFloor          = nil
            self.killActivated        = false
            self.validFrames          = 0
            self.lastSetCFrame        = nil
            return
        end
    end

    if self.hiding then
        if os.clock() >= self.hidingUntil then
            self.hiding = false
        else
            pcall(function()
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
            return
        end
    end

    if self:IsFallingIntoVoid(myRoot) then
        self:ForceReturnToSafe(myRoot)
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        local hum = self:GetHumanoid(player)
        if hum then
            pcall(function() hum.PlatformStand = false end)
        end
        return
    end

    local target = self:GetClosestEnemy()

    if target then
        self.currentTarget      = target
        self.lastTargetSeenTime = os.clock()
    end

    if not target then
        local justLostTarget = (os.clock() - (self.lastTargetSeenTime or 0)) < KILLALL_TARGET_GRACE_TIME
        local isUnderground  = self.safePosition and myRoot.Position.Y < (self.safePosition.Y - 2)

        if justLostTarget and isUnderground then
            pcall(function()
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
            return
        end

        self:ReturnToSafePosition(myRoot)
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        self.lastFloorTarget = nil
        self.targetFloorY = nil
        if self.safePosition then
            local hum = self:GetHumanoid(player)
            if hum then
                pcall(function() hum.PlatformStand = false end)
            end
        end
        return
    end

    self:DisableCollisions()

    if self.lastStickTarget then
        local inRange = self:IsInKnifeRange(myRoot, self.lastStickTarget)
        if inRange and not self.inKnifeRangeNow then
            self.swingAccumulator = KILLALL_SWING_INTERVAL
            self.inKnifeRangeNow = true
        elseif not inRange then
            self.inKnifeRangeNow = false
        end
    end

    self:SwingKnife(dt or 0)

    local hum = self:GetHumanoid(player)
    if hum and not hum.PlatformStand then
        pcall(function() hum.PlatformStand = true end)
    end

    if self.safePosition and myRoot.Position.Y >= (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
        self.safePosition = Vector3.new(myRoot.Position.X, self.safePosition.Y, myRoot.Position.Z)
    end

    if not self.sticking and not KILLALL_INSTANT_MODE then
        self:ForceUnderground(myRoot, target)
    end

    if self.sticking then
        local lostTarget  = (target ~= self.lastStickTarget)
        local timedOut    = (os.clock() - self.stickingStartTime) > KILLALL_STICK_MAX_TIME
        local cannotStick = not self:CanStickToTarget(myRoot, target)
        local cannotKill  = self:CheckEnemyHealth(target)

        if lostTarget or timedOut or cannotStick or cannotKill then
            self.sticking             = false
            self.stickingStartTime    = 0
            self.lastEnemyHealth      = nil
            self.lastHealthChangeTime = 0
            self.targetFloor          = nil
            self.inKnifeRangeNow      = false
            self.forceDescent         = false
            self.killActivated        = false
            self.validFrames          = 0
            self.lastSetCFrame        = nil

            if lostTarget then
                self.lastStickTarget = nil
            end
        else
            self:StickToTarget(myRoot, target)
            return
        end
    end

    self:ApproachTarget(myRoot, target, dt or 0)
end

function KillAll:Start()
    if self.running then return end
    self.running = true
    self.swingAccumulator      = 0
    self.sticking              = false
    self.stickingStartTime     = 0
    self.lastEnemyHealth       = nil
    self.lastHealthChangeTime  = 0
    self.lastTargetSeenTime    = 0
    self.currentTarget         = nil
    self.lockedTargetPlayer    = nil
    self.lastStickTarget       = nil
    self.lastStickTargetHum    = nil
    self.hiding                = false
    self.hidingUntil           = 0
    self.targetFloor           = nil
    self.targetFloorY          = nil
    self.lastFloorTarget       = nil
    self.inKnifeRangeNow       = false
    self.forceDescent          = false
    self.jitterSide = 1
    self.jitterCurrent = 0
    self.jitterNextSwitch = 0
    self.lastSetCFrame = nil
    self.validFrames = 0
    self.killActivated = false
    self.crossRoot = nil
    self.equipAt = 0

    local myRoot = self:GetRoot(player)
    if myRoot then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { player.Character }

        local origin = myRoot.Position + Vector3.new(0, 5, 0)
        local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)

        if result then
            self.safePosition = Vector3.new(myRoot.Position.X, result.Position.Y + 3, myRoot.Position.Z)
        else
            self.safePosition = myRoot.Position
        end
    else
        self.safePosition = nil
    end

    self.connections:Add(RunService.Heartbeat:Connect(function(dt)
        if not self.running then return end
        self:Update(dt)
    end))

    self.connections:Add(player.CharacterAdded:Connect(function()
        table.clear(self.savedCollisions)
        self.sticking              = false
        self.safePosition          = nil
        self.stickingStartTime     = 0
        self.lastEnemyHealth       = nil
        self.lastHealthChangeTime  = 0
        self.lastTargetSeenTime    = 0
        self.currentTarget         = nil
        self.lockedTargetPlayer    = nil
        self.lastStickTarget       = nil
        self.lastStickTargetHum    = nil
        self.hiding                = false
        self.hidingUntil           = 0
        self.targetFloor           = nil
        self.targetFloorY          = nil
        self.lastFloorTarget       = nil
        self.inKnifeRangeNow       = false
        self.forceDescent          = false
        self.jitterSide = 1
        self.jitterCurrent = 0
        self.jitterNextSwitch = 0
        self.lastSetCFrame = nil
        self.validFrames = 0
        self.killActivated = false
        self.crossRoot = nil
        self.equipAt = 0
    end))
end

function KillAll:Stop()
    if not self.running then return end

    local myRoot = self:GetRoot(player)
    if myRoot and self.safePosition then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    self.running = false
    self.connections:Cleanup()
    self.connections = ConnectionManager.new()
    self:ResetState()
    self.currentTarget      = nil
    self.lockedTargetPlayer = nil
    self.lastStickTarget    = nil
    self.lastStickTargetHum = nil
    self.hiding             = false
    self.hidingUntil        = 0
    self.inKnifeRangeNow    = false
    self.forceDescent       = false
    self.killActivated      = false
    self.targetFloorY       = nil
    self.lastFloorTarget    = nil
    self.crossRoot          = nil
end

KillAllInstance = KillAll.new()

-- ================= FLY =================
flyEnabled = false
flySpeed = 55
flyConn = nil
flySavedCollide = {}
flyInput = { f = false, b = false, l = false, r = false, u = false, d = false }
flyButtons = {}

FLY_ACCENT = Color3.fromRGB(120, 40, 255)
FLY_BTN = 46
FLY_PAD = 8

flyTouchGui = Instance.new("ScreenGui")
flyTouchGui.Name = "AlexFlyControls"
flyTouchGui.ResetOnSpawn = false
flyTouchGui.DisplayOrder = 998
flyTouchGui.Parent = player:WaitForChild("PlayerGui")

function resetBotones(registro)
    for _, reset in ipairs(registro) do pcall(reset) end
end

function makeFlyPanel(ancho, alto, posicion, accent)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(ancho, alto)
    frame.Position = posicion
    frame.BackgroundColor3 = Color3.fromRGB(17, 0, 60)
    frame.BackgroundTransparency = 0.2
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = flyTouchGui
    local c = Instance.new("UICorner", frame)
    c.CornerRadius = UDim.new(0, 16)
    local s = Instance.new("UIStroke", frame)
    s.Color = accent
    s.Thickness = 1.5
    s.Transparency = 0.2
    makeDraggable(frame, frame)

    local centro = Instance.new("Frame")
    centro.Name = "Centro"
    centro.Size = UDim2.fromOffset(26, 26)
    centro.AnchorPoint = Vector2.new(0.5, 0.5)
    centro.Position = UDim2.fromScale(0.5, 0.5)
    centro.BackgroundColor3 = accent
    centro.BackgroundTransparency = 0.55
    centro.BorderSizePixel = 0
    centro.ZIndex = 0
    centro.Parent = frame
    local cc = Instance.new("UICorner", centro)
    cc.CornerRadius = UDim.new(1, 0)

    return frame
end

function makeHoldButton(parent, simbolo, anchor, posicion, accent, registro, alPresionar, alSoltar)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(FLY_BTN, FLY_BTN)
    b.AnchorPoint = anchor
    b.Position = posicion
    b.BackgroundColor3 = accent
    b.BackgroundTransparency = 0.08
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBold
    b.TextSize = 20
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = simbolo
    b.Parent = parent
    local c = Instance.new("UICorner", b)
    c.CornerRadius = UDim.new(0, 12)
    local borde = Instance.new("UIStroke", b)
    borde.Color = Color3.fromRGB(255, 255, 255)
    borde.Thickness = 1
    borde.Transparency = 0.7

    local sostenido = false
    local function esClick(i)
        return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
    end
    local function pintar(activo)
        if activo then
            b.BackgroundColor3 = accent:Lerp(Color3.new(1, 1, 1), 0.45)
            b.BackgroundTransparency = 0.02
            borde.Transparency = 0.15
        else
            b.BackgroundColor3 = accent
            b.BackgroundTransparency = 0.08
            borde.Transparency = 0.7
        end
    end
    local function soltar()
        if not sostenido then return end
        sostenido = false
        alSoltar()
        pintar(false)
    end
    local function reset()
        sostenido = false
        alSoltar()
        pintar(false)
    end

    b.InputBegan:Connect(function(i)
        if not esClick(i) or sostenido then return end
        sostenido = true
        alPresionar()
        pintar(true)
    end)
    b.InputEnded:Connect(function(i)
        if esClick(i) then soltar() end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if esClick(i) then soltar() end
    end)

    table.insert(registro, reset)
    return b
end

flyMoveFrame = makeFlyPanel(150, 150, UDim2.new(0, 16, 0.5, -75), FLY_ACCENT)
makeHoldButton(flyMoveFrame, "▲", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.f = true end, function() flyInput.f = false end)
makeHoldButton(flyMoveFrame, "◀", Vector2.new(0, 0.5), UDim2.new(0, FLY_PAD, 0.5, 0), FLY_ACCENT, flyButtons,
    function() flyInput.l = true end, function() flyInput.l = false end)
makeHoldButton(flyMoveFrame, "▶", Vector2.new(1, 0.5), UDim2.new(1, -FLY_PAD, 0.5, 0), FLY_ACCENT, flyButtons,
    function() flyInput.r = true end, function() flyInput.r = false end)
makeHoldButton(flyMoveFrame, "▼", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.b = true end, function() flyInput.b = false end)

flyVertFrame = makeFlyPanel(62, 150, UDim2.new(0, 174, 0.5, -75), FLY_ACCENT)
makeHoldButton(flyVertFrame, "⬆", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.u = true end, function() flyInput.u = false end)
makeHoldButton(flyVertFrame, "⬇", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -FLY_PAD), FLY_ACCENT, flyButtons,
    function() flyInput.d = true end, function() flyInput.d = false end)

function flySetCollisions(state)
    local char = player.Character
    if not char then return end
    if state then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                if flySavedCollide[p] == nil then flySavedCollide[p] = p.CanCollide end
                p.CanCollide = false
            end
        end
    else
        for p, v in pairs(flySavedCollide) do
            if p.Parent then pcall(function() p.CanCollide = v end) end
        end
        table.clear(flySavedCollide)
    end
end

player.CharacterAdded:Connect(function()
    table.clear(flySavedCollide)
end)

function flyStop()
    if not flyEnabled then return end
    flyEnabled = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    for k in pairs(flyInput) do flyInput[k] = false end
    resetBotones(flyButtons)
    flySetCollisions(false)
    if flyMoveFrame then flyMoveFrame.Visible = false end
    if flyVertFrame then flyVertFrame.Visible = false end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.PlatformStand = false end) end
end

function flyStart()
    if flyEnabled then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    flyEnabled = true
    for k in pairs(flyInput) do flyInput[k] = false end
    resetBotones(flyButtons)
    flySetCollisions(true)
    pcall(function() hum.PlatformStand = true end)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    flyMoveFrame.Visible = true
    flyVertFrame.Visible = true

    flyConn = RunService.RenderStepped:Connect(function(dt)
        if not flyEnabled then return end
        local c = player.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if not r or not h or h.Health <= 0 then flyStop() return end

        local cam = workspace.CurrentCamera
        local move = Vector3.zero

        if flyInput.f or UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if flyInput.b or UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if flyInput.r or UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if flyInput.l or UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end

        if not (flyInput.f or flyInput.b or flyInput.l or flyInput.r) then
            local stick = h.MoveDirection
            if stick.Magnitude > 0.05 then
                move += Vector3.new(stick.X, 0, stick.Z)
            end
        end

        if flyInput.u or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if flyInput.d or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

        if move.Magnitude > 0.05 then
            local mult = UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) and 2 or 1
            r.CFrame = r.CFrame + move.Unit * flySpeed * mult * dt
        end

        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        if not h.PlatformStand then h.PlatformStand = true end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end)
end

player.CharacterAdded:Connect(function()
    if flyEnabled then
        task.spawn(function()
            task.wait(0.6)
            if flyEnabled then flyStart() end
        end)
    end
end)

-- ================= SPEED (solo CFrame) =================
speedOriginalWalk = setmetatable({}, { __mode = "k" })

function speedRestaurar(char)
    char = char or player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local original = speedOriginalWalk[char]
    if hum then pcall(function() hum.WalkSpeed = original or 16 end) end
    speedOriginalWalk[char] = nil
end

RunService.Heartbeat:Connect(function(dt)
    if not speedEnabled then return end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end
    if flyEnabled or hum.PlatformStand then return end

    if speedOriginalWalk[char] == nil then speedOriginalWalk[char] = hum.WalkSpeed end
    if hum.WalkSpeed ~= speedOriginalWalk[char] then
        hum.WalkSpeed = speedOriginalWalk[char]
    end

    local objetivo = speedValue
    if speedVariacion then
        speedVarTimer = speedVarTimer + dt
        if speedVarTimer >= 0.9 then
            speedVarTimer = 0
            speedVarActual = (math.random() * 2 - 1) * 1.5
        end
        objetivo = math.max(16, speedValue + speedVarActual)
    end

    local dir = hum.MoveDirection
    if dir.Magnitude > 0.1 then
        local extra = math.max(0, objetivo - hum.WalkSpeed)
        if extra > 0 then
            local paso = Vector3.new(dir.X, 0, dir.Z).Unit * extra * dt
            hrp.CFrame = hrp.CFrame + paso
        end
    end
end)

player.CharacterAdded:Connect(function(char)
    speedOriginalWalk[char] = nil
    speedVarActual = 0
    speedVarTimer = 0
end)

Tabs.Inicio:Section({ Title = "Aviso de Actualización", Icon = "solar:bell-bing-bold" })

Tabs.Inicio:Paragraph({
    Title = "Actualización A L E X",
    Desc = "• Gráfico Beta calibrado para evitar brillos quemados.\n• Solucionado el paso directo al menú al elegir Gráfico Beta.\n• Modo Arcoíris activo en ESP junto con tonos suaves."
})

Tabs.Inicio:Section({ Title = "Perfil del Jugador", Icon = "solar:user-bold" })

execName = "Desconocido"
pcall(function() execName = identifyexecutor and identifyexecutor() or "Desconocido" end)

Tabs.Inicio:Paragraph({
    Title = "Usuario: " .. player.DisplayName,
    Desc = "Usuario: @" .. player.Name .. "\nID: " .. player.UserId .. "\nEdad de la cuenta: " .. player.AccountAge .. " días",
    Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=420&h=420",
    ImageSize = 48
})

Tabs.Inicio:Paragraph({ Title = "Sistema", Desc = "Ejecutor actual: " .. execName })

Tabs.Inicio:Paragraph({ Title = "Creador", Desc = "TikTok: alex@11" })

Tabs.Inicio:Section({ Title = "Información del Servidor", Icon = "solar:server-bold" })

gameNameStr = "Desconocido"
pcall(function() gameNameStr = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

Tabs.Inicio:Paragraph({
    Title = "Juego Actual",
    Desc = gameNameStr .. "\nPlace ID: " .. game.PlaceId
})

task.wait()

-- ================= PESTAÑA GRAFICO (CON KEY) =================
Tabs.Grafico:Section({ Title = "Acceso con Key", Icon = "solar:key-bold" })

enteredGraphicKey = ""
graficoStatusPara = Tabs.Grafico:Paragraph({
    Title = "Estado: Bloqueado",
    Desc = "Ingresa la key para desbloquear los controles gráficos."
})

Tabs.Grafico:Input({
    Title = "Ingresar Key",
    Placeholder = "Escribe la key aquí...",
    Icon = "solar:lock-password-bold",
    Callback = function(txt)
        enteredGraphicKey = tostring(txt or "")
    end
})

Tabs.Grafico:Button({
    Title = "Verificar Key",
    Icon = "solar:check-circle-bold",
    Variant = "Primary",
    Callback = function()
        local cleanKey = enteredGraphicKey:gsub("^%s+", ""):gsub("%s+$", "")
        if cleanKey == GRAPHIC_KEY then
            graficoKeyUnlocked = true
            graficoStatusPara:Set({
                Title = "Estado: Desbloqueado",
                Desc = "Key correcta. Usa los botones de abajo para controlar los gráficos."
            })
            notify("A L E X", "Key correcta. Pestaña Grafico desbloqueada.")
        else
            notify("A L E X", "Key incorrecta.")
        end
    end
})

Tabs.Grafico:Space()
Tabs.Grafico:Divider()
Tabs.Grafico:Space()
Tabs.Grafico:Section({ Title = "Controles Gráficos Ultra 2", Icon = "solar:sun-bold" })

Tabs.Grafico:Button({
    Title = "Desactivar Gráficos Ultra",
    Desc = "Apaga los efectos y ajustes Ultra 2 manteniendo la base.",
    Icon = "solar:eye-closed-bold",
    Callback = function()
        if not graficoKeyUnlocked then
            notify("A L E X", "Primero ingresa la key válida.")
            return
        end
        ultra2Enabled = false
        realisticLightEnabled = false
        configureBreeze(false)
        indoorFillLight.Enabled = false
        for _, child in ipairs(Lighting:GetChildren()) do
            if string.find(child.Name, "DuelosU2_") then child:Destroy() end
        end
        restoreAllParts()
        notify("A L E X", "Gráficos Ultra desactivados.")
    end
})

Tabs.Grafico:Button({
    Title = "Activar Gráficos Ultra",
    Desc = "Aplica el Gráfico Beta con atmósfera, materiales y efectos en armas.",
    Icon = "solar:sun-bold",
    Variant = "Primary",
    Callback = function()
        if not graficoKeyUnlocked then
            notify("A L E X", "Primero ingresa la key válida.")
            return
        end
        applyUltra2Graphics()
        notify("A L E X", "Gráficos Ultra activados.")
    end
})

Tabs.Grafico:Button({
    Title = "Activar / Desactivar Iluminación",
    Desc = "Alterna la iluminación realista en zonas cerradas.",
    Icon = "solar:lamp-bold",
    Callback = function()
        if not graficoKeyUnlocked then
            notify("A L E X", "Primero ingresa la key válida.")
            return
        end
        if not ultra2Enabled then
            applyUltra2Graphics()
        end
        realisticLightEnabled = not realisticLightEnabled
        syncIndoorRealisticLight()
        notify("A L E X", realisticLightEnabled and "Iluminación realista: ON" or "Iluminación realista: OFF")
    end
})

Tabs.Grafico:Button({
    Title = "Volver a Gráficos Originales",
    Desc = "Restaura la iluminación y materiales originales del juego.",
    Icon = "solar:refresh-circle-bold",
    Variant = "Danger",
    Callback = function()
        if not graficoKeyUnlocked then
            notify("A L E X", "Primero ingresa la key válida.")
            return
        end
        restoreOriginalGraphics()
        notify("A L E X", "Gráficos originales restaurados.")
    end
})

Tabs.Aim:Section({ Title = "Auto Shoot", Icon = "solar:target-bold" })

UIElements.TogAutoShoot = Tabs.Aim:Toggle({
    Title = "Auto Shoot (Normal - Cabeza/Torso)",
    Desc = "Dispara automáticamente al torso o cabeza sin fallar.",
    Callback = function(Value)
        autoShootEnabled = Value
        if not Value and not autoShootAgresivoEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.TogAutoShootAgr = Tabs.Aim:Toggle({
    Title = "Auto Shoot (Agresivo - Hitbox Completa)",
    Desc = "Dispara a cualquier píxel visible del cuerpo del enemigo.",
    Callback = function(Value)
        autoShootAgresivoEnabled = Value
        if not Value and not autoShootEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.DropAutoShootPart = Tabs.Aim:Dropdown({
    Title = "Target: Parte del cuerpo",
    Values = { "Cabeza", "Torso", "Cuerpo Completo" },
    Value = "Cabeza",
    Callback = function(Value) autoShootTargetPart = Value end
})

equipGunEnabled = false

UIElements.TogEquipGun = Tabs.Aim:Toggle({
    Title = "Equipar pistola",
    Desc = "Equipa rápidamente la pistola.",
    Value = false,
    Callback = function(Value)
        equipGunEnabled = Value
    end
})

task.spawn(function()
    local gunRayParams = RaycastParams.new()
    gunRayParams.FilterType = Enum.RaycastFilterType.Exclude

    while task.wait(0.1) do
        if not equipGunEnabled then continue end
        if not IsInMatchStrict() then continue end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        if hum.Health <= 0 then continue end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not hrp then continue end
        local originPos = head and head.Position or hrp.Position

        local hayEnemigoVisible = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and esEnemigoValido(p) then
                local pChar = p.Character
                if pChar then
                    local targetPart = pChar:FindFirstChild("Head")
                        or pChar:FindFirstChild("UpperTorso")
                        or pChar:FindFirstChild("Torso")
                        or pChar:FindFirstChild("HumanoidRootPart")
                    if targetPart and targetPart:IsA("BasePart") then
                        gunRayParams.FilterDescendantsInstances = { char, pChar }
                        local result = workspace:Raycast(originPos, targetPart.Position - originPos, gunRayParams)
                        if not result and IsInMatchStrict() then
                            hayEnemigoVisible = true
                            break
                        end
                    end
                end
            end
        end

        if not hayEnemigoVisible then continue end

        local pistola = obtenerPistola()
        if not pistola then continue end

        char = player.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        pistola = obtenerPistola()
        if not pistola then continue end

        if pistola.Parent ~= char then
            pcall(function() hum:EquipTool(pistola) end)
        end

        task.wait(0.35)

        char = player.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if char and hum then
            pcall(function() hum:UnequipTools() end)
        end

        task.wait(1.9)
    end
end)

Tabs.Aim:Space()
Tabs.Aim:Divider()
Tabs.Aim:Space()

Tabs.Aim:Section({ Title = "Silent Aim + Fov", Icon = "solar:radar-bold" })

UIElements.TogSilentAimManual = Tabs.Aim:Toggle({
    Title = "Silent Aim",
    Desc = "Redirige las balas al enemigo.",
    Callback = function(Value)
        silentAimManualEnabled = Value
        if not Value and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.DropSilentAimPart = Tabs.Aim:Dropdown({
    Title = "Target: Parte del cuerpo",
    Values = { "Cabeza", "Torso", "Cuerpo Completo" },
    Value = "Cabeza",
    Callback = function(Value) silentAimTargetPart = Value end
})

UIElements.TogSilentAimFOV = Tabs.Aim:Toggle({
    Title = "Silent Aim (Con FOV)",
    Desc = "Igual que el Silent Aim, pero solo afecta a los enemigos dentro del círculo.",
    Callback = function(Value)
        silentAimFovEnabled = Value
        if not Value and not silentAimManualEnabled and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.TogShowFOV = Tabs.Aim:Toggle({
    Title = "Mostrar Círculo FOV",
    Desc = "Dibuja un círculo en pantalla.",
    Callback = function(Value) fovVisiblePreference = Value end
})

UIElements.SliFOVSize = Tabs.Aim:Slider({
    Title = "Tamaño del FOV",
    Step = 1,
    Value = { Min = 10, Max = 800, Default = 120 },
    Callback = function(v) fovRadius = v end
})

getgenv().NexvyrTargetPart = nil

oldNamecall = nil
if hookmetamethod and getnamecallmethod and checkcaller then
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and getgenv().NexvyrTargetPart then
            if method == "Raycast" and self == workspace then
                local target = getgenv().NexvyrTargetPart
                if target and target.Parent then
                    local origin, direction, p3 = ...
                    if typeof(direction) == "Vector3" and direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (origin - cameraOrigin).Magnitude >= 1 then
                            local newDir = (target.Position - origin).Unit * 5000
                            return oldNamecall(self, origin, newDir, p3)
                        end
                    end
                else
                    getgenv().NexvyrTargetPart = nil
                end
            elseif self == workspace and typeof(method) == "string" and method:sub(1, 13) == "FindPartOnRay" then
                local target = getgenv().NexvyrTargetPart
                if target and target.Parent then
                    local ray, p2, p3, p4 = ...
                    if typeof(ray) == "Ray" and ray.Direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (ray.Origin - cameraOrigin).Magnitude >= 1 then
                            local newRay = Ray.new(ray.Origin, (target.Position - ray.Origin).Unit * 5000)
                            return oldNamecall(self, newRay, p2, p3, p4)
                        end
                    end
                else
                    getgenv().NexvyrTargetPart = nil
                end
            end
        end
        return oldNamecall(self, ...)
    end)
else
    warn("Hook de raycast no disponible en este entorno.")
end

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (autoShootEnabled or autoShootAgresivoEnabled) and not estaEnLobby() then
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local arma = char:FindFirstChildOfClass("Tool")
            if not arma or not arma:FindFirstChild("Handle") then
                getgenv().NexvyrTargetPart = nil
                continue
            end
            if esCuchillo(arma) then
                getgenv().NexvyrTargetPart = nil
                continue
            end
            local closestTargetPart = nil
            local shortestDistance = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and isEnemy(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        params.FilterDescendantsInstances = { char, p.Character }
                        local function ProcesarParte(part)
                            local dist = (part.Position - myPos).Magnitude
                            if dist < shortestDistance then
                                local size = part.Size
                                local offsets = {
                                    Vector3.new(0, 0, 0),
                                    Vector3.new(0, size.Y / 2.1, 0),
                                    Vector3.new(0, -size.Y / 2.1, 0)
                                }
                                local isVisible = false
                                for _, offset in ipairs(offsets) do
                                    if not workspace:Raycast(headPos, (part.CFrame * offset) - headPos, params) then
                                        isVisible = true
                                        break
                                    end
                                end
                                if isVisible then
                                    shortestDistance = dist
                                    closestTargetPart = part
                                end
                            end
                        end
                        if autoShootAgresivoEnabled then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                    ProcesarParte(part)
                                end
                            end
                        elseif autoShootTargetPart == "Cabeza" then
                            local head = p.Character:FindFirstChild("Head")
                            if head and head:IsA("BasePart") then ProcesarParte(head) end
                        elseif autoShootTargetPart == "Torso" then
                            local partesClave = { "UpperTorso", "Torso", "HumanoidRootPart" }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA("BasePart") then ProcesarParte(part) end
                            end
                        elseif autoShootTargetPart == "Cuerpo Completo" then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                    ProcesarParte(part)
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().NexvyrTargetPart = closestTargetPart
                pcall(function()
                    arma:Activate()
                    task.delay(0.05, function()
                        if arma.Parent == char then arma:Deactivate() end
                    end)
                end)
                task.wait(0.2)
            else
                getgenv().NexvyrTargetPart = nil
            end
        end
    end
end)

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (silentAimManualEnabled or silentAimFovEnabled) and not estaEnLobby() then
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local closestTargetPart = nil
            local shortestDistToCenter = math.huge
            local shortestDistanceFisica = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and isEnemy(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        local partesAEscanear = {}
                        if silentAimTargetPart == "Cabeza" then
                            local head = p.Character:FindFirstChild("Head")
                            if head then table.insert(partesAEscanear, head) end
                        elseif silentAimTargetPart == "Torso" then
                            local partesClave = { "UpperTorso", "Torso", "HumanoidRootPart" }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA("BasePart") then table.insert(partesAEscanear, part) end
                            end
                        elseif silentAimTargetPart == "Cuerpo Completo" then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then table.insert(partesAEscanear, part) end
                            end
                        end
                        params.FilterDescendantsInstances = { char, p.Character }
                        for _, part in ipairs(partesAEscanear) do
                            local distFisica = (part.Position - myPos).Magnitude
                            local pos2D, onScreen = camera:WorldToViewportPoint(part.Position)
                            local distToCenter = (Vector2.new(pos2D.X, pos2D.Y) - Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)).Magnitude
                            local pasaFiltro = false
                            if silentAimFovEnabled then
                                if onScreen and distToCenter <= fovRadius and distToCenter < shortestDistToCenter then pasaFiltro = true end
                            elseif silentAimManualEnabled then
                                if distFisica < shortestDistanceFisica then pasaFiltro = true end
                            end
                            if pasaFiltro then
                                local raycastResult = workspace:Raycast(headPos, part.Position - headPos, params)
                                if not raycastResult then
                                    if silentAimFovEnabled then
                                        shortestDistToCenter = distToCenter; closestTargetPart = part
                                    else
                                        shortestDistanceFisica = distFisica; closestTargetPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().NexvyrTargetPart = closestTargetPart
            else
                if not autoShootEnabled and not autoShootAgresivoEnabled then
                    getgenv().NexvyrTargetPart = nil
                end
            end
        end
    end
end)

-- ================= UI FLY =================
Tabs.Fly:Section({ Title = "Vuelo", Icon = "solar:rocket-bold" })

UIElements.TogFly = Tabs.Fly:Toggle({
    Title = "Activar Fly",
    Desc = "Te permite volar libremente. El fly ya atraviesa paredes por su cuenta.",
    Value = false,
    Callback = function(v)
        if v then flyStart() else flyStop() end
    end
})

Tabs.Fly:Keybind({
    Title = "Tecla Fly",
    Desc = "Tecla para activar/desactivar el Fly",
    Value = Keybinds.ToggleFly,
    Callback = function(k) Keybinds.ToggleFly = k end
})

Tabs.Fly:Slider({
    Title = "Velocidad de vuelo",
    Desc = "Qué tan rápido te mueves",
    Step = 1,
    Value = { Min = 10, Max = 300, Default = 55 },
    Callback = function(v) flySpeed = v end
})

Tabs.Fly:Space()
Tabs.Fly:Paragraph({ Title = "Controles", Desc = "Panel izquierdo: adelante / atrás / lados\nPanel derecho: subir / bajar\nLos botones se iluminan al mantenerlos\nTambién sirve WASD + Espacio/Shift con teclado\nAlt = x2 de velocidad\nArrastra desde el centro del panel para moverlo" })

-- ================= UI SPEED =================
Tabs.Speed:Section({ Title = "Speed", Icon = "solar:walking-bold" })

UIElements.TogSpeed = Tabs.Speed:Toggle({
    Title = "Activar Speed",
    Desc = "Modo CFrame: pasitos extra sin tocar tu WalkSpeed.",
    Value = false,
    Callback = function(v)
        speedEnabled = v
        if not v then speedRestaurar() end
    end
})

Tabs.Speed:Slider({
    Title = "Velocidad",
    Desc = "22-30 es lo recomendado",
    Step = 1,
    Value = { Min = 16, Max = 60, Default = 26 },
    Callback = function(v) speedValue = v end
})

Tabs.Speed:Toggle({
    Title = "Variación aleatoria",
    Desc = "La velocidad oscila ±1.5 para que no sea un número fijo.",
    Value = true,
    Callback = function(v)
        speedVariacion = v
        speedVarActual = 0
    end
})

Tabs.Speed:Button({
    Title = "Restaurar velocidad",
    Desc = "Devuelve la velocidad original.",
    Icon = "solar:refresh-circle-bold",
    Variant = "Danger",
    Callback = function()
        speedRestaurar()
        notify("A L E X", "Velocidad restaurada.")
    end
})

-- ================= UI KILL ALL =================
Tabs.KillAll:Section({ Title = "Kill All", Icon = "solar:danger-triangle-bold" })

UIElements.TogKillAll = Tabs.KillAll:Toggle({
    Title = "Kill All",
    Desc = "Fase beta",
    Value = false,
    Callback = function(Value)
        KillAllEnabled = Value
        if Value then
            KillAllInstance:Start()
        else
            KillAllInstance:Stop()
        end
    end
})

Tabs.KillAll:Keybind({
    Title = "Tecla Kill All",
    Desc = "Tecla para activar/desactivar Kill All",
    Value = Keybinds.ToggleKillAll,
    Callback = function(k)
        Keybinds.ToggleKillAll = k
    end
})

Tabs.KillAll:Slider({
    Title = "Vibración",
    Desc = "Vibración corta mientras se acerca (0 = sin vibración)",
    Step = 0.05,
    Value = { Min = 0.0, Max = 3.0, Default = 0.8 },
    Callback = function(v) KILLALL_JITTER_AMPLITUDE = v end
})

Tabs.KillAll:Slider({
    Title = "Radio de Activación",
    Desc = "Distancia en la que se pega al enemigo",
    Step = 0.5,
    Value = { Min = 2.75, Max = 9.0, Default = 5.0 },
    Callback = function(v) KILLALL_TRIGGER_RADIUS = v end
})

Tabs.KillAll:Slider({
    Title = "Distancia máxima de objetivo",
    Desc = "Hasta dónde busca enemigos",
    Step = 10,
    Value = { Min = 50, Max = 2000, Default = 400 },
    Callback = function(v) KILLALL_MAX_TARGET_DISTANCE = v end
})

Tabs.KillAll:Slider({
    Title = "Velocidad de recorrido",
    Desc = "Qué tan rápido viaja al enemigo (bajar = más seguro contra ban)",
    Step = 1,
    Value = { Min = 15, Max = 80, Default = 30 },
    Callback = function(v) KILLALL_MOVE_SPEED = v end
})

Tabs.KillAll:Slider({
    Title = "Velocidad de corte",
    Desc = "Intervalo entre cuchillazos (menor = más rápido)",
    Step = 0.05,
    Value = { Min = 0.15, Max = 0.8, Default = 0.3 },
    Callback = function(v) KILLALL_SWING_INTERVAL = v end
})

Tabs.KillAll:Toggle({
    Title = "Priorizar mira",
    Desc = "Ataca primero al que tengas apuntando.",
    Value = false,
    Callback = function(v) KILLALL_CROSSHAIR_PRIORITY = v end
})

Tabs.KillAll:Toggle({
    Title = "Solo con cuchillo",
    Desc = "Equipa el cuchillo solo y no ataca si no tienes ninguno.",
    Value = true,
    Callback = function(v) KILLALL_REQUIRE_KNIFE = v end
})

Tabs.KillAll:Toggle({
    Title = "Modo instantáneo",
    Desc = "Se pega al enemigo sin recorrer el mapa. Más rápido pero es lo que más banea.",
    Value = false,
    Callback = function(v) KILLALL_INSTANT_MODE = v end
})

Tabs.KillAll:Space()
Tabs.KillAll:Divider()
Tabs.KillAll:Space()
Tabs.KillAll:Section({ Title = "Hitbox Normal (caja)", Icon = "solar:box-bold" })

Tabs.KillAll:Toggle({
    Title = "Activar Hitbox",
    Desc = "Pone una caja invisible pegada al enemigo. No deforma el cuerpo ni le agranda la cabeza.",
    Value = false,
    Callback = function(Value)
        hitboxEnabled = Value
        if not Value then limpiarHitboxes() end
    end
})

Tabs.KillAll:Toggle({
    Title = "Caja invisible",
    Desc = "Apágalo si quieres ver la caja para calibrar el tamaño.",
    Value = false,
    Callback = function(Value) hitboxInvisible = Value end
})

Tabs.KillAll:Slider({
    Title = "Tamaño de la caja",
    Desc = "4.5 va bien. Más grande = más fácil pero más cantoso.",
    Step = 0.5,
    Value = { Min = 2, Max = 12, Default = 4.5 },
    Callback = function(v) hitboxSize = v end
})

Tabs.KillAll:Colorpicker({
    Title = "Color de la caja",
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(c) hitboxColor = c end
})

Tabs.KillAll:Dropdown({
    Title = "Nombre del hitbox",
    Desc = "Head te da headshots siempre. Cuerpo es lo más neutro.",
    Values = { "Cuerpo", "Head", "UpperTorso", "HumanoidRootPart" },
    Value = "Cuerpo",
    Callback = function(v) hitboxNombre = v end
})

Tabs.KillAll:Space()
Tabs.KillAll:Divider()
Tabs.KillAll:Space()
Tabs.KillAll:Section({ Title = "Hitbox Gigante (misma caja)", Icon = "solar:maximize-square-bold" })

Tabs.KillAll:Toggle({
    Title = "Activar Hitbox Gigante",
    Desc = "Misma caja pero enorme. Si está activa, manda sobre la normal.",
    Value = false,
    Callback = function(Value)
        hitboxBigEnabled = Value
        if not Value then limpiarHitboxes() end
    end
})

Tabs.KillAll:Toggle({
    Title = "Caja gigante invisible",
    Value = false,
    Callback = function(Value) hitboxBigInvisible = Value end
})

Tabs.KillAll:Slider({
    Title = "Tamaño gigante",
    Step = 1,
    Value = { Min = 4, Max = 25, Default = 9 },
    Callback = function(v) hitboxBigSize = v end
})

Tabs.KillAll:Colorpicker({
    Title = "Color de la caja gigante",
    Default = Color3.fromRGB(0, 255, 255),
    Callback = function(c) hitboxBigColor = c end
})

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end

    if input.KeyCode == Enum.KeyCode[Keybinds.ToggleKillAll] then
        KillAllEnabled = not KillAllEnabled
        if UIElements.TogKillAll then
            pcall(function() UIElements.TogKillAll:Set(KillAllEnabled) end)
        end
        if KillAllEnabled then
            KillAllInstance:Start()
        else
            KillAllInstance:Stop()
        end
    end

    if input.KeyCode == Enum.KeyCode[Keybinds.ToggleFly] then
        if flyEnabled then flyStop() else flyStart() end
        if UIElements.TogFly then
            pcall(function() UIElements.TogFly:Set(flyEnabled) end)
        end
    end
end)

Tabs.RachaFarm:Section({ Title = "Auto Teleport Main/Alt", Icon = "solar:map-arrow-square-bold" })

autoTPMainToggle, autoTPAltToggle = nil, nil

autoTPMainToggle = Tabs.RachaFarm:Toggle({
    Title = "Auto Teleport (Main)",
    Desc = "Te teletransporta a la plataforma Main. Se desactiva si activás Alt.",
    Value = false,
    Callback = function(value)
        if value then
            AutoTeleportMainAltInstance.ActiveRole = "Main"
            if autoTPAltToggle then pcall(function() autoTPAltToggle:Set(false) end) end
            AutoTeleportMainAltInstance:Stop()
            AutoTeleportMainAltInstance:Start()
        else
            if AutoTeleportMainAltInstance.ActiveRole == "Main" then
                AutoTeleportMainAltInstance.ActiveRole = nil
                AutoTeleportMainAltInstance:Stop()
            end
        end
    end
})

autoTPAltToggle = Tabs.RachaFarm:Toggle({
    Title = "Auto Teleport (Alt)",
    Desc = "Te teletransporta a la plataforma Alt. Se desactiva si activás Main.",
    Value = false,
    Callback = function(value)
        if value then
            AutoTeleportMainAltInstance.ActiveRole = "Alt"
            if autoTPMainToggle then pcall(function() autoTPMainToggle:Set(false) end) end
            AutoTeleportMainAltInstance:Stop()
            AutoTeleportMainAltInstance:Start()
        else
            if AutoTeleportMainAltInstance.ActiveRole == "Alt" then
                AutoTeleportMainAltInstance.ActiveRole = nil
                AutoTeleportMainAltInstance:Stop()
            end
        end
    end
})

Tabs.RachaFarm:Dropdown({
    Title = "Tipo de Duelo",
    Values = { "1v1", "2v2", "3v3", "4v4" },
    Value = "1v1",
    Callback = function(value)
        if PadZoneConfig["Right Platforms"][value] then AutoTeleportMainAltInstance.DuelType = value
        else AutoTeleportMainAltInstance.DuelType = "1v1" end
        AutoTeleportMainAltInstance:Kick()
    end
})

Tabs.RachaFarm:Dropdown({
    Title = "Fila de Plataformas",
    Values = { "Right Platforms", "Left Platforms" },
    Value = "Right Platforms",
    Callback = function(value)
        if PadZoneConfig[value] then AutoTeleportMainAltInstance.PlatformRow = value
        else AutoTeleportMainAltInstance.PlatformRow = "Right Platforms" end
        AutoTeleportMainAltInstance:Kick()
    end
})

-- ================= ESP MEJORADO (MISMA PARTIDA + ARCOÍRIS + ESTILO LIMPIO) =================
Tabs.Vis:Section({ Title = "Configuración de ESP", Icon = "solar:eye-bold" })

UIElements.TogEsp = Tabs.Vis:Toggle({
    Title = "ESP Jugadores",
    Desc = "Solo muestra enemigos de tu misma partida.",
    Callback = function(s) espEnabled = s end
})

UIElements.TogEspLines = Tabs.Vis:Toggle({
    Title = "Líneas suaves",
    Desc = "Líneas discretas hacia enemigos en partida.",
    Value = false,
    Callback = function(s) espLinesEnabled = s end
})

UIElements.TogEspBoxes = Tabs.Vis:Toggle({
    Title = "Cajas limpias",
    Desc = "Marco fino y discreto alrededor del enemigo.",
    Value = false,
    Callback = function(s) espBoxesEnabled = s end
})

UIElements.TogVisFOV = Tabs.Vis:Toggle({
    Title = "FOV",
    Desc = "Muestra el círculo FOV con el mismo tono.",
    Value = false,
    Callback = function(s)
        fovVisiblePreference = s
        if UIElements.TogShowFOV then pcall(function() UIElements.TogShowFOV:Set(s) end) end
    end
})

UIElements.DropVisualColor = Tabs.Vis:Dropdown({
    Title = "Tono (Líneas, Cajas y FOV)",
    Desc = "Tonos suaves o Arcoíris para no saturar la pantalla.",
    Values = { "Suave", "Rosa", "Rojo", "Arcoiris" },
    Value = "Suave",
    Callback = function(mode)
        visualColorMode = mode
        visualCurrentColor = getVisualColor()
    end
})

Tabs.Vis:Space()
Tabs.Vis:Divider()
Tabs.Vis:Space()
Tabs.Vis:Section({ Title = "Filtros de ESP", Icon = "solar:filter-bold" })

UIElements.TogEspGl = Tabs.Vis:Toggle({
    Title = "Contorno sutil",
    Desc = "Resalta el borde del enemigo sin tapar su modelo.",
    Value = true,
    Callback = function(s) espSettings.Glow = s end
})

local ATRIBUTOS_PARTIDA = { "Game", "Match", "Map", "Arena", "Round", "Room", "InstanceId", "ServerMatch" }

function mismaPartidaConJugador(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end
    if not IsInMatchStrict() then return false end

    local myChar = player.Character
    local theirChar = targetPlayer.Character
    if not myChar or not theirChar then return false end

    for _, attr in ipairs(ATRIBUTOS_PARTIDA) do
        local myVal = player:GetAttribute(attr)
        local theirVal = targetPlayer:GetAttribute(attr)
        if myVal == nil then myVal = myChar:GetAttribute(attr) end
        if theirVal == nil then theirVal = theirChar:GetAttribute(attr) end

        if myVal ~= nil and myVal ~= "" and theirVal ~= nil and theirVal ~= "" then
            if tostring(myVal) ~= tostring(theirVal) then
                return false
            end
        elseif (myVal ~= nil and myVal ~= "") ~= (theirVal ~= nil and theirVal ~= "") then
            return false
        end
    end

    local myLobby = player:GetAttribute("InLobby")
    local theirLobby = targetPlayer:GetAttribute("InLobby")
    if myLobby == false and theirLobby == true then
        return false
    end

    return true
end

function esObjetivoValidoESP(targetPlayer)
    if not mismaPartidaConJugador(targetPlayer) then return false end
    if not isEnemy(targetPlayer) then return false end

    local char = targetPlayer.Character
    if not char or serverDeadCharacters[char] == true then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not hum or hum.Health <= 0 or not hrp or not head then return false end
    if char:FindFirstChildOfClass("ForceField") then return false end

    if targetPlayer.Team then
        local tName = string.lower(targetPlayer.Team.Name)
        if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
            return false
        end
    end

    return true
end

activeESPs = {}
MAX_ESP_DISTANCE = 600

serverDeadCharacters = setmetatable({}, { __mode = "k" })

function cleanESP(targetPlayer)
    if activeESPs[targetPlayer] then
        if activeESPs[targetPlayer].Highlight then
            pcall(function() activeESPs[targetPlayer].Highlight:Destroy() end)
        end
        activeESPs[targetPlayer] = nil
    end
end

function WatchServerDeath(char)
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then return end

        if hum.Health <= 0 then
            serverDeadCharacters[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then cleanESP(p) end
            return
        end

        hum.Died:Connect(function()
            serverDeadCharacters[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then cleanESP(p) end
        end)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        if p.Character then WatchServerDeath(p.Character) end
        p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        if p.Character then WatchServerDeath(p.Character) end
        p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end)
    end
end)

visOverlayGui = Instance.new("ScreenGui")
visOverlayGui.Name = "AlexVisOverlayGui"
visOverlayGui.ResetOnSpawn = false
visOverlayGui.IgnoreGuiInset = true
visOverlayGui.DisplayOrder = 997
visOverlayGui.Parent = player:WaitForChild("PlayerGui")

fovRingFrame = Instance.new("Frame")
fovRingFrame.Name = "AlexFOVRing"
fovRingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovRingFrame.BackgroundTransparency = 1
fovRingFrame.BorderSizePixel = 0
fovRingFrame.Visible = false
fovRingFrame.Parent = visOverlayGui

fovRingCorner = Instance.new("UICorner", fovRingFrame)
fovRingCorner.CornerRadius = UDim.new(1, 0)

fovRingStroke = Instance.new("UIStroke", fovRingFrame)
fovRingStroke.Thickness = 1.2
fovRingStroke.Transparency = 0.25

uiLines = {}
uiBoxes = {}

function getOrCreateLine(p)
    if not uiLines[p] then
        local f = Instance.new("Frame")
        f.Name = "Line_" .. p.Name
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BorderSizePixel = 0
        f.BackgroundTransparency = 0.35
        f.Visible = false
        f.Parent = visOverlayGui
        uiLines[p] = f
    end
    return uiLines[p]
end

function getOrCreateBox(p)
    if not uiBoxes[p] then
        local sq = Instance.new("Frame")
        sq.Name = "Box_" .. p.Name
        sq.BackgroundTransparency = 1
        sq.BorderSizePixel = 0
        sq.Visible = false
        sq.Parent = visOverlayGui

        local cr = Instance.new("UICorner", sq)
        cr.CornerRadius = UDim.new(0, 4)

        local st = Instance.new("UIStroke", sq)
        st.Thickness = 1.2
        st.Transparency = 0.2
        uiBoxes[p] = sq
    end
    return uiBoxes[p]
end

function hidePlayerVisuals(p)
    if uiLines[p] then uiLines[p].Visible = false end
    if uiBoxes[p] then uiBoxes[p].Visible = false end
end

function destroyPlayerVisuals(p)
    if uiLines[p] then pcall(function() uiLines[p]:Destroy() end) uiLines[p] = nil end
    if uiBoxes[p] then pcall(function() uiBoxes[p]:Destroy() end) uiBoxes[p] = nil end
end

task.spawn(function()
    while task.wait(0.15) do
        local col = getVisualColor()
        if espEnabled and IsInMatchStrict() then
            local myChar = player.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            local myPos = myRoot and myRoot.Position

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player then
                    local char = p.Character
                    if esObjetivoValidoESP(p) and char then
                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        local dist = (myPos and hrp) and (hrp.Position - myPos).Magnitude or 0
                        if dist <= MAX_ESP_DISTANCE then
                            if activeESPs[p] and activeESPs[p].Char ~= char then
                                cleanESP(p)
                            end
                            if not activeESPs[p] then
                                local highlight = Instance.new("Highlight")
                                highlight.Name = p.Name .. "_Glow"
                                highlight.FillColor = col
                                highlight.FillTransparency = 0.92
                                highlight.OutlineTransparency = 0.22
                                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                highlight.Adornee = char
                                highlight.Parent = espFolder
                                activeESPs[p] = { Highlight = highlight, Char = char }
                            end
                            local espObj = activeESPs[p]
                            if espObj.Highlight.Enabled ~= espSettings.Glow then
                                espObj.Highlight.Enabled = espSettings.Glow
                            end
                            espObj.Highlight.OutlineColor = col
                            espObj.Highlight.FillColor = col
                        else
                            cleanESP(p)
                        end
                    else
                        cleanESP(p)
                    end
                end
            end
        else
            for _, p in ipairs(Players:GetPlayers()) do
                cleanESP(p)
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    visualCurrentColor = getVisualColor()
    local col = visualCurrentColor
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

    if fovVisiblePreference then
        local diameter = math.max(16, fovRadius * 2)
        fovRingFrame.Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2)
        fovRingFrame.Size = UDim2.fromOffset(diameter, diameter)
        fovRingStroke.Color = col
        fovRingFrame.Visible = true
    else
        fovRingFrame.Visible = false
    end

    local myChar = player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myPos = myRoot and myRoot.Position
    local originScreen = Vector2.new(vp.X / 2, vp.Y - 12)

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local char = p.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            local dist = (myPos and hrp) and (hrp.Position - myPos).Magnitude or 0

            if esObjetivoValidoESP(p) and hrp and head and cam and dist <= MAX_ESP_DISTANCE then
                local rootPos, rootVis = cam:WorldToViewportPoint(hrp.Position)
                local topPos = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.7, 0))
                local botPos = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.0, 0))

                if rootVis and rootPos.Z > 0 then
                    local targetPt = Vector2.new(rootPos.X, botPos.Y)

                    if espLinesEnabled then
                        local ln = getOrCreateLine(p)
                        local diff = targetPt - originScreen
                        local len = math.max(2, diff.Magnitude)
                        local ang = math.atan2(diff.Y, diff.X)
                        local mid = (originScreen + targetPt) / 2
                        ln.Size = UDim2.fromOffset(len, 1)
                        ln.Position = UDim2.fromOffset(mid.X, mid.Y)
                        ln.Rotation = math.deg(ang)
                        ln.BackgroundColor3 = col
                        ln.Visible = true
                    elseif uiLines[p] then
                        uiLines[p].Visible = false
                    end

                    if espBoxesEnabled then
                        local boxH = math.clamp(math.abs(botPos.Y - topPos.Y), 16, 520)
                        local boxW = math.clamp(boxH * 0.54, 12, 360)
                        local x0 = rootPos.X - boxW / 2
                        local y0 = math.min(topPos.Y, botPos.Y)
                        local sq = getOrCreateBox(p)
                        sq.Position = UDim2.fromOffset(x0, y0)
                        sq.Size = UDim2.fromOffset(boxW, boxH)
                        local st = sq:FindFirstChildOfClass("UIStroke")
                        if st then st.Color = col end
                        sq.Visible = true
                    elseif uiBoxes[p] then
                        uiBoxes[p].Visible = false
                    end
                else
                    hidePlayerVisuals(p)
                end
            else
                hidePlayerVisuals(p)
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    cleanESP(p)
    destroyPlayerVisuals(p)
end)

Tabs.Farm:Section({ Title = "Farmeo de Evento", Icon = "solar:gift-bold" })

getgenv().AutoEventFarm = false
Networking = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
RemoteFarm = Networking and Networking:FindFirstChild("RE/Events/CollectEventSpawnable")

Tabs.Farm:Toggle({
    Title = "Auto Farmear Evento",
    Callback = function(s)
        getgenv().AutoEventFarm = s
        if s then
            task.spawn(function()
                while getgenv().AutoEventFarm do
                    pcall(function()
                        if RemoteFarm then RemoteFarm:FireServer()
                        else
                            Networking = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
                            RemoteFarm = Networking and Networking:FindFirstChild("RE/Events/CollectEventSpawnable")
                        end
                    end)
                    local char = player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local container = workspace:FindFirstChild("SpawnablesClient")
                        if container then
                            for _, obj in ipairs(container:GetChildren()) do
                                if not getgenv().AutoEventFarm then break end
                                local touchPart = obj:FindFirstChild("Touch")
                                if touchPart then
                                    pcall(function()
                                        firetouchinterest(hrp, touchPart, 0)
                                        firetouchinterest(hrp, touchPart, 1)
                                    end)
                                end
                            end
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end
    end
})

animationData = {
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

function clearAllAnimations()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    end
    task.wait(0.1)
end

function applyCustomAnims(customData)
    if not customData then return end
    local char = player.Character
    if not char then return end
    clearAllAnimations()
    local animate = char:FindFirstChild("Animate")
    if not animate then return end

    if not misAnimacionesOriginales then
        local function getAnim(folderName, animName)
            local folder = animate:FindFirstChild(folderName)
            if folder then
                local anim = folder:FindFirstChild(animName)
                if anim and anim:IsA("Animation") then
                    local idStr = anim.AnimationId:match("%d+")
                    if idStr then return tonumber(idStr) end
                end
            end
            return nil
        end
        misAnimacionesOriginales = {
            Idle = getAnim("idle", "Animation1") or 507766666,
            Idle2 = getAnim("idle", "Animation2") or 507766951,
            Walk = getAnim("walk", "WalkAnim") or 507777826,
            Run = getAnim("run", "RunAnim") or 507767714,
            Jump = getAnim("jump", "JumpAnim") or 507765000,
            Climb = getAnim("climb", "ClimbAnim") or 507765644,
            Fall = getAnim("fall", "FallAnim") or 507767968,
            Swim = getAnim("swim", "Swim") or 507784897,
            SwimIdle = getAnim("swimidle", "SwimIdle") or 507785072
        }
    end

    animate.Disabled = true
    task.wait(0.1)

    local function updateAnimation(folderName, animName, animId)
        if not animId then return end
        local folder = animate:FindFirstChild(folderName)
        if folder then
            local anim = folder:FindFirstChild(animName)
            if anim and anim:IsA("Animation") then
                anim.AnimationId = "rbxassetid://" .. tostring(animId)
            end
        end
    end

    updateAnimation("idle", "Animation1", customData.Idle)
    updateAnimation("idle", "Animation2", customData.Idle2 or customData.Idle)
    updateAnimation("walk", "WalkAnim", customData.Walk)
    updateAnimation("run", "RunAnim", customData.Run)
    updateAnimation("jump", "JumpAnim", customData.Jump)
    updateAnimation("climb", "ClimbAnim", customData.Climb)
    updateAnimation("fall", "FallAnim", customData.Fall)
    updateAnimation("swim", "Swim", customData.Swim)
    updateAnimation("swimidle", "SwimIdle", customData.SwimIdle or customData.Swim)

    task.wait(0.1)
    animate.Disabled = false

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Landed)
        task.wait(0.05)
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end

task.spawn(function()
    while task.wait(0.2) do
        local char = player.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then continue end
        if hum.Health <= 0 then continue end
        if hum.MoveDirection.Magnitude >= 0.1 then continue end

        local animate = char:FindFirstChild("Animate")
        if not animate then continue end

        local walkIds = {}
        local walkFolder = animate:FindFirstChild("walk")
        local runFolder = animate:FindFirstChild("run")
        if walkFolder then
            for _, anim in ipairs(walkFolder:GetChildren()) do
                if anim:IsA("Animation") then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end
        if runFolder then
            for _, anim in ipairs(runFolder:GetChildren()) do
                if anim:IsA("Animation") then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end

        if #walkIds == 0 then continue end

        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if track.Animation and table.find(walkIds, track.Animation.AnimationId) then
                    track:Stop(0)
                end
            end
        end
    end
end)

player.CharacterAdded:Connect(function()
    if animacionActualActiva then
        task.spawn(function()
            task.wait(0.8)
            applyCustomAnims(animacionActualActiva)
        end)
    end
end)

animList = {"Ninguno"}
for name, _ in pairs(animationData) do table.insert(animList, name) end
table.sort(animList)

Tabs.Animaciones:Section({Title = "Paquetes Completos", Icon = "solar:folder-with-files-bold"})

selectedBundleCompleto = "Ninguno"
Tabs.Animaciones:Dropdown({ Title = "Elegir Paquete", Values = animList, Value = "Ninguno", Callback = function(Value) selectedBundleCompleto = Value end })

Tabs.Animaciones:Button({
    Title = "Aplicar Paquete Completo",
    Callback = function()
        if selectedBundleCompleto == "Ninguno" then return end
        task.spawn(function()
            animacionActualActiva = animationData[selectedBundleCompleto]
            applyCustomAnims(animacionActualActiva)
        end)
    end
})

Tabs.Animaciones:Button({
    Title = "Restaurar Default",
    Callback = function()
        task.spawn(function()
            local defaultAnims = misAnimacionesOriginales or {
                Idle = 507766666, Idle2 = 507766951, Walk = 507777826, Run = 507767714,
                Jump = 507765000, Climb = 507765644, Fall = 507767968, Swim = 507784897, SwimIdle = 507785072
            }
            animacionActualActiva = nil
            applyCustomAnims(defaultAnims)
        end)
    end
})

Tabs.Animaciones:Space()
Tabs.Animaciones:Divider()
Tabs.Animaciones:Space()
Tabs.Animaciones:Section({Title = "Mezclador de Animaciones", Icon = "solar:layers-bold"})

mixParts = { Idle = "Ninguno", Walk = "Ninguno", Run = "Ninguno", Jump = "Ninguno", Fall = "Ninguno", Climb = "Ninguno", Swim = "Ninguno" }

Tabs.Animaciones:Dropdown({Title = "Reposo", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Idle = Value end})
Tabs.Animaciones:Dropdown({Title = "Caminar", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Walk = Value end})
Tabs.Animaciones:Dropdown({Title = "Correr", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Run = Value end})
Tabs.Animaciones:Dropdown({Title = "Saltar", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Jump = Value end})
Tabs.Animaciones:Dropdown({Title = "Caer", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Fall = Value end})
Tabs.Animaciones:Dropdown({Title = "Escalar", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Climb = Value end})

Tabs.Animaciones:Button({
    Title = "Combinar y Aplicar",
    Callback = function()
        task.spawn(function()
            local customMix = {}
            if mixParts.Idle ~= "Ninguno" then
                customMix.Idle = animationData[mixParts.Idle].Idle
                customMix.Idle2 = animationData[mixParts.Idle].Idle2
            end
            if mixParts.Walk ~= "Ninguno" then customMix.Walk = animationData[mixParts.Walk].Walk end
            if mixParts.Run ~= "Ninguno" then customMix.Run = animationData[mixParts.Run].Run end
            if mixParts.Jump ~= "Ninguno" then customMix.Jump = animationData[mixParts.Jump].Jump end
            if mixParts.Fall ~= "Ninguno" then customMix.Fall = animationData[mixParts.Fall].Fall end
            if mixParts.Climb ~= "Ninguno" then customMix.Climb = animationData[mixParts.Climb].Climb end
            local hasValues = false
            for _, v in pairs(customMix) do if v then hasValues = true break end end
            if hasValues then
                animacionActualActiva = customMix
                applyCustomAnims(animacionActualActiva)
            end
        end)
    end
})

Tabs.Owners:Section({ Title = "CREADOR OFICIAL", Icon = "solar:crown-bold" })

ownersPara = Tabs.Owners:Paragraph({
    Title = "<b>A L E X</b>",
    Desc = "<font color='#FFD700'><b>[OWNER]</b></font> <b>TikTok: alex@11</b>\nTodos los créditos para alex@11"
})

Tabs.Owners:Section({ Title = "NOTAS", Icon = "solar:document-text-bold" })

notesPara = Tabs.Owners:Paragraph({
    Title = "MENSAJE DEL OWNER",
    Desc = "Script personalizado por alex@11 en TikTok. Gracias por usar A L E X."
})

Tabs.Guardado:Section({ Title = "Gestor de Configs", Icon = "solar:diskette-bold" })

configFolder = "AlexHub_Configs_WindUI"
if isfolder and not isfolder(configFolder) then pcall(function() makefolder(configFolder) end) end

availableConfigs = { "Ninguna" }
selectedConfig = "Ninguna"
customConfigName = ""

configDropdown = Tabs.Guardado:Dropdown({
    Title = "Seleccionar Configuración",
    Values = availableConfigs,
    Value = "Ninguna",
    Callback = function(Value) selectedConfig = Value end
})

function refreshConfigs()
    local list = {}
    if listfiles then
        pcall(function()
            for _, file in ipairs(listfiles(configFolder)) do
                if file:match("%.json$") then
                    local name = file:match("([^/\\]+)%.json$")
                    if name then table.insert(list, name) end
                end
            end
        end)
    end
    if #list == 0 then table.insert(list, "Ninguna") end
    pcall(function()
        configDropdown:Refresh(list)
        if selectedConfig == "Ninguna" or not table.find(list, selectedConfig) then
            configDropdown:Select(list[1])
            selectedConfig = list[1]
        end
    end)
end

Tabs.Guardado:Button({ Title = "Actualizar Lista", Icon = "solar:refresh-bold", Variant = "Secondary", Callback = function() refreshConfigs(); notify("A L E X", "Lista actualizada.") end })
Tabs.Guardado:Input({ Title = "Nombre para Guardar", Placeholder = "Ej: Config 1, Config 2...", Icon = "solar:text-field-bold", Callback = function(Text) customConfigName = Text end })

deleteConfirmPending = false
deleteConfirmTime = 0

Tabs.Guardado:Button({
    Title = "Eliminar todos los guardados",
    Desc = "Borra TODAS las configuraciones guardadas permanentemente.",
    Icon = "solar:trash-bin-trash-bold",
    Variant = "Danger",
    Callback = function()
        local now = os.clock()
        if deleteConfirmPending and (now - deleteConfirmTime) < 4 then
            deleteConfirmPending = false
            if listfiles then
                pcall(function()
                    for _, file in ipairs(listfiles(configFolder)) do
                        if file:match("%.json$") then
                            pcall(function() delfile(file) end)
                        end
                    end
                end)
            end
            refreshConfigs()
            notify("A L E X", "Configuraciones eliminadas.")
        else
            deleteConfirmPending = true
            deleteConfirmTime = now
            notify("A L E X", "¿Seguro? Presiona de nuevo para confirmar.")
        end
    end
})

function secureLoadToggle(element, val)
    if not element or val == nil then return end
    pcall(function() element:Set(val) end)
end

Tabs.Guardado:Button({
    Title = "Guardar Configuración",
    Icon = "solar:diskette-bold",
    Variant = "Primary",
    Callback = function()
        local finalName = customConfigName:gsub("[^%w%s%-]", "")
        if finalName == "" then finalName = selectedConfig end
        if finalName == "" or finalName == "Ninguna" then
            notify("A L E X", "Escribe un nombre para guardar.")
            return
        end
        local path = configFolder .. "/" .. finalName .. ".json"
        local configData = {
            ConfigName = finalName,
            Toggles = {
                ["Auto Shoot"] = autoShootEnabled,
                ["Auto Shoot Agresivo"] = autoShootAgresivoEnabled,
                ["Equipar pistola"] = equipGunEnabled,
                ["Silent Aim (Manual)"] = silentAimManualEnabled,
                ["Silent Aim (FOV)"] = silentAimFovEnabled,
                ["Mostrar Círculo FOV"] = fovVisiblePreference,
                ["ESP Jugadores"] = espEnabled,
                ["ESP Lineas"] = espLinesEnabled,
                ["ESP Cajas"] = espBoxesEnabled,
                ["ESP Glow"] = espSettings.Glow,
                ["Kill All"] = KillAllEnabled,
                ["Hitbox Activar"] = hitboxEnabled,
                ["Hitbox Invisible"] = hitboxInvisible,
                ["Hitbox Grande"] = hitboxBigEnabled,
                ["Hitbox Grande Invisible"] = hitboxBigInvisible,
                ["Team Check"] = teamCheckEnabled,
                ["Fly"] = flyEnabled,
                ["Speed"] = speedEnabled,
                ["Speed Variacion"] = speedVariacion,
                ["KillAll Instant"] = KILLALL_INSTANT_MODE,
                ["KillAll Solo Cuchillo"] = KILLALL_REQUIRE_KNIFE,
                ["KillAll Priorizar Mira"] = KILLALL_CROSSHAIR_PRIORITY
            },
            Sliders = {
                ["Tamaño del FOV"] = fovRadius,
                ["Tamaño de Hitbox"] = hitboxSize,
                ["Tamaño Hitbox Grande"] = hitboxBigSize,
                ["Velocidad Fly"] = flySpeed,
                ["Velocidad Speed"] = speedValue,
                ["KillAll Distancia Max"] = KILLALL_MAX_TARGET_DISTANCE,
                ["KillAll Swing"] = KILLALL_SWING_INTERVAL,
                ["KillAll Recorrido"] = KILLALL_MOVE_SPEED
            },
            Colors = {
                ["Color de Hitbox"] = {R = hitboxColor.R, G = hitboxColor.G, B = hitboxColor.B},
                ["Color de Hitbox Grande"] = {R = hitboxBigColor.R, G = hitboxBigColor.G, B = hitboxBigColor.B}
            },
            Extras = {
                ["Parte Silent Aim"] = silentAimTargetPart,
                ["Nombre Hitbox"] = hitboxNombre,
                ["Modo Color Visual"] = visualColorMode
            }
        }
        if writefile then
            local sEncode, encodedData = pcall(function() return HttpService:JSONEncode(configData) end)
            if sEncode then
                pcall(function() writefile(path, encodedData) end)
                notify("A L E X", "Guardado como: " .. finalName)
                refreshConfigs()
                pcall(function() configDropdown:Select(finalName) end)
            else
                notify("A L E X", "Error interno al procesar los datos.")
            end
        else
            notify("A L E X", "Tu ejecutor no soporta guardar archivos.")
        end
    end
})

Tabs.Guardado:Button({
    Title = "Cargar Configuración",
    Icon = "solar:folder-open-bold",
    Variant = "Primary",
    Callback = function()
        if selectedConfig == "Ninguna" or selectedConfig == "" then
            notify("A L E X", "No hay ninguna configuración seleccionada.")
            return
        end
        local path = configFolder .. "/" .. selectedConfig .. ".json"
        if isfile and isfile(path) then
            local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
            if success and type(decoded) == "table" then
                if decoded.Toggles then
                    if decoded.Toggles["Auto Shoot"] ~= nil then autoShootEnabled = decoded.Toggles["Auto Shoot"] secureLoadToggle(UIElements.TogAutoShoot, autoShootEnabled) end
                    if decoded.Toggles["Auto Shoot Agresivo"] ~= nil then autoShootAgresivoEnabled = decoded.Toggles["Auto Shoot Agresivo"] secureLoadToggle(UIElements.TogAutoShootAgr, autoShootAgresivoEnabled) end
                    if decoded.Toggles["Equipar pistola"] ~= nil then equipGunEnabled = decoded.Toggles["Equipar pistola"] secureLoadToggle(UIElements.TogEquipGun, equipGunEnabled) end
                    if decoded.Toggles["Silent Aim (Manual)"] ~= nil then silentAimManualEnabled = decoded.Toggles["Silent Aim (Manual)"] secureLoadToggle(UIElements.TogSilentAimManual, silentAimManualEnabled) end
                    if decoded.Toggles["Silent Aim (FOV)"] ~= nil then silentAimFovEnabled = decoded.Toggles["Silent Aim (FOV)"] secureLoadToggle(UIElements.TogSilentAimFOV, silentAimFovEnabled) end
                    if decoded.Toggles["Mostrar Círculo FOV"] ~= nil then
                        fovVisiblePreference = decoded.Toggles["Mostrar Círculo FOV"]
                        secureLoadToggle(UIElements.TogShowFOV, fovVisiblePreference)
                        secureLoadToggle(UIElements.TogVisFOV, fovVisiblePreference)
                    end
                    if decoded.Toggles["ESP Jugadores"] ~= nil then espEnabled = decoded.Toggles["ESP Jugadores"] secureLoadToggle(UIElements.TogEsp, espEnabled) end
                    if decoded.Toggles["ESP Lineas"] ~= nil then espLinesEnabled = decoded.Toggles["ESP Lineas"] secureLoadToggle(UIElements.TogEspLines, espLinesEnabled) end
                    if decoded.Toggles["ESP Cajas"] ~= nil then espBoxesEnabled = decoded.Toggles["ESP Cajas"] secureLoadToggle(UIElements.TogEspBoxes, espBoxesEnabled) end
                    if decoded.Toggles["ESP Glow"] ~= nil then espSettings.Glow = decoded.Toggles["ESP Glow"] secureLoadToggle(UIElements.TogEspGl, espSettings.Glow) end
                    if decoded.Toggles["Kill All"] ~= nil then
                        KillAllEnabled = decoded.Toggles["Kill All"]
                        secureLoadToggle(UIElements.TogKillAll, KillAllEnabled)
                    end
                    if decoded.Toggles["Hitbox Activar"] ~= nil then hitboxEnabled = decoded.Toggles["Hitbox Activar"] end
                    if decoded.Toggles["Hitbox Invisible"] ~= nil then hitboxInvisible = decoded.Toggles["Hitbox Invisible"] end
                    if decoded.Toggles["Hitbox Grande"] ~= nil then hitboxBigEnabled = decoded.Toggles["Hitbox Grande"] end
                    if decoded.Toggles["Hitbox Grande Invisible"] ~= nil then hitboxBigInvisible = decoded.Toggles["Hitbox Grande Invisible"] end
                    if decoded.Toggles["Team Check"] ~= nil then teamCheckEnabled = decoded.Toggles["Team Check"] end
                    if decoded.Toggles["KillAll Instant"] ~= nil then KILLALL_INSTANT_MODE = decoded.Toggles["KillAll Instant"] end
                    if decoded.Toggles["KillAll Solo Cuchillo"] ~= nil then KILLALL_REQUIRE_KNIFE = decoded.Toggles["KillAll Solo Cuchillo"] end
                    if decoded.Toggles["KillAll Priorizar Mira"] ~= nil then KILLALL_CROSSHAIR_PRIORITY = decoded.Toggles["KillAll Priorizar Mira"] end
                    if decoded.Toggles["Fly"] ~= nil then
                        if decoded.Toggles["Fly"] then flyStart() else flyStop() end
                        secureLoadToggle(UIElements.TogFly, decoded.Toggles["Fly"])
                    end
                    if decoded.Toggles["Speed"] ~= nil then
                        speedEnabled = decoded.Toggles["Speed"]
                        secureLoadToggle(UIElements.TogSpeed, speedEnabled)
                        if not speedEnabled then speedRestaurar() end
                    end
                    if decoded.Toggles["Speed Variacion"] ~= nil then speedVariacion = decoded.Toggles["Speed Variacion"] end
                end
                if decoded.Sliders then
                    if decoded.Sliders["Tamaño del FOV"] ~= nil then fovRadius = decoded.Sliders["Tamaño del FOV"] secureLoadToggle(UIElements.SliFOVSize, fovRadius) end
                    if decoded.Sliders["Tamaño de Hitbox"] ~= nil then hitboxSize = decoded.Sliders["Tamaño de Hitbox"] end
                    if decoded.Sliders["Tamaño Hitbox Grande"] ~= nil then hitboxBigSize = decoded.Sliders["Tamaño Hitbox Grande"] end
                    if decoded.Sliders["Velocidad Fly"] ~= nil then flySpeed = decoded.Sliders["Velocidad Fly"] end
                    if decoded.Sliders["Velocidad Speed"] ~= nil then speedValue = decoded.Sliders["Velocidad Speed"] end
                    if decoded.Sliders["KillAll Distancia Max"] ~= nil then KILLALL_MAX_TARGET_DISTANCE = decoded.Sliders["KillAll Distancia Max"] end
                    if decoded.Sliders["KillAll Swing"] ~= nil then KILLALL_SWING_INTERVAL = decoded.Sliders["KillAll Swing"] end
                    if decoded.Sliders["KillAll Recorrido"] ~= nil then KILLALL_MOVE_SPEED = decoded.Sliders["KillAll Recorrido"] end
                end
                if decoded.Colors then
                    if decoded.Colors["Color de Hitbox"] then
                        hitboxColor = Color3.new(decoded.Colors["Color de Hitbox"].R, decoded.Colors["Color de Hitbox"].G, decoded.Colors["Color de Hitbox"].B)
                    end
                    if decoded.Colors["Color de Hitbox Grande"] then
                        hitboxBigColor = Color3.new(decoded.Colors["Color de Hitbox Grande"].R, decoded.Colors["Color de Hitbox Grande"].G, decoded.Colors["Color de Hitbox Grande"].B)
                    end
                end
                if decoded.Extras then
                    if decoded.Extras["Parte Silent Aim"] then
                        silentAimTargetPart = decoded.Extras["Parte Silent Aim"]
                        if UIElements.DropSilentAimPart then pcall(function() UIElements.DropSilentAimPart:Select(silentAimTargetPart) end) end
                    end
                    if decoded.Extras["Nombre Hitbox"] then hitboxNombre = decoded.Extras["Nombre Hitbox"] end
                    if decoded.Extras["Modo Color Visual"] then
                        visualColorMode = decoded.Extras["Modo Color Visual"]
                        if UIElements.DropVisualColor then pcall(function() UIElements.DropVisualColor:Select(visualColorMode) end) end
                    end
                end
                notify("A L E X", "'" .. selectedConfig .. "' cargada con éxito.")
            else
                notify("A L E X", "Error al leer el archivo.")
            end
        else
            notify("A L E X", "La configuración no existe.")
        end
    end
})

task.spawn(function()
    task.wait(1)
    refreshConfigs()
end)

notify("A L E X", "Cargado correctamente • TikTok: alex@11")
