-- ClockClient: Sistem Waktu Realtime & Penyesuaian Jam In-Game (Client-side)
-- Fitur:
-- 1. Default: Sinkronisasi 1:1 dengan waktu nyata di wilayah / IP perangkat masing-masing pemain (WIB, WITA, WIT, dll).
-- 2. Kustomisasi Waktu: Pemain dapat mengklik jam digital di atas layar untuk membuka panel pengaturan waktu.
-- 3. Preset 1-Klik: Siang (12:00), Senja (17:45), Malam Konser (22:00), Fajar (06:00), atau Kembali ke Waktu Nyata.
-- 4. Slider Waktu: Pemain bebas menggeser jam ke waktu mana pun (00:00 - 23:59).
-- 5. Berjalan Realtime 1:1: Waktu terus berjalan maju secara 1:1 (1 menit nyata = 1 menit di game) dari waktu yang dipilih!
-- 6. Switch Cuaca Hujan & Langit Mendung Bertahap (Creator Store Assets):
--    - Transisi ON Berproses: Awan mendung berkumpul perlahan -> Rintik-rintik gerimis turun -> Hujan deras lebat.
--    - Transisi OFF Berproses: Hujan deras mereda menjadi gerimis -> Rintik berhenti -> Mendung menipis & langit cerah kembali.
--    - Efek Kabut / Misty Foggy: Muncul kabut sejuk realistis yang menyelimuti area saat hujan dan menipis saat cerah.
--    - Pop-up Peringatan Performa: Konfirmasi Ya/Tidak saat menyalakan switch hujan, dilengkapi opsi "Jangan tampilkan lagi".
--    - Persistensi Pengaturan: Pengaturan tersimpan ke server DataStore agar tidak reset saat keluar game.

if not game:IsLoaded() then game.Loaded:Wait() end

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- Helper Matematika Lerp untuk Angka
local function lerpNum(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Remotes Persistensi Pengaturan dari ReplicatedStorage
local saveSettingsRemote = ReplicatedStorage:WaitForChild("SaveUserSettingsRemote", 10)
local getSettingsFunc = ReplicatedStorage:WaitForChild("GetUserSettingsFunction", 10)

local function saveUserSetting(key, val)
	if saveSettingsRemote then
		pcall(function()
			saveSettingsRemote:FireServer({ [key] = val })
		end)
	end
end

-- ===== 1. DETEKSI ZONA WILAYAH & TIMEZONE PEMAIN =====
local function getRegionTimezoneInfo()
	local localTime = DateTime.now():ToLocalTime()
	local universalTime = DateTime.now():ToUniversalTime()

	local localSec = localTime.Hour * 3600 + localTime.Minute * 60 + localTime.Second
	local utcSec = universalTime.Hour * 3600 + universalTime.Minute * 60 + universalTime.Second
	local diffSec = localSec - utcSec

	if localTime.Day > universalTime.Day or (localTime.Day == 1 and universalTime.Day > 25) then
		diffSec = diffSec + 86400
	elseif localTime.Day < universalTime.Day or (universalTime.Day == 1 and localTime.Day > 25) then
		diffSec = diffSec - 86400
	end

	local offsetHours = math.round((diffSec / 3600) * 2) / 2

	local countryCode = ""
	pcall(function()
		countryCode = LocalizationService:GetCountryRegionCode()
	end)

	local sysLocale = string.lower(LocalizationService.SystemLocaleId or "")
	local isIndonesia = (countryCode == "ID") or (string.find(sysLocale, "id") ~= nil)

	local tzName = ""
	if isIndonesia then
		if offsetHours == 7 then
			tzName = "WIB"
		elseif offsetHours == 8 then
			tzName = "WITA"
		elseif offsetHours == 9 then
			tzName = "WIT"
		else
			local sign = offsetHours >= 0 and "+" or ""
			tzName = string.format("UTC%s%d", sign, offsetHours)
		end
	else
		if offsetHours == 8 then
			tzName = "SGT/WITA"
		elseif offsetHours == 9 then
			tzName = "JST/KST"
		elseif offsetHours == 0 then
			tzName = "GMT"
		elseif offsetHours == 1 then
			tzName = "CET/BST"
		elseif offsetHours == -5 then
			tzName = "EST"
		elseif offsetHours == -8 then
			tzName = "PST"
		else
			local sign = offsetHours >= 0 and "+" or ""
			tzName = string.format("UTC%s%.1f", sign, offsetHours):gsub("%.0", "")
		end
	end

	return tzName, offsetHours, countryCode
end

local tzLabelText, utcOffset, detectedCountry = getRegionTimezoneInfo()

-- ===== 2. STATE WAKTU REALTIME & KUSTOM =====
local isCustomTime = false
local customBaseHour = 22.0
local customSetTime = os.clock()

local function setCustomTime(decHour, silent)
	isCustomTime = true
	customBaseHour = (decHour % 24)
	customSetTime = os.clock()
	if not silent then
		saveUserSetting("isCustomTime", true)
		saveUserSetting("customHour", customBaseHour)
	end
end

local function resetToRealtime(silent)
	isCustomTime = false
	if not silent then
		saveUserSetting("isCustomTime", false)
	end
end

-- ===== 3. PALET PENCAHAYAAN REALISTIS SEPANJANG HARI =====
local NIGHT   = {amb = Color3.fromRGB(25, 25, 45),   out = Color3.fromRGB(45, 45, 85),    atm = Color3.fromRGB(60, 60, 110),   bright = 0.5}
local SUNRISE = {amb = Color3.fromRGB(120, 90, 80),  out = Color3.fromRGB(200, 140, 110), atm = Color3.fromRGB(255, 170, 130), bright = 1.5}
local DAY     = {amb = Color3.fromRGB(140, 140, 140),out = Color3.fromRGB(160, 160, 160), atm = Color3.fromRGB(200, 220, 255), bright = 2.5}
local SUNSET  = {amb = Color3.fromRGB(130, 80, 70),  out = Color3.fromRGB(220, 120, 80),  atm = Color3.fromRGB(255, 140, 90),  bright = 1.5}

local KEYS = {
	{0, NIGHT}, {5, NIGHT}, {6.5, SUNRISE}, {9, DAY},
	{16.5, DAY}, {18, SUNSET}, {19.5, NIGHT}, {24, NIGHT},
}

local function sample(t)
	for i = 1, #KEYS - 1 do
		local t1, a = KEYS[i][1], KEYS[i][2]
		local t2, b = KEYS[i + 1][1], KEYS[i + 1][2]
		if t >= t1 and t <= t2 then
			local k = (t - t1) / (t2 - t1)
			return a.amb:Lerp(b.amb, k), a.out:Lerp(b.out, k), a.atm:Lerp(b.atm, k), a.bright + (b.bright - a.bright) * k
		end
	end
	return NIGHT.amb, NIGHT.out, NIGHT.atm, NIGHT.bright
end

local WEATHER = {
	Clear  = {light = 1,    cover = 0.25, density = 0.2, haze = 0,   temp = 2,  rain = 0},
	Cloudy = {light = 0.75, cover = 0.75, density = 0.4, haze = 1.5, temp = -1, rain = 0},
	Rain   = {light = 0.48, cover = 0.96, density = 0.92, haze = 2.8, temp = -4, rain = 280},
}
local cur = table.clone(WEATHER.Clear)

local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmo.Parent = Lighting
local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
clouds.Parent = workspace.Terrain

-- ===== 4. CREATOR STORE ASSETS: SKYBOX, AUDIO & RAIN PARTICLES =====
local DEFAULT_SKY = {
	Bk = "rbxassetid://6444884337",
	Dn = "rbxassetid://6444884785",
	Ft = "rbxassetid://6444884337",
	Lf = "rbxassetid://6444884337",
	Rt = "rbxassetid://6444884337",
	Up = "rbxassetid://6412503613",
	Sun = 0,
	Moon = 22,
}
local OVERCAST_SKY = {
	Bk = "rbxassetid://18936235559",
	Dn = "rbxassetid://18936236027",
	Ft = "rbxassetid://18936232233",
	Lf = "rbxassetid://18936231282",
	Rt = "rbxassetid://18936230285",
	Up = "rbxassetid://18936234543",
	Sun = 0,
	Moon = 0,
}

local currentSky = Lighting:FindFirstChildOfClass("Sky")
if not currentSky then
	currentSky = Instance.new("Sky")
	currentSky.Parent = Lighting
end

local function applyOvercastSky(isOvercast)
	local target = isOvercast and OVERCAST_SKY or DEFAULT_SKY
	currentSky.SkyboxBk = target.Bk
	currentSky.SkyboxDn = target.Dn
	currentSky.SkyboxFt = target.Ft
	currentSky.SkyboxLf = target.Lf
	currentSky.SkyboxRt = target.Rt
	currentSky.SkyboxUp = target.Up
	currentSky.SunAngularSize = target.Sun
	currentSky.MoonAngularSize = target.Moon
end

-- Partikel Rintik Hujan (Jatuh dari atas kamera)
local rainPart = Instance.new("Part")
rainPart.Name = "LocalRainStreaks"
rainPart.Anchored = true
rainPart.CanCollide = false
rainPart.CanQuery = false
rainPart.CanTouch = false
rainPart.Transparency = 1
rainPart.Size = Vector3.new(90, 1, 90)
rainPart.Parent = workspace

local rainStreakEmitter = Instance.new("ParticleEmitter")
rainStreakEmitter.Name = "RainStreak"
rainStreakEmitter.Texture = "rbxassetid://241868005"
rainStreakEmitter.Rate = 0
rainStreakEmitter.Speed = NumberRange.new(-105, -95)
rainStreakEmitter.Lifetime = NumberRange.new(0.9, 1.1)
rainStreakEmitter.EmissionDirection = Enum.NormalId.Top
rainStreakEmitter.Size = NumberSequence.new(2.8)
rainStreakEmitter.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.1),
	NumberSequenceKeypoint.new(1, 0.25)
})
rainStreakEmitter.Color = ColorSequence.new(Color3.fromRGB(220, 235, 255))
rainStreakEmitter.SpreadAngle = Vector2.new(2, 2)
rainStreakEmitter.Parent = rainPart

-- Partikel Cipratan Air Tanah / Splash
local rainSplashPart = Instance.new("Part")
rainSplashPart.Name = "LocalRainSplash"
rainSplashPart.Anchored = true
rainSplashPart.CanCollide = false
rainSplashPart.CanQuery = false
rainSplashPart.CanTouch = false
rainSplashPart.Transparency = 1
rainSplashPart.Size = Vector3.new(70, 1, 70)
rainSplashPart.Parent = workspace

local rainSplashEmitter = Instance.new("ParticleEmitter")
rainSplashEmitter.Name = "RainSplash"
rainSplashEmitter.Texture = "rbxassetid://241576804"
rainSplashEmitter.Rate = 0
rainSplashEmitter.Speed = NumberRange.new(2, 4)
rainSplashEmitter.Acceleration = Vector3.new(0, -32, 0)
rainSplashEmitter.Lifetime = NumberRange.new(0.35, 0.5)
rainSplashEmitter.EmissionDirection = Enum.NormalId.Top
rainSplashEmitter.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.35, 1.2),
	NumberSequenceKeypoint.new(1, 1.4)
})
rainSplashEmitter.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.12, 0.1),
	NumberSequenceKeypoint.new(0.65, 0.65),
	NumberSequenceKeypoint.new(1, 1)
})
rainSplashEmitter.Color = ColorSequence.new(Color3.fromRGB(225, 238, 255))
rainSplashEmitter.SpreadAngle = Vector2.new(15, 15)
rainSplashEmitter.Parent = rainSplashPart

-- Creator Store Sound Effect Hujan
local rainSound = nil
local assetsFolder = ReplicatedStorage:FindFirstChild("RainWeatherAssets")
if assetsFolder and assetsFolder:FindFirstChild("RainLoopSound") then
	rainSound = assetsFolder.RainLoopSound:Clone()
	rainSound.Volume = 0
	rainSound.Looped = true
	rainSound.Parent = SoundService
else
	rainSound = Instance.new("Sound")
	rainSound.Name = "RainLoopSound"
	rainSound.SoundId = "rbxassetid://9112853563"
	rainSound.Looped = true
	rainSound.Volume = 0
	rainSound.Parent = SoundService
end

-- ===== CONTROLLER TRANSISI CUACA BERPROSES / BERTAHAP =====
-- Nilai Numerik untuk Tweening Halus Antar-Fase
local overcastVal = Instance.new("NumberValue")
overcastVal.Name = "OvercastAlpha"
overcastVal.Value = 0
overcastVal.Parent = script

local streakRateVal = Instance.new("NumberValue")
streakRateVal.Name = "StreakRate"
streakRateVal.Value = 0
streakRateVal.Parent = script

local splashRateVal = Instance.new("NumberValue")
splashRateVal.Name = "SplashRate"
splashRateVal.Value = 0
splashRateVal.Parent = script

local soundVolVal = Instance.new("NumberValue")
soundVolVal.Name = "SoundVolume"
soundVolVal.Value = 0
soundVolVal.Parent = script

-- Status Tahapan Cuaca & Preferensi Peringatan Performa
local isRainActive = false
workspace:SetAttribute("RainActive", false)
local weatherStage = "clear"
local currentTransitionId = 0
local doNotShowRainWarning = false

-- ===== 5. UI JAM DIGITAL & PANEL PENGATURAN WAKTU =====
local oldGui = playerGui:FindFirstChild("ClockGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "ClockGui"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.DisplayOrder = 2
gui.Parent = playerGui

-- Kapsul Jam Utama
local clockButton = Instance.new("TextButton")
clockButton.Name = "ClockCapsule"
clockButton.AnchorPoint = Vector2.new(0.5, 0)
clockButton.Position = UDim2.new(0.5, 0, 0, 6)
clockButton.Size = UDim2.fromOffset(260, 34)
clockButton.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
clockButton.BackgroundTransparency = 0.2
clockButton.AutoButtonColor = false
clockButton.Text = ""
clockButton.Parent = gui

local capsuleCorner = Instance.new("UICorner")
capsuleCorner.CornerRadius = UDim.new(1, 0)
capsuleCorner.Parent = clockButton

local stroke = Instance.new("UIStroke")
stroke.Name = "Stroke"
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Thickness = 1.4
stroke.Transparency = 0.3
stroke.Parent = clockButton

local iconLabel = Instance.new("TextLabel")
iconLabel.Name = "WeatherIcon"
iconLabel.BackgroundTransparency = 1
iconLabel.Position = UDim2.new(0, 8, 0, 0)
iconLabel.Size = UDim2.new(0, 24, 1, 0)
iconLabel.Font = Enum.Font.GothamBold
iconLabel.TextSize = 16
iconLabel.Text = "🌙"
iconLabel.Parent = clockButton

local timeLabel = Instance.new("TextLabel")
timeLabel.Name = "TimeDisplay"
timeLabel.BackgroundTransparency = 1
timeLabel.Position = UDim2.new(0, 34, 0, 0)
timeLabel.Size = UDim2.new(0, 105, 1, 0)
timeLabel.Font = Enum.Font.GothamBold
timeLabel.TextSize = 15
timeLabel.TextColor3 = Color3.fromRGB(245, 248, 255)
timeLabel.TextXAlignment = Enum.TextXAlignment.Center
timeLabel.Text = "00:00:00"
timeLabel.Parent = clockButton

local tzLabel = Instance.new("TextLabel")
tzLabel.Name = "TimezoneDisplay"
tzLabel.BackgroundTransparency = 1
tzLabel.Position = UDim2.new(0, 142, 0, 0)
tzLabel.Size = UDim2.new(0, 85, 1, 0)
tzLabel.Font = Enum.Font.GothamBold
tzLabel.TextSize = 11
tzLabel.TextColor3 = Color3.fromRGB(0, 220, 255)
tzLabel.TextXAlignment = Enum.TextXAlignment.Center
tzLabel.Text = tzLabelText
tzLabel.Parent = clockButton

local editHint = Instance.new("TextLabel")
editHint.Name = "EditHint"
editHint.BackgroundTransparency = 1
editHint.Position = UDim2.new(1, -26, 0, 0)
editHint.Size = UDim2.new(0, 22, 1, 0)
editHint.Font = Enum.Font.GothamMedium
editHint.TextSize = 12
editHint.TextColor3 = Color3.fromRGB(150, 180, 220)
editHint.Text = "⚙️"
editHint.Parent = clockButton

local subLabel = Instance.new("TextLabel")
subLabel.Name = "SubInfo"
subLabel.BackgroundTransparency = 1
subLabel.AnchorPoint = Vector2.new(0.5, 0)
subLabel.Position = UDim2.new(0.5, 0, 0, 42)
subLabel.Size = UDim2.fromOffset(280, 14)
subLabel.Font = Enum.Font.GothamMedium
subLabel.TextSize = 10
subLabel.TextColor3 = Color3.fromRGB(180, 200, 225)
subLabel.TextTransparency = 0.4
subLabel.Text = "● Waktu Nyata Lokal (Realtime)"
subLabel.Parent = gui

-- ===== MODAL DIALOG PENGATURAN WAKTU & CUACA =====
local modal = Instance.new("Frame")
modal.Name = "TimeSettingsModal"
modal.AnchorPoint = Vector2.new(0.5, 0)
modal.Position = UDim2.new(0.5, 0, 0, 62)
modal.Size = UDim2.fromOffset(330, 296)
modal.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
modal.BackgroundTransparency = 0.08
modal.BorderSizePixel = 0
modal.Visible = false
modal.ClipsDescendants = true
modal.Parent = gui

local modalCorner = Instance.new("UICorner")
modalCorner.CornerRadius = UDim.new(0, 16)
modalCorner.Parent = modal

local modalStroke = Instance.new("UIStroke")
modalStroke.Color = Color3.fromRGB(0, 220, 255)
modalStroke.Thickness = 1.4
modalStroke.Transparency = 0.35
modalStroke.Parent = modal

-- Header Modal
local modalHeader = Instance.new("Frame")
modalHeader.Name = "Header"
modalHeader.Size = UDim2.new(1, 0, 0, 38)
modalHeader.BackgroundTransparency = 1
modalHeader.Parent = modal

local modalTitle = Instance.new("TextLabel")
modalTitle.Name = "Title"
modalTitle.Position = UDim2.new(0, 14, 0, 0)
modalTitle.Size = UDim2.new(1, -50, 1, 0)
modalTitle.BackgroundTransparency = 1
modalTitle.Font = Enum.Font.GothamBold
modalTitle.TextSize = 13
modalTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
modalTitle.TextXAlignment = Enum.TextXAlignment.Left
modalTitle.Text = "⏰ Atur Waktu Map & Cuaca"
modalTitle.Parent = modalHeader

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.AnchorPoint = Vector2.new(1, 0.5)
closeBtn.Position = UDim2.new(1, -10, 0.5, 0)
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
closeBtn.BackgroundTransparency = 0.3
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(200, 210, 230)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = modalHeader

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

-- Subtitle Info
local modalDesc = Instance.new("TextLabel")
modalDesc.Name = "Description"
modalDesc.Position = UDim2.new(0, 14, 0, 36)
modalDesc.Size = UDim2.new(1, -28, 0, 18)
modalDesc.BackgroundTransparency = 1
modalDesc.Font = Enum.Font.GothamMedium
modalDesc.TextSize = 11
modalDesc.TextColor3 = Color3.fromRGB(160, 180, 205)
modalDesc.TextXAlignment = Enum.TextXAlignment.Left
modalDesc.Text = "Pilih preset, geser slider, atau ketik jam secara manual:"
modalDesc.Parent = modal

-- Preset Buttons Container
local presetContainer = Instance.new("Frame")
presetContainer.Name = "Presets"
presetContainer.Position = UDim2.new(0, 12, 0, 56)
presetContainer.Size = UDim2.new(1, -24, 0, 68)
presetContainer.BackgroundTransparency = 1
presetContainer.Parent = modal

local presetLayout = Instance.new("UIGridLayout")
presetLayout.CellSize = UDim2.new(0, 96, 0, 30)
presetLayout.CellPadding = UDim2.new(0, 8, 0, 6)
presetLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
presetLayout.Parent = presetContainer

local updateSliderDisplay = nil

local function createPresetButton(name, text, hour, isReal)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.BackgroundColor3 = Color3.fromRGB(26, 30, 42)
	btn.BackgroundTransparency = 0.2
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(235, 242, 255)
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamMedium
	btn.AutoButtonColor = true
	btn.Parent = presetContainer

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 8)
	bCorner.Parent = btn

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Color3.fromRGB(60, 70, 95)
	bStroke.Thickness = 1
	bStroke.Transparency = 0.4
	bStroke.Parent = btn

	btn.MouseButton1Click:Connect(function()
		if isReal then
			resetToRealtime(false)
			if updateSliderDisplay then
				local now = DateTime.now():ToLocalTime()
				updateSliderDisplay(now.Hour + (now.Minute / 60))
			end
		else
			setCustomTime(hour, false)
			if updateSliderDisplay then
				updateSliderDisplay(hour)
			end
		end
		bStroke.Color = Color3.fromRGB(0, 220, 255)
		task.delay(0.25, function()
			bStroke.Color = Color3.fromRGB(60, 70, 95)
		end)
	end)
	return btn
end

createPresetButton("BtnDay", "☀️ Siang (12:00)", 12.0, false)
createPresetButton("BtnSunset", "🌇 Senja (17:45)", 17.75, false)
createPresetButton("BtnNight", "🌙 Malam (22:00)", 22.0, false)
createPresetButton("BtnSunrise", "🌅 Fajar (06:00)", 6.0, false)
local realBtn = createPresetButton("BtnReal", "🌍 Realtime (IP)", 0, true)
realBtn.Size = UDim2.new(0, 200, 0, 30)

-- Slider & Input Manual Container
local sliderBox = Instance.new("Frame")
sliderBox.Name = "SliderBox"
sliderBox.Position = UDim2.new(0, 14, 0, 134)
sliderBox.Size = UDim2.new(1, -28, 0, 62)
sliderBox.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
sliderBox.BackgroundTransparency = 0.3
sliderBox.Parent = modal

local sCorner = Instance.new("UICorner")
sCorner.CornerRadius = UDim.new(0, 10)
sCorner.Parent = sliderBox

local sliderTitle = Instance.new("TextLabel")
sliderTitle.Name = "SliderTitle"
sliderTitle.Position = UDim2.new(0, 10, 0, 6)
sliderTitle.Size = UDim2.new(0.55, 0, 0, 22)
sliderTitle.BackgroundTransparency = 1
sliderTitle.Font = Enum.Font.GothamMedium
sliderTitle.TextSize = 11
sliderTitle.TextColor3 = Color3.fromRGB(200, 215, 235)
sliderTitle.TextXAlignment = Enum.TextXAlignment.Left
sliderTitle.Text = "Geser / Ketik Jam:"
sliderTitle.Parent = sliderBox

-- Input Manual Waktu (TextBox di dalam Container Box)
local timeInputContainer = Instance.new("Frame")
timeInputContainer.Name = "TimeInputContainer"
timeInputContainer.AnchorPoint = Vector2.new(1, 0)
timeInputContainer.Position = UDim2.new(1, -10, 0, 6)
timeInputContainer.Size = UDim2.fromOffset(80, 22)
timeInputContainer.BackgroundColor3 = Color3.fromRGB(28, 32, 45)
timeInputContainer.BackgroundTransparency = 0.2
timeInputContainer.Parent = sliderBox

local ticCorner = Instance.new("UICorner")
ticCorner.CornerRadius = UDim.new(0, 6)
ticCorner.Parent = timeInputContainer

local ticStroke = Instance.new("UIStroke")
ticStroke.Name = "Stroke"
ticStroke.Color = Color3.fromRGB(60, 75, 105)
ticStroke.Thickness = 1
ticStroke.Transparency = 0.3
ticStroke.Parent = timeInputContainer

local timeInputBox = Instance.new("TextBox")
timeInputBox.Name = "TimeInputBox"
timeInputBox.Size = UDim2.new(1, 0, 1, 0)
timeInputBox.Position = UDim2.new(0, 0, 0, 0)
timeInputBox.BackgroundTransparency = 1
timeInputBox.Font = Enum.Font.GothamBold
timeInputBox.TextSize = 12
timeInputBox.TextColor3 = Color3.fromRGB(0, 220, 255)
timeInputBox.PlaceholderColor3 = Color3.fromRGB(100, 120, 150)
timeInputBox.PlaceholderText = "JJ:MM"
timeInputBox.Text = "22:00"
timeInputBox.ClearTextOnFocus = false
timeInputBox.Active = true
timeInputBox.Parent = timeInputContainer

-- Slider Track
local track = Instance.new("TextButton")
track.Name = "Track"
track.Position = UDim2.new(0, 10, 0, 36)
track.Size = UDim2.new(1, -20, 0, 8)
track.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
track.BorderSizePixel = 0
track.AutoButtonColor = false
track.Text = ""
track.Parent = sliderBox

local tCorner = Instance.new("UICorner")
tCorner.CornerRadius = UDim.new(1, 0)
tCorner.Parent = track

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.new(0.5, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
fill.BorderSizePixel = 0
fill.Parent = track

local fCorner = Instance.new("UICorner")
fCorner.CornerRadius = UDim.new(1, 0)
fCorner.Parent = fill

local knob = Instance.new("Frame")
knob.Name = "Knob"
knob.AnchorPoint = Vector2.new(0.5, 0.5)
knob.Position = UDim2.new(0.5, 0, 0.5, 0)
knob.Size = UDim2.fromOffset(18, 18)
knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
knob.BorderSizePixel = 0
knob.Parent = track

local kCorner = Instance.new("UICorner")
kCorner.CornerRadius = UDim.new(1, 0)
kCorner.Parent = knob

local isDragging = false
local currentDisplayedHour = 22.0

-- Helper Parser Waktu Manual (Mendukung format "HH:MM", "HH.MM", "HH MM", "HHMM", maupun "HH")
local function parseTimeInput(inputStr)
	if not inputStr or type(inputStr) ~= "string" then return nil end
	local clean = inputStr:match("^%s*(.-)%s*$")
	if clean == "" then return nil end

	local h, m = nil, nil

	-- Format "HH:MM", "H:MM", "HH.MM", "H.MM", "HH MM"
	local p1_h, p1_m = clean:match("^(%d%d?)[%:%s%.]+(%d%d?)$")
	if p1_h and p1_m then
		h = tonumber(p1_h)
		m = tonumber(p1_m)
	end

	-- Format 3 atau 4 digit angka ("1430" -> 14:30, "830" -> 8:30)
	if not h then
		if #clean == 4 and clean:match("^%d%d%d%d$") then
			h = tonumber(clean:sub(1, 2))
			m = tonumber(clean:sub(3, 4))
		elseif #clean == 3 and clean:match("^%d%d%d$") then
			h = tonumber(clean:sub(1, 1))
			m = tonumber(clean:sub(2, 3))
		end
	end

	-- Format hanya jam saja ("14" -> 14:00, "8" -> 08:00)
	if not h and clean:match("^%d%d?$") then
		h = tonumber(clean)
		m = 0
	end

	if h and m and h >= 0 and h <= 23 and m >= 0 and m <= 59 then
		return h, m, h + (m / 60)
	end

	return nil
end

updateSliderDisplay = function(decHour)
	local clamped = math.clamp(decHour, 0, 24)
	local alpha = math.clamp(clamped / 24, 0, 1)
	fill.Size = UDim2.new(alpha, 0, 1, 0)
	knob.Position = UDim2.new(alpha, 0, 0.5, 0)

	local h = math.floor(clamped) % 24
	local m = math.floor((clamped % 1) * 60)
	currentDisplayedHour = clamped

	if not timeInputBox:IsFocused() then
		timeInputBox.Text = string.format("%02d:%02d", h, m)
	end
end

local function updateSliderFromPosition(inputX)
	local trackAbsPos = track.AbsolutePosition.X
	local trackAbsWidth = track.AbsoluteSize.X
	local alpha = math.clamp((inputX - trackAbsPos) / trackAbsWidth, 0, 1)

	fill.Size = UDim2.new(alpha, 0, 1, 0)
	knob.Position = UDim2.new(alpha, 0, 0.5, 0)

	local selectedHour = alpha * 24
	local h = math.floor(selectedHour) % 24
	local m = math.floor((selectedHour % 1) * 60)
	currentDisplayedHour = selectedHour

	if not timeInputBox:IsFocused() then
		timeInputBox.Text = string.format("%02d:%02d", h, m)
	end

	setCustomTime(selectedHour, false)
end

-- Handler Focus Input Manual
timeInputBox.Focused:Connect(function()
	TweenService:Create(ticStroke, TweenInfo.new(0.15), {
		Color = Color3.fromRGB(0, 220, 255),
		Transparency = 0
	}):Play()
end)

timeInputBox.FocusLost:Connect(function(enterPressed)
	TweenService:Create(ticStroke, TweenInfo.new(0.15), {
		Color = Color3.fromRGB(60, 75, 105),
		Transparency = 0.3
	}):Play()

	local text = timeInputBox.Text
	local h, m, decHour = parseTimeInput(text)

	if decHour then
		setCustomTime(decHour, false)
		updateSliderDisplay(decHour)
		timeInputBox.Text = string.format("%02d:%02d", h, m)
	else
		-- Revert jika input tidak valid
		local curH = math.floor(currentDisplayedHour) % 24
		local curM = math.floor((currentDisplayedHour % 1) * 60)
		timeInputBox.Text = string.format("%02d:%02d", curH, curM)
	end
end)

-- Listener Pengaturan Waktu Eksternal / API / Tests
workspace:GetAttributeChangedSignal("SetCustomHour"):Connect(function()
	local h = workspace:GetAttribute("SetCustomHour")
	if h and type(h) == "number" then
		setCustomTime(h, false)
		if updateSliderDisplay then
			updateSliderDisplay(h)
		end
	end
end)

workspace:GetAttributeChangedSignal("ResetToRealtime"):Connect(function()
	if workspace:GetAttribute("ResetToRealtime") == true then
		resetToRealtime(false)
		if updateSliderDisplay then
			local now = DateTime.now():ToLocalTime()
			updateSliderDisplay(now.Hour + (now.Minute / 60))
		end
		workspace:SetAttribute("ResetToRealtime", false)
	end
end)

track.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = true
		updateSliderFromPosition(input.Position.X)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateSliderFromPosition(input.Position.X)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDragging = false
	end
end)

-- ===== 6. SWITCH CUACA HUJAN & LANGIT MENDUNG =====
local rainBox = Instance.new("Frame")
rainBox.Name = "RainWeatherBox"
rainBox.Position = UDim2.new(0, 14, 0, 204)
rainBox.Size = UDim2.new(1, -28, 0, 50)
rainBox.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
rainBox.BackgroundTransparency = 0.3
rainBox.Parent = modal

local rCorner = Instance.new("UICorner")
rCorner.CornerRadius = UDim.new(0, 10)
rCorner.Parent = rainBox

local rStroke = Instance.new("UIStroke")
rStroke.Color = Color3.fromRGB(50, 60, 80)
rStroke.Thickness = 1
rStroke.Transparency = 0.5
rStroke.Parent = rainBox

local rainTitle = Instance.new("TextLabel")
rainTitle.Name = "RainTitle"
rainTitle.Position = UDim2.new(0, 12, 0, 7)
rainTitle.Size = UDim2.new(0.68, 0, 0, 18)
rainTitle.BackgroundTransparency = 1
rainTitle.Font = Enum.Font.GothamBold
rainTitle.TextSize = 12
rainTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
rainTitle.TextXAlignment = Enum.TextXAlignment.Left
rainTitle.Text = "🌧️ Cuaca Hujan, Mendung & Petir"
rainTitle.Parent = rainBox

local rainSub = Instance.new("TextLabel")
rainSub.Name = "RainSubtitle"
rainSub.Position = UDim2.new(0, 12, 0, 26)
rainSub.Size = UDim2.new(0.68, 0, 0, 16)
rainSub.BackgroundTransparency = 1
rainSub.Font = Enum.Font.GothamMedium
rainSub.TextSize = 10
rainSub.TextColor3 = Color3.fromRGB(150, 175, 205)
rainSub.TextXAlignment = Enum.TextXAlignment.Left
rainSub.Text = "Langit mendung, rintik hujan, gluduk & gemuruh"
rainSub.Parent = rainBox

-- Switch Button
local switchTrack = Instance.new("TextButton")
switchTrack.Name = "RainSwitchTrack"
switchTrack.AnchorPoint = Vector2.new(1, 0.5)
switchTrack.Position = UDim2.new(1, -12, 0.5, 0)
switchTrack.Size = UDim2.fromOffset(46, 24)
switchTrack.BackgroundColor3 = Color3.fromRGB(45, 50, 68)
switchTrack.AutoButtonColor = false
switchTrack.Text = ""
switchTrack.Parent = rainBox

local swCorner = Instance.new("UICorner")
swCorner.CornerRadius = UDim.new(1, 0)
swCorner.Parent = switchTrack

local swStroke = Instance.new("UIStroke")
swStroke.Color = Color3.fromRGB(65, 75, 98)
swStroke.Thickness = 1
swStroke.Transparency = 0.3
swStroke.Parent = switchTrack

local switchKnob = Instance.new("Frame")
switchKnob.Name = "RainSwitchKnob"
switchKnob.AnchorPoint = Vector2.new(0, 0.5)
switchKnob.Position = UDim2.new(0, 3, 0.5, 0)
switchKnob.Size = UDim2.fromOffset(18, 18)
switchKnob.BackgroundColor3 = Color3.fromRGB(200, 210, 230)
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchTrack

local kswCorner = Instance.new("UICorner")
kswCorner.CornerRadius = UDim.new(1, 0)
kswCorner.Parent = switchKnob

-- Forward Declaration untuk setRainState
local setRainState = nil

-- ===== 6.5 POP-UP PERINGATAN PERFORMA CUACA HUJAN =====
local warningBackdrop = Instance.new("TextButton")
warningBackdrop.Name = "RainWarningBackdrop"
warningBackdrop.Size = UDim2.new(1, 0, 1, 0)
warningBackdrop.Position = UDim2.new(0, 0, 0, 0)
warningBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
warningBackdrop.BackgroundTransparency = 0.55
warningBackdrop.AutoButtonColor = false
warningBackdrop.Text = ""
warningBackdrop.Visible = false
warningBackdrop.ZIndex = 25
warningBackdrop.Parent = gui

local warningModal = Instance.new("Frame")
warningModal.Name = "RainWarningModal"
warningModal.AnchorPoint = Vector2.new(0.5, 0.5)
warningModal.Position = UDim2.new(0.5, 0, 0.5, 0)
warningModal.Size = UDim2.fromOffset(310, 225)
warningModal.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
warningModal.BackgroundTransparency = 0.04
warningModal.BorderSizePixel = 0
warningModal.Visible = false
warningModal.ClipsDescendants = true
warningModal.ZIndex = 26
warningModal.Parent = gui

local warnCorner = Instance.new("UICorner")
warnCorner.CornerRadius = UDim.new(0, 16)
warnCorner.Parent = warningModal

local warnStroke = Instance.new("UIStroke")
warnStroke.Color = Color3.fromRGB(255, 175, 45)
warnStroke.Thickness = 1.4
warnStroke.Transparency = 0.2
warnStroke.Parent = warningModal

local warnHeader = Instance.new("Frame")
warnHeader.Name = "Header"
warnHeader.Size = UDim2.new(1, 0, 0, 38)
warnHeader.BackgroundTransparency = 1
warnHeader.ZIndex = 27
warnHeader.Parent = warningModal

local warnTitle = Instance.new("TextLabel")
warnTitle.Name = "Title"
warnTitle.Position = UDim2.new(0, 14, 0, 0)
warnTitle.Size = UDim2.new(1, -48, 1, 0)
warnTitle.BackgroundTransparency = 1
warnTitle.Font = Enum.Font.GothamBold
warnTitle.TextSize = 13.5
warnTitle.TextColor3 = Color3.fromRGB(255, 205, 80)
warnTitle.TextXAlignment = Enum.TextXAlignment.Left
warnTitle.Text = "⚠️ Peringatan Performa"
warnTitle.ZIndex = 28
warnTitle.Parent = warnHeader

local warnCloseBtn = Instance.new("TextButton")
warnCloseBtn.Name = "CloseBtn"
warnCloseBtn.AnchorPoint = Vector2.new(1, 0.5)
warnCloseBtn.Position = UDim2.new(1, -10, 0.5, 0)
warnCloseBtn.Size = UDim2.fromOffset(24, 24)
warnCloseBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
warnCloseBtn.BackgroundTransparency = 0.3
warnCloseBtn.Text = "X"
warnCloseBtn.TextColor3 = Color3.fromRGB(200, 210, 230)
warnCloseBtn.TextSize = 12
warnCloseBtn.Font = Enum.Font.GothamBold
warnCloseBtn.ZIndex = 28
warnCloseBtn.Parent = warnHeader

local warnCloseCorner = Instance.new("UICorner")
warnCloseCorner.CornerRadius = UDim.new(1, 0)
warnCloseCorner.Parent = warnCloseBtn

local warnBody = Instance.new("TextLabel")
warnBody.Name = "Body"
warnBody.Position = UDim2.new(0, 14, 0, 40)
warnBody.Size = UDim2.new(1, -28, 0, 72)
warnBody.BackgroundTransparency = 1
warnBody.Font = Enum.Font.GothamMedium
warnBody.TextSize = 11
warnBody.TextColor3 = Color3.fromRGB(215, 225, 240)
warnBody.TextXAlignment = Enum.TextXAlignment.Left
warnBody.TextYAlignment = Enum.TextYAlignment.Top
warnBody.TextWrapped = true
warnBody.Text = "Mengaktifkan efek cuaca hujan & mendung menggunakan partikel realistis, kabut, dan audio 3D yang dapat mempengaruhi performa (FPS) pada perangkat tertentu.\n\nApakah Anda ingin tetap menyalakan?"
warnBody.ZIndex = 27
warnBody.Parent = warningModal

-- Checkbox "Jangan tampilkan lagi"
local checkContainer = Instance.new("Frame")
checkContainer.Name = "CheckContainer"
checkContainer.Position = UDim2.new(0, 14, 0, 122)
checkContainer.Size = UDim2.new(1, -28, 0, 24)
checkContainer.BackgroundTransparency = 1
checkContainer.ZIndex = 27
checkContainer.Parent = warningModal

local checkBox = Instance.new("TextButton")
checkBox.Name = "CheckBox"
checkBox.Position = UDim2.new(0, 0, 0.5, -9)
checkBox.Size = UDim2.fromOffset(18, 18)
checkBox.BackgroundColor3 = Color3.fromRGB(28, 32, 45)
checkBox.AutoButtonColor = false
checkBox.Text = ""
checkBox.ZIndex = 28
checkBox.Parent = checkContainer

local cbCorner = Instance.new("UICorner")
cbCorner.CornerRadius = UDim.new(0, 4)
cbCorner.Parent = checkBox

local cbStroke = Instance.new("UIStroke")
cbStroke.Color = Color3.fromRGB(75, 85, 110)
cbStroke.Thickness = 1
cbStroke.Parent = checkBox

local checkMark = Instance.new("TextLabel")
checkMark.Name = "CheckMark"
checkMark.Size = UDim2.new(1, 0, 1, 0)
checkMark.BackgroundTransparency = 1
checkMark.Font = Enum.Font.GothamBold
checkMark.Text = "✓"
checkMark.TextColor3 = Color3.fromRGB(255, 255, 255)
checkMark.TextSize = 12
checkMark.Visible = false
checkMark.ZIndex = 29
checkMark.Parent = checkBox

local checkLabel = Instance.new("TextButton")
checkLabel.Name = "CheckLabel"
checkLabel.Position = UDim2.new(0, 26, 0, 0)
checkLabel.Size = UDim2.new(1, -26, 1, 0)
checkLabel.BackgroundTransparency = 1
checkLabel.Font = Enum.Font.GothamMedium
checkLabel.TextSize = 11
checkLabel.TextColor3 = Color3.fromRGB(180, 195, 220)
checkLabel.TextXAlignment = Enum.TextXAlignment.Left
checkLabel.Text = "Jangan tampilkan lagi"
checkLabel.AutoButtonColor = false
checkLabel.ZIndex = 28
checkLabel.Parent = checkContainer

local isDoNotShowChecked = false
local function toggleDoNotShow()
	isDoNotShowChecked = not isDoNotShowChecked
	checkMark.Visible = isDoNotShowChecked
	if isDoNotShowChecked then
		checkBox.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		cbStroke.Color = Color3.fromRGB(0, 200, 255)
	else
		checkBox.BackgroundColor3 = Color3.fromRGB(28, 32, 45)
		cbStroke.Color = Color3.fromRGB(75, 85, 110)
	end
end

checkBox.MouseButton1Click:Connect(toggleDoNotShow)
checkLabel.MouseButton1Click:Connect(toggleDoNotShow)

-- Tombol Konfirmasi Ya / Tidak
local btnRow = Instance.new("Frame")
btnRow.Name = "BtnRow"
btnRow.Position = UDim2.new(0, 14, 0, 162)
btnRow.Size = UDim2.new(1, -28, 0, 36)
btnRow.BackgroundTransparency = 1
btnRow.ZIndex = 27
btnRow.Parent = warningModal

local btnNo = Instance.new("TextButton")
btnNo.Name = "BtnNo"
btnNo.Position = UDim2.new(0, 0, 0, 0)
btnNo.Size = UDim2.new(0.46, 0, 1, 0)
btnNo.BackgroundColor3 = Color3.fromRGB(35, 38, 50)
btnNo.Text = "Tidak"
btnNo.TextColor3 = Color3.fromRGB(210, 220, 235)
btnNo.TextSize = 12
btnNo.Font = Enum.Font.GothamMedium
btnNo.ZIndex = 28
btnNo.Parent = btnRow

local noCorner = Instance.new("UICorner")
noCorner.CornerRadius = UDim.new(0, 8)
noCorner.Parent = btnNo

local btnYes = Instance.new("TextButton")
btnYes.Name = "BtnYes"
btnYes.Position = UDim2.new(1, 0, 0, 0)
btnYes.AnchorPoint = Vector2.new(1, 0)
btnYes.Size = UDim2.new(0.50, 0, 1, 0)
btnYes.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
btnYes.Text = "Ya, Nyalakan"
btnYes.TextColor3 = Color3.fromRGB(255, 255, 255)
btnYes.TextSize = 12
btnYes.Font = Enum.Font.GothamBold
btnYes.ZIndex = 28
btnYes.Parent = btnRow

local yesCorner = Instance.new("UICorner")
yesCorner.CornerRadius = UDim.new(0, 8)
yesCorner.Parent = btnYes

local function closeRainWarningModal()
	warningBackdrop.Visible = false
	local tw = TweenService:Create(warningModal, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.fromOffset(310, 0)
	})
	tw:Play()
	tw.Completed:Connect(function()
		warningModal.Visible = false
	end)
end

local function openRainWarningModal()
	isDoNotShowChecked = false
	checkMark.Visible = false
	checkBox.BackgroundColor3 = Color3.fromRGB(28, 32, 45)
	cbStroke.Color = Color3.fromRGB(75, 85, 110)

	warningBackdrop.Visible = true
	warningModal.Visible = true
	warningModal.Size = UDim2.fromOffset(310, 0)
	TweenService:Create(warningModal, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(310, 225)
	}):Play()
end

warnCloseBtn.MouseButton1Click:Connect(closeRainWarningModal)
warningBackdrop.MouseButton1Click:Connect(closeRainWarningModal)
btnNo.MouseButton1Click:Connect(closeRainWarningModal)

btnYes.MouseButton1Click:Connect(function()
	if isDoNotShowChecked then
		doNotShowRainWarning = true
		saveUserSetting("doNotShowRainWarning", true)
	end
	closeRainWarningModal()
	if setRainState then
		setRainState(true)
	end
end)

-- ===== SISTEM GLUDUK & GEMURUH PETIR REALISTIS (AUDIO & KILATAN) =====
local thunderSoundGroup = SoundService:FindFirstChild("ThunderSoundGroup")
if not thunderSoundGroup then
	thunderSoundGroup = Instance.new("SoundGroup")
	thunderSoundGroup.Name = "ThunderSoundGroup"
	thunderSoundGroup.Volume = 1
	thunderSoundGroup.Parent = SoundService
end

-- Koleksi Sound Asset Creator Store Resmi (Gluduk & Gemuruh)
local GEMURUH_SOUNDS = {
	"rbxassetid://9120018411", -- Distant Rolling Thunder 1 (ProSoundEffects)
	"rbxassetid://9120018695", -- Distant Rolling Thunder 2 (ProSoundEffects)
	"rbxassetid://4961240438", -- Rolling Thunder Rumble
}

local GLUDUK_SOUNDS = {
	"rbxassetid://9120021539", -- Thunder Sharp Booming Strikes Rumbling (ProSoundEffects)
	"rbxassetid://9126099928", -- Thunder Constant Huge Hissing Strikes Cracking (ProSoundEffects)
	"rbxassetid://6734393210", -- Punchy Thunder Strike Crack
}

local lightningEffect = Lighting:FindFirstChild("LightningFlashEffect")
if not lightningEffect then
	lightningEffect = Instance.new("ColorCorrectionEffect")
	lightningEffect.Name = "LightningFlashEffect"
	lightningEffect.Brightness = 0
	lightningEffect.Contrast = 0
	lightningEffect.Saturation = 0
	lightningEffect.Enabled = false
	lightningEffect.Parent = Lighting
end

local activeThunderSounds = {}

local function playThunderSound(soundId, volume, pitch)
	local snd = Instance.new("Sound")
	snd.Name = "ThunderSFX"
	snd.SoundId = soundId
	snd.Volume = volume or 0.65
	snd.PlaybackSpeed = pitch or 1.0
	snd.SoundGroup = thunderSoundGroup
	snd.Parent = SoundService
	activeThunderSounds[snd] = true

	snd:Play()

	local conn
	conn = snd.Ended:Connect(function()
		activeThunderSounds[snd] = nil
		if conn then conn:Disconnect() end
		snd:Destroy()
	end)

	-- Proteksi pembersihan otomatis
	task.delay(20, function()
		activeThunderSounds[snd] = nil
		if snd and snd.Parent then
			snd:Destroy()
		end
	end)
	return snd
end

local function stopAllThunder()
	for snd, _ in pairs(activeThunderSounds) do
		pcall(function()
			snd:Stop()
			snd:Destroy()
		end)
	end
	table.clear(activeThunderSounds)
	if lightningEffect then
		lightningEffect.Brightness = 0
		lightningEffect.Contrast = 0
		lightningEffect.Enabled = false
	end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.CameraOffset = Vector3.new(0, 0, 0)
	end
end

local function triggerLightningFlash(intensity, isGluduk)
	task.spawn(function()
		lightningEffect.Enabled = true
		if isGluduk then
			-- Kilatan ganda menyambar tajam (dual-pulse flash)
			lightningEffect.Brightness = intensity * 0.70
			lightningEffect.Contrast = 0.16
			task.wait(0.04)
			lightningEffect.Brightness = intensity * 0.20
			task.wait(0.03)
			-- Sambaran puncak memukau
			lightningEffect.Brightness = intensity
			lightningEffect.Contrast = 0.28
			task.wait(0.06)
			-- Redup kembali ke normal
			local tw = TweenService:Create(lightningEffect, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Brightness = 0,
				Contrast = 0,
			})
			tw:Play()
			tw.Completed:Wait()
		else
			-- Kilatan lembut di balik awan mendung (sheet lightning)
			lightningEffect.Brightness = intensity * 0.50
			lightningEffect.Contrast = 0.08
			task.wait(0.07)
			lightningEffect.Brightness = intensity
			task.wait(0.06)
			local tw = TweenService:Create(lightningEffect, TweenInfo.new(0.38, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Brightness = 0,
				Contrast = 0,
			})
			tw:Play()
			tw.Completed:Wait()
		end
		lightningEffect.Enabled = false
	end)
end

local function triggerThunderCameraShake(intensity, duration)
	task.spawn(function()
		local startTime = os.clock()
		while os.clock() - startTime < duration do
			local elapsed = os.clock() - startTime
			local decay = 1 - (elapsed / duration)
			local shakeX = (math.random() - 0.5) * intensity * decay
			local shakeY = (math.random() - 0.5) * intensity * decay
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.CameraOffset = Vector3.new(shakeX, shakeY, 0)
			end
			RunService.RenderStepped:Wait()
		end
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.CameraOffset = Vector3.new(0, 0, 0)
		end
	end)
end

local function triggerThunderEvent(forceType)
	if not isRainActive then return end

	local isGluduk = false
	if forceType == "gemuruh" then
		isGluduk = false
	elseif forceType == "gluduk" then
		isGluduk = true
	else
		-- 40% Gluduk (sambaran petir dekat & menggelegar), 60% Gemuruh (suara gemuruh bergaung di langit)
		isGluduk = (math.random(1, 100) <= 40)
	end

	if isGluduk then
		-- GLUDUK: Kilat tajam dan dentuman petir menggelegar dengan getaran kamera
		local flashIntensity = math.random(35, 52) / 100 -- 0.35 - 0.52
		triggerLightningFlash(flashIntensity, true)

		-- Jeda kilat ke suara dentuman (0.12s - 0.35s)
		task.delay(math.random(12, 35) / 100, function()
			if not isRainActive then return end
			local soundId = GLUDUK_SOUNDS[math.random(1, #GLUDUK_SOUNDS)]
			local vol = math.random(78, 96) / 100 -- 0.78 - 0.96
			local pitch = math.random(90, 106) / 100 -- 0.90 - 1.06
			playThunderSound(soundId, vol, pitch)
			triggerThunderCameraShake(0.18, 0.45)
		end)
	else
		-- GEMURUH: Kilat lembut di balik awan diikuti gemuruh atmosferik bergaung
		local flashIntensity = math.random(14, 25) / 100 -- 0.14 - 0.25
		triggerLightningFlash(flashIntensity, false)

		-- Jeda realistis suara gemuruh merambat dari kejauhan (0.8s - 1.8s)
		task.delay(math.random(80, 180) / 100, function()
			if not isRainActive then return end
			local soundId = GEMURUH_SOUNDS[math.random(1, #GEMURUH_SOUNDS)]
			local vol = math.random(48, 70) / 100 -- 0.48 - 0.70
			local pitch = math.random(88, 103) / 100 -- 0.88 - 1.03
			playThunderSound(soundId, vol, pitch)
			triggerThunderCameraShake(0.06, 0.55)
		end)
	end
end

local function startThunderLoop(myId)
	task.spawn(function()
		while isRainActive and currentTransitionId == myId do
			local minWait, maxWait = 10, 19
			if weatherStage == "drizzle" then
				minWait, maxWait = 18, 28
			elseif weatherStage == "heavy" then
				minWait, maxWait = 10, 18
			end
			local waitSec = math.random(minWait, maxWait)
			task.wait(waitSec)
			if not isRainActive or currentTransitionId ~= myId then break end
			triggerThunderEvent()
		end
	end)
end

-- Handler Transisi Cuaca Berproses (Mendung -> Rintik -> Hujan Deras)
setRainState = function(enable)
	if isRainActive == enable then return end
	isRainActive = enable
	workspace:SetAttribute("RainActive", isRainActive)
	saveUserSetting("rainEnabled", isRainActive)
	currentTransitionId = currentTransitionId + 1
	local myId = currentTransitionId

	if isRainActive then
		-- Animasi Sakelar ON
		TweenService:Create(switchTrack, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
			BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		}):Play()
		TweenService:Create(switchKnob, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(1, -21, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		}):Play()
		TweenService:Create(rStroke, TweenInfo.new(0.22), {
			Color = Color3.fromRGB(0, 190, 255),
			Transparency = 0.2
		}):Play()

		task.spawn(function()
			-- TAHAP 1: Awan Mendung Berkumpul Perlahan (Langit mulai mendung, hawa sejuk berkabut, belum ada hujan)
			weatherStage = "gathering"
			applyOvercastSky(true)
			TweenService:Create(overcastVal, TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Value = 0.70
			}):Play()

			-- Awali mendung dengan gemuruh halus di kejauhan
			task.delay(1.5, function()
				if currentTransitionId == myId and isRainActive then
					triggerThunderEvent("gemuruh")
				end
			end)

			task.wait(3.5)
			if currentTransitionId ~= myId then return end

			-- TAHAP 2: Rintik-Rintik Hujan Ringan (Gerimis mulai turun, suara hujan halus mulai berbisik)
			weatherStage = "drizzle"
			if not rainSound.IsPlaying then
				rainSound.Volume = 0
				rainSound:Play()
			end
			TweenService:Create(overcastVal, TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Value = 0.88
			}):Play()
			TweenService:Create(soundVolVal, TweenInfo.new(3.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 0.18
			}):Play()
			TweenService:Create(streakRateVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 55
			}):Play()
			TweenService:Create(splashRateVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 35
			}):Play()

			-- Mulai loop berkala gluduk & gemuruh
			startThunderLoop(myId)

			task.wait(3.5)
			if currentTransitionId ~= myId then return end

			-- TAHAP 3: Hujan Deras Penuh (Rintik lebat deras, percikan tanah ramai, audio gemuruh mantap)
			weatherStage = "heavy"
			TweenService:Create(overcastVal, TweenInfo.new(3.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Value = 1.00
			}):Play()
			TweenService:Create(soundVolVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 0.55
			}):Play()
			TweenService:Create(streakRateVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 280
			}):Play()
			TweenService:Create(splashRateVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 220
			}):Play()
		end)
	else
		-- Animasi Sakelar OFF
		TweenService:Create(switchTrack, TweenInfo.new(0.22, Enum.EasingStyle.Quad), {
			BackgroundColor3 = Color3.fromRGB(45, 50, 68)
		}):Play()
		TweenService:Create(switchKnob, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 3, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(200, 210, 230)
		}):Play()
		TweenService:Create(rStroke, TweenInfo.new(0.22), {
			Color = Color3.fromRGB(50, 60, 80),
			Transparency = 0.5
		}):Play()

		-- Hentikan audio gluduk/gemuruh aktif & matikan kilatan
		stopAllThunder()

		task.spawn(function()
			-- TAHAP 1: Hujan Deras Mereda Menjadi Rintik-Rintik Ringan
			weatherStage = "easing"
			TweenService:Create(streakRateVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 45
			}):Play()
			TweenService:Create(splashRateVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 25
			}):Play()
			TweenService:Create(soundVolVal, TweenInfo.new(3.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Value = 0.16
			}):Play()
			TweenService:Create(overcastVal, TweenInfo.new(3.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Value = 0.72
			}):Play()

			task.wait(3.0)
			if currentTransitionId ~= myId then return end

			-- TAHAP 2: Rintik-Rintik Berhenti Sepenuhnya
			weatherStage = "stopping"
			TweenService:Create(streakRateVal, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Value = 0
			}):Play()
			TweenService:Create(splashRateVal, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Value = 0
			}):Play()
			TweenService:Create(soundVolVal, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Value = 0
			}):Play()
			TweenService:Create(overcastVal, TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Value = 0.45
			}):Play()

			task.wait(2.5)
			if currentTransitionId ~= myId then return end

			if rainSound and rainSound.IsPlaying then
				rainSound:Stop()
			end

			-- TAHAP 3: Mendung Menghilang Bertahap & Langit Cerah Kembali
			weatherStage = "clearing"
			applyOvercastSky(false)
			TweenService:Create(overcastVal, TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Value = 0.00
			}):Play()

			task.wait(3.5)
			if currentTransitionId ~= myId then return end
			weatherStage = "clear"
		end)
	end
end

switchTrack.MouseButton1Click:Connect(function()
	if not isRainActive then
		if doNotShowRainWarning then
			setRainState(true)
		else
			openRainWarningModal()
		end
	else
		setRainState(false)
	end
end)

-- Status Footer
local footerLabel = Instance.new("TextLabel")
footerLabel.Position = UDim2.new(0, 14, 0, 264)
footerLabel.Size = UDim2.new(1, -28, 0, 20)
footerLabel.BackgroundTransparency = 1
footerLabel.Font = Enum.Font.GothamMedium
footerLabel.TextSize = 10
footerLabel.TextColor3 = Color3.fromRGB(130, 150, 180)
footerLabel.Text = "💡 Klik kapsul jam atau tombol X untuk menutup"
footerLabel.Parent = modal

-- Buka / Tutup Modal
local isModalOpen = false
local currentDecTimeGlobal = 22.0

local function toggleModal()
	isModalOpen = not isModalOpen
	if isModalOpen then
		modal.Visible = true
		modal.Size = UDim2.fromOffset(330, 0)
		TweenService:Create(modal, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(330, 296)
		}):Play()
		stroke.Color = Color3.fromRGB(255, 255, 255)
		if updateSliderDisplay and currentDecTimeGlobal then
			updateSliderDisplay(currentDecTimeGlobal)
		end
	else
		local tw = TweenService:Create(modal, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(330, 0)
		})
		tw:Play()
		tw.Completed:Connect(function()
			if not isModalOpen then
				modal.Visible = false
			end
		end)
		stroke.Color = Color3.fromRGB(0, 200, 255)
	end
end

clockButton.MouseButton1Click:Connect(toggleModal)
closeBtn.MouseButton1Click:Connect(toggleModal)

-- Hover Efek Kapsul Jam
clockButton.MouseEnter:Connect(function()
	TweenService:Create(stroke, TweenInfo.new(0.2), {Thickness = 2.0, Transparency = 0.1}):Play()
end)
clockButton.MouseLeave:Connect(function()
	if not isModalOpen then
		TweenService:Create(stroke, TweenInfo.new(0.2), {Thickness = 1.4, Transparency = 0.3}):Play()
	end
end)

local function getIcon(t)
	if t >= 5.5 and t < 7.5 then return "🌅" end
	if t >= 17 and t < 19.5 then return "🌇" end
	if t >= 7.5 and t < 17 then return "☀️" end
	return "🌙"
end

local GREY = Color3.fromRGB(110, 110, 120)
local lastTzCheck = 0

-- Inisialisasi Memuat Pengaturan Tersimpan Pemain dari Server DataStore
task.spawn(function()
	local saved = nil
	if getSettingsFunc then
		pcall(function()
			saved = getSettingsFunc:InvokeServer()
		end)
	end
	if saved and type(saved) == "table" then
		if saved.doNotShowRainWarning ~= nil then
			doNotShowRainWarning = saved.doNotShowRainWarning
		end
		if saved.isCustomTime == true and saved.customHour then
			setCustomTime(saved.customHour, true)
		end
		if saved.rainEnabled == true then
			setRainState(true)
		end
	end
end)

-- ===== 7. RENDER LOOP (1:1 REALTIME PROGRESSION, TRANSISI CUACA & KABUT) =====
RunService.RenderStepped:Connect(function(dt)
	local currentDecTime = 0
	local displayH, displayM, displayS = 0, 0, 0

	if isCustomTime then
		local elapsedRealSec = os.clock() - customSetTime
		currentDecTime = (customBaseHour + (elapsedRealSec / 3600)) % 24

		local totalSec = math.floor(currentDecTime * 3600) % 86400
		displayH = math.floor(totalSec / 3600)
		displayM = math.floor((totalSec % 3600) / 60)
		displayS = totalSec % 60

		tzLabel.Text = "[Kustom]"
		tzLabel.TextColor3 = Color3.fromRGB(255, 205, 80)
	else
		local now = DateTime.now()
		local localDt = now:ToLocalTime()
		currentDecTime = localDt.Hour + (localDt.Minute / 60) + (localDt.Second / 3600) + (localDt.Millisecond / 3600000)
		displayH = localDt.Hour
		displayM = localDt.Minute
		displayS = localDt.Second

		tzLabel.Text = tzLabelText
		tzLabel.TextColor3 = Color3.fromRGB(0, 220, 255)
	end

	currentDecTimeGlobal = currentDecTime

	-- Sinkronkan Slider & Input Waktu jika modal sedang terbuka
	if modal.Visible and not isDragging and not timeInputBox:IsFocused() then
		local alpha = math.clamp(currentDecTime / 24, 0, 1)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		timeInputBox.Text = string.format("%02d:%02d", displayH, displayM)
		currentDisplayedHour = currentDecTime
	end

	-- SubLabel Status Update Sesuai Fase Cuaca
	if weatherStage == "gathering" then
		subLabel.Text = "● Langit perlahan mendung..."
		subLabel.TextColor3 = Color3.fromRGB(180, 205, 235)
		subLabel.TextTransparency = 0.2
	elseif weatherStage == "drizzle" then
		subLabel.Text = "● Mulai rintik-rintik hujan..."
		subLabel.TextColor3 = Color3.fromRGB(160, 215, 255)
		subLabel.TextTransparency = 0.15
	elseif weatherStage == "heavy" then
		subLabel.Text = isCustomTime and "● Waktu Kustom • ⛈️ Hujan & Petir" or "● Waktu Realtime • ⛈️ Hujan & Petir"
		subLabel.TextColor3 = Color3.fromRGB(140, 205, 255)
		subLabel.TextTransparency = 0.2
	elseif weatherStage == "easing" then
		subLabel.Text = "● Hujan mulai mereda..."
		subLabel.TextColor3 = Color3.fromRGB(160, 215, 255)
		subLabel.TextTransparency = 0.2
	elseif weatherStage == "stopping" then
		subLabel.Text = "● Hujan reda, mendung menipis..."
		subLabel.TextColor3 = Color3.fromRGB(180, 205, 235)
		subLabel.TextTransparency = 0.25
	elseif weatherStage == "clearing" then
		subLabel.Text = "● Cuaca kembali cerah..."
		subLabel.TextColor3 = Color3.fromRGB(200, 225, 245)
		subLabel.TextTransparency = 0.3
	else
		subLabel.Text = isCustomTime and "● Waktu Kustom (1:1 Realtime)" or "● Waktu Nyata Lokal (Realtime)"
		subLabel.TextColor3 = Color3.fromRGB(180, 200, 225)
		subLabel.TextTransparency = 0.4
	end

	-- Update Lighting ClockTime (0 - 24)
	Lighting.ClockTime = currentDecTime

	-- Interpolasi Cuaca Menggunakan overcastVal
	local baseWeatherName = workspace:GetAttribute("DNC_Weather") or "Clear"
	local w = WEATHER[baseWeatherName] or WEATHER.Clear
	local s = math.min(dt * 0.4, 1)
	for k, v in pairs(w) do cur[k] += (v - cur[k]) * s end

	local amb, out, atm, bright = sample(currentDecTime)
	local wet = 1 - cur.light

	local alpha = math.clamp(overcastVal.Value, 0, 1)

	-- Transisi Pencahayaan & Suasana Mendung Secara Halus
	local overcastGrey = Color3.fromRGB(85, 90, 105)
	local stormAtmColor = Color3.fromRGB(115, 125, 140)
	local stormAtmDecay = Color3.fromRGB(65, 70, 80)

	local normalAmb = amb
	local targetAmb = amb:Lerp(overcastGrey, 0.45)
	Lighting.Ambient = normalAmb:Lerp(targetAmb, alpha)

	local normalOut = out:Lerp(GREY, wet)
	local targetOut = out:Lerp(overcastGrey, 0.65)
	Lighting.OutdoorAmbient = normalOut:Lerp(targetOut, alpha)

	local normalBright = bright * cur.light
	local targetBright = bright * 0.50
	Lighting.Brightness = lerpNum(normalBright, targetBright, alpha)

	local normalAtmColor = atm:Lerp(GREY, wet)
	atmo.Color = normalAtmColor:Lerp(stormAtmColor, alpha)

	local normalAtmDecay = atm:Lerp(Color3.new(0, 0, 0), 0.4)
	atmo.Decay = normalAtmDecay:Lerp(stormAtmDecay, alpha)

	local normalAtmoDensity = 0.3 + wet * 0.4
	atmo.Density = lerpNum(normalAtmoDensity, 0.52, alpha)

	atmo.Haze = lerpNum(cur.haze, 4.0, alpha)
	atmo.Offset = lerpNum(0, 0.25, alpha)
	clouds.Cover = lerpNum(cur.cover, 0.95, alpha)
	clouds.Density = lerpNum(cur.density, 0.92, alpha)

	-- Efek Kabut / Foggy Atmosferik Realistis saat Hujan
	if alpha > 0.01 then
		Lighting.FogColor = Color3.fromRGB(112, 122, 136)
		Lighting.FogStart = lerpNum(120, 20, alpha)
		Lighting.FogEnd = lerpNum(100000, 300, alpha)
	else
		Lighting.FogEnd = 100000
		Lighting.FogStart = 0
	end

	-- Update Laju Partikel & Volume Suara
	rainStreakEmitter.Rate = streakRateVal.Value
	rainSplashEmitter.Rate = splashRateVal.Value
	if rainSound and rainSound.IsPlaying then
		rainSound.Volume = soundVolVal.Value
	end

	-- Update Posisi Partikel Hujan Mengikuti Kamera & Tanah Pemain
	if camera then
		rainPart.Position = camera.CFrame.Position + Vector3.new(0, 42, 0)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local groundY = root and (root.Position.Y - 2.8) or (camera.CFrame.Position.Y - 6)
		rainSplashPart.Position = Vector3.new(camera.CFrame.Position.X, groundY, camera.CFrame.Position.Z)
	end

	-- Update Teks UI Jam & Icon Sesuai Fase
	timeLabel.Text = string.format("%02d:%02d:%02d", displayH, displayM, displayS)
	if weatherStage == "gathering" then
		iconLabel.Text = "☁️"
	elseif weatherStage == "drizzle" or weatherStage == "easing" then
		iconLabel.Text = "🌦️"
	elseif weatherStage == "heavy" then
		iconLabel.Text = "⛈️"
	elseif weatherStage == "stopping" then
		iconLabel.Text = "☁️"
	elseif weatherStage == "clearing" then
		iconLabel.Text = "⛅"
	else
		iconLabel.Text = getIcon(currentDecTime)
	end

	-- Periodik refresh zona waktu (setiap 60 detik)
	if os.clock() - lastTzCheck > 60 then
		lastTzCheck = os.clock()
		local newTz = getRegionTimezoneInfo()
		if newTz ~= tzLabelText then
			tzLabelText = newTz
			if not isCustomTime then
				tzLabel.Text = tzLabelText
			end
		end
	end
end)

print(string.format("🕒 [ClockClient] Sistem Waktu Realtime, Cuaca Hujan Berkabut & Peringatan Performa Aktif: %s (%s)", tzLabelText, detectedCountry))
