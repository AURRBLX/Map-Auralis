-- StageLightShow: Tata Cahaya Panggung Halus, Realistis & Sentrong Alami (Client-side)
-- Fitur:
-- 1. Sentrong (Light Beam Cone) menggunakan Roblox Beam volumetrik dengan Additive Blending (LightEmission = 1).
--    Cahaya sorot berbaur halus di udara malam tanpa sudut garis kaku / balok fisik neon.
-- 2. Transparansi sentrong memudar secara bertahap (NumberSequence: 0.40 -> 1.0) sehingga ujung sorot menyatu dengan udara.
-- 3. SpotLight halus menyinari lantai dan panggung (Angle 46, Brightness 2.2).
-- 4. Kaca lensa lampu berpendar lembut (Neon dengan transparansi halus).
-- 5. Disco ball berputar alami dengan PointLight ambient lembut.
-- 6. Layar Ticker Berjalan LED ("Selamat datang AURALISM") bergeser mulus tanpa jeda (seamless infinite loop).
-- 7. Backdrop Centerpiece: Cincin neon melengkung ultra-halus (anti-patah/tanpa garis kasar) + Dynamic Equalizer Bar Visualizer.
-- 8. Jadwal Otomatis: MATI pukul 06:00, NYALA pukul 17:42.

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(0.5)

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local root = workspace:WaitForChild("ConcertStage")
local rigsFolder = root:WaitForChild("Lighting"):WaitForChild("Rigs")
local discoModel = root:WaitForChild("DiscoBall")
local ball = discoModel:WaitForChild("DiscoBall")
local panelsFolder = root:WaitForChild("LEDPanels")
local fogFolder = root:WaitForChild("Fog")
local backdrop = root:WaitForChild("Backdrop")

local clamp = math.clamp
local sin = math.sin
local abs = math.abs
local max = math.max

-- JADWAL WAKTU
local MORNING_OFF_TIME = 6.00   -- 06:00 Pagi (Mati)
local EVENING_ON_TIME  = 17.70  -- 17:42 Sore/Malam (Nyala: 17 + 42/60 = 17.70)

local function isStageActive()
	local isRain = (workspace:GetAttribute("RainActive") == true)
	if isRain then return true end
	local ct = Lighting.ClockTime
	return (ct < MORNING_OFF_TIME or ct >= EVENING_ON_TIME)
end

-- ===== INISIALISASI VENUE & STREET LIGHTING (TAMAN, JALAN, LAPANGAN BASKET, JEMBATAN) =====
local venueContainers = {
	workspace:WaitForChild("VenueStreetLamps", 5),
	workspace:WaitForChild("StreeetLamp", 5),
	workspace:WaitForChild("VenueFloodlights", 5),
	workspace:WaitForChild("StageBarricade", 5),
	workspace:WaitForChild("FenceLightStrips", 5),
	workspace:WaitForChild("WorldNature", 5),
	workspace:WaitForChild("Bulb", 5),
}

local venueLightsList = {}
local venueNeonParts = {}
local venueBeamParts = {}
local venueFixtureParts = {}

local function scanVenueContainer(container)
	if not container then return end
	for _, desc in ipairs(container:GetDescendants()) do
		if desc:IsA("Light") then
			table.insert(venueLightsList, {
				instance = desc,
				origEnabled = desc.Enabled,
			})
		elseif desc:IsA("Beam") then
			table.insert(venueBeamParts, {
				instance = desc,
				origTrans = desc.Transparency,
			})
		elseif desc:IsA("BasePart") then
			if desc.Name == "BeamCore" or desc.Name == "BeamHalo" then
				table.insert(venueBeamParts, {
					instance = desc,
					origTrans = desc.Transparency,
				})
			elseif desc.Name == "Lens" or desc.Name == "MidTrussPar" or desc.Name == "TowerUplight" then
				table.insert(venueFixtureParts, {
					instance = desc,
					origMat = desc.Material,
					origCol = desc.Color,
				})
			elseif desc.Material == Enum.Material.Neon then
				table.insert(venueNeonParts, {
					instance = desc,
					origMat = desc.Material,
					origCol = desc.Color,
				})
			end
		end
	end
end

for _, c in ipairs(venueContainers) do
	scanVenueContainer(c)
end

local function setVenueLighting(shouldBeOn)
	-- 1. Toggle Lights
	for _, item in ipairs(venueLightsList) do
		item.instance.Enabled = shouldBeOn and item.origEnabled or false
	end

	-- 2. Toggle Beams
	for _, item in ipairs(venueBeamParts) do
		if item.instance:IsA("Beam") then
			item.instance.Enabled = shouldBeOn
		else
			item.instance.Transparency = shouldBeOn and item.origTrans or 1
		end
	end

	-- 3. Toggle Fixtures (Lenses, Truss Pars, Uplights)
	for _, item in ipairs(venueFixtureParts) do
		if shouldBeOn then
			item.instance.Material = item.origMat
			item.instance.Color = item.origCol
		else
			item.instance.Material = Enum.Material.SmoothPlastic
			item.instance.Color = Color3.fromRGB(35, 35, 40)
		end
	end

	-- 4. Toggle Neon Displays, LED strips, Street Lamp bulbs, Floodlight panels
	for _, item in ipairs(venueNeonParts) do
		if shouldBeOn then
			item.instance.Material = item.origMat
			item.instance.Color = item.origCol
		else
			item.instance.Material = Enum.Material.SmoothPlastic
			item.instance.Color = Color3.fromRGB(40, 40, 45)
		end
	end

	workspace:SetAttribute("StageLightsOn", shouldBeOn)
	workspace:SetAttribute("VenueLightsOn", shouldBeOn)
end

-- Warna lampu panggung: Siklus halus Cyan -> Biru -> Magenta -> Ungu -> Warm White
local function lightColor(t, ph)
	local hue = 0.5 + 0.3 * (0.5 + 0.5 * sin(t * 0.35 + ph))
	local w = clamp((sin(t * 0.17 + ph * 2.3) - 0.75) / 0.25, 0, 1)
	return Color3.fromHSV(hue, 0.9 - 0.8 * w, 1)
end

local function hueColor(t, offset, sat)
	local hue = 0.5 + 0.25 * (0.5 + 0.5 * sin(t * 0.5 + offset))
	return Color3.fromHSV(hue, sat or 0.85, 1)
end

-- ===== INISIALISASI RIGS MOVING HEAD (SENTRONG & SPOTLIGHT) =====
local rigs = {}
local registered = {}

local function setupRig(rig)
	if registered[rig] then return end
	local head = rig:WaitForChild("Head", 5)
	local lens = rig:WaitForChild("Lens", 5)
	if head and lens then
		registered[rig] = true

		local spot = lens:FindFirstChildOfClass("SpotLight")
		if not spot then
			spot = Instance.new("SpotLight")
			spot.Name = "SpotLight"
			spot.Face = Enum.NormalId.Front
			spot.Angle = 46
			spot.Brightness = 2.2
			spot.Range = 65
			spot.Shadows = false
			spot.Parent = lens
		else
			spot.Angle = 46
			spot.Brightness = 2.2
			spot.Range = 65
			spot.Shadows = false
		end

		local beam = lens:FindFirstChild("SentrongBeam")
		if not beam then
			local a0 = lens:FindFirstChild("BeamAtt0") or Instance.new("Attachment", lens)
			a0.Name = "BeamAtt0"
			a0.Position = Vector3.new(0, 0, 0)

			local a1 = lens:FindFirstChild("BeamAtt1") or Instance.new("Attachment", lens)
			a1.Name = "BeamAtt1"
			a1.Position = Vector3.new(0, 0, -55)

			beam = Instance.new("Beam")
			beam.Name = "SentrongBeam"
			beam.Attachment0 = a0
			beam.Attachment1 = a1
			beam.Texture = "rbxassetid://2382169264"
			beam.LightEmission = 1
			beam.LightInfluence = 0
			beam.Width0 = 1.2
			beam.Width1 = 8.5
			beam.FaceCamera = true
			beam.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0.0, 0.40),
				NumberSequenceKeypoint.new(0.25, 0.55),
				NumberSequenceKeypoint.new(0.65, 0.78),
				NumberSequenceKeypoint.new(1.0, 1.0)
			})
			beam.Parent = lens
		end

		table.insert(rigs, {
			head = head,
			lens = lens,
			spot = spot,
			beam = beam,
			pivot = head.Position,
			yaw0 = rig:GetAttribute("BaseYaw") or 0,
			panR = rig:GetAttribute("PanRange") or 0.45,
			tilt0 = rig:GetAttribute("Tilt0") or -0.45,
			tiltR = rig:GetAttribute("TiltRange") or 0.25,
			ps = rig:GetAttribute("PanSpeed") or 0.45,
			ts = rig:GetAttribute("TiltSpeed") or 0.35,
			ph = rig:GetAttribute("Phase") or 0,
		})
	end
end

for _, rig in ipairs(rigsFolder:GetChildren()) do
	setupRig(rig)
end
rigsFolder.ChildAdded:Connect(setupRig)

-- ===== DISCO BALL =====
local ballPos = ball.Position
local ballLight = ball:FindFirstChildOfClass("PointLight")
if not ballLight then
	ballLight = Instance.new("PointLight")
	ballLight.Name = "DiscoLight"
	ballLight.Parent = ball
end
ballLight.Range = 32
ballLight.Brightness = 1.6
ballLight.Shadows = false

-- ===== PANEL LED, DEKOR, FOG =====
local panels, sideLeds, pars = {}, {}, {}
for _, d in ipairs(panelsFolder:GetChildren()) do
	if d.Name == "LEDPanel" then table.insert(panels, d)
	elseif d.Name == "SideLED" then table.insert(sideLeds, d) end
end
for _, d in ipairs(root.Lighting:GetChildren()) do
	if d.Name == "MidTrussPar" then table.insert(pars, d) end
end
table.sort(pars, function(a, b) return a.Position.X < b.Position.X end)

local stripMid = panelsFolder:FindFirstChild("LEDStripMid")
local fogEmitters = {}
for _, d in ipairs(fogFolder:GetDescendants()) do
	if d:IsA("ParticleEmitter") then table.insert(fogEmitters, d) end
end

-- ===== BACKDROP SMOOTH RINGS & DYNAMIC EQUALIZER =====
local outerParts = {}
local midParts = {}
local innerParts = {}

local outerFolder = backdrop:FindFirstChild("OuterRing")
if outerFolder then
	for _, p in ipairs(outerFolder:GetChildren()) do
		if p:IsA("BasePart") then table.insert(outerParts, p) end
	end
end

local midFolder = backdrop:FindFirstChild("MiddleRing")
if midFolder then
	for _, p in ipairs(midFolder:GetChildren()) do
		if p:IsA("BasePart") then table.insert(midParts, p) end
	end
end

local innerFolder = backdrop:FindFirstChild("InnerRing")
if innerFolder then
	for _, p in ipairs(innerFolder:GetChildren()) do
		if p:IsA("BasePart") then table.insert(innerParts, p) end
	end
end

local displayBoard = backdrop:FindFirstChild("CircularDisplayBoard")
local centerGui = displayBoard and displayBoard:FindFirstChild("CenterVisualizerGui")
local circlePortal = centerGui and centerGui:FindFirstChild("CirclePortal")
local eqContainer = circlePortal and circlePortal:FindFirstChild("EQContainer")
local eqBars = {}
if eqContainer then
	for _, b in ipairs(eqContainer:GetChildren()) do
		if b:IsA("Frame") and string.sub(b.Name, 1, 3) == "Bar" then
			local num = tonumber(string.sub(b.Name, 4)) or 1
			table.insert(eqBars, {frame = b, index = num, baseH = 0.35 + 0.45 * sin((num / 11) * math.pi)})
		end
	end
	table.sort(eqBars, function(a, b) return a.index < b.index end)
end

-- ===== LAYAR TICKER MARQUEE ("Selamat datang AURALISM") =====
local marqueeScreens = {}

local function setupMarquee(gui)
	if not gui or not gui:IsA("SurfaceGui") then return end
	local bg = gui:FindFirstChild("Background")
	if not bg then return end
	local container = bg:FindFirstChild("TickerContainer")
	if not container then return end

	local labels = {}
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("TextLabel") then
			table.insert(labels, child)
		end
	end
	table.sort(labels, function(a, b) return a.Name < b.Name end)

	local unitWidth = gui:GetAttribute("UnitWidth") or 1100
	local speed = gui:GetAttribute("ScrollSpeed") or 150
	local topGlow = bg:FindFirstChild("TopGlow")
	local btmGlow = bg:FindFirstChild("BtmGlow")

	table.insert(marqueeScreens, {
		gui = gui,
		labels = labels,
		unitWidth = unitWidth,
		speed = speed,
		topGlow = topGlow,
		btmGlow = btmGlow,
	})
end

local function scanMarquees()
	table.clear(marqueeScreens)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("SurfaceGui") and string.find(d.Name, "MarqueeGui") then
			setupMarquee(d)
		end
	end
end
scanMarquees()
root.DescendantAdded:Connect(function(d)
	if d:IsA("SurfaceGui") and string.find(d.Name, "MarqueeGui") then
		task.wait(0.1)
		scanMarquees()
	end
end)

local lastSlow = 0
local wasActive = nil

local function setStageOff()
	setVenueLighting(false)
	for _, r in ipairs(rigs) do
		if r.spot then r.spot.Enabled = false end
		if r.beam then r.beam.Enabled = false end
		r.lens.Material = Enum.Material.SmoothPlastic
		r.lens.Color = Color3.fromRGB(35, 35, 40)
		r.lens.Transparency = 0
	end
	if ballLight then ballLight.Enabled = false end
	for _, p in ipairs(panels) do
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(30, 30, 35)
	end
	for _, s in ipairs(sideLeds) do
		s.Material = Enum.Material.SmoothPlastic
		s.Color = Color3.fromRGB(30, 30, 35)
	end
	for _, p in ipairs(pars) do
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(35, 35, 40)
	end
	if stripMid then
		stripMid.Material = Enum.Material.SmoothPlastic
		stripMid.Color = Color3.fromRGB(30, 30, 35)
	end
	for _, e in ipairs(fogEmitters) do
		e.Enabled = false
	end
	for _, m in ipairs(marqueeScreens) do
		m.gui.Enabled = false
	end
	-- Backdrop Off
	for _, p in ipairs(outerParts) do
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(30, 35, 45)
	end
	for _, p in ipairs(midParts) do
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(25, 30, 40)
	end
	for _, p in ipairs(innerParts) do
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(30, 25, 40)
	end
	if centerGui then
		centerGui.Enabled = false
	end
end

local function restoreStageOn()
	setVenueLighting(true)
	for _, r in ipairs(rigs) do
		if r.spot then r.spot.Enabled = true end
		if r.beam then r.beam.Enabled = true end
		r.lens.Material = Enum.Material.Neon
		r.lens.Transparency = 0.2
	end
	if ballLight then ballLight.Enabled = true end
	for _, p in ipairs(panels) do p.Material = Enum.Material.Neon end
	for _, s in ipairs(sideLeds) do s.Material = Enum.Material.Neon end
	for _, p in ipairs(pars) do p.Material = Enum.Material.Neon end
	if stripMid then stripMid.Material = Enum.Material.Neon end
	for _, e in ipairs(fogEmitters) do e.Enabled = true end
	for _, m in ipairs(marqueeScreens) do
		m.gui.Enabled = true
	end
	for _, p in ipairs(outerParts) do
		p.Material = Enum.Material.Neon
	end
	for _, p in ipairs(midParts) do
		p.Material = Enum.Material.Neon
	end
	for _, p in ipairs(innerParts) do
		p.Material = Enum.Material.Neon
	end
	if centerGui then
		centerGui.Enabled = true
	end
end

RunService.RenderStepped:Connect(function()
	local active = isStageActive()

	if active ~= wasActive then
		wasActive = active
		if not active then
			setStageOff()
		else
			restoreStageOn()
		end
	end

	if not active then
		return
	end

	local t = os.clock()

	-- 1. Animasi halus Moving Heads (Gerakan rotasi + Sentrong Beam + SpotLight)
	for _, r in ipairs(rigs) do
		local pan = sin(t * r.ps + r.ph) * r.panR
		local tilt = r.tilt0 + sin(t * r.ts + r.ph * 1.7) * r.tiltR
		local cf = CFrame.new(r.pivot) * CFrame.Angles(0, r.yaw0 + pan, 0) * CFrame.Angles(tilt, 0, 0)
		local col = lightColor(t, r.ph)

		r.head.CFrame = cf
		r.lens.CFrame = cf * CFrame.new(0, 0, -1.1)
		r.lens.Color = col
		r.lens.Material = Enum.Material.Neon
		r.lens.Transparency = 0.2

		if r.spot then
			r.spot.Color = col
			r.spot.Enabled = true
		end

		if r.beam then
			r.beam.Color = ColorSequence.new(col)
			r.beam.Enabled = true
		end
	end

	-- 2. Rotasi halus Disco Ball dengan Ambient Shimmer
	local ballCF = CFrame.new(ballPos) * CFrame.Angles(0, t * 0.45, 0)
	ball.CFrame = ballCF
	if ballLight then
		ballLight.Color = lightColor(t, 0.5)
	end

	-- 3. Dynamic Audio Equalizer Bars Animation (~60 FPS)
	if #eqBars > 0 then
		local beat = max(0, sin(t * 3.14159 * 2.2)) ^ 4 * 0.25
		for _, item in ipairs(eqBars) do
			local i = item.index
			local freqSpeed = 3.2 + (i * 0.35)
			local bounce = 0.20 + 0.50 * abs(sin(t * freqSpeed + (i * 0.75)))
			local h = clamp(bounce + beat * (1 - abs(i - 6) / 6), 0.15, 0.96)
			item.frame.Size = UDim2.new(item.frame.Size.X.Scale, item.frame.Size.X.Offset, h, 0)
		end
	end

	-- 4. Visualizer LED Panels, Ring Colors & Par Lights (~15 Hz)
	if t - lastSlow > 0.066 then
		lastSlow = t
		for _, p in ipairs(panels) do
			local pos = p.Position
			local w = 0.5 + 0.5 * sin(t * 2.0 - pos.X * 0.18 + pos.Y * 0.3)
			p.Color = Color3.fromHSV(0.5 + 0.22 * (0.5 + 0.5 * sin(t * 0.5 + pos.X * 0.06)), 0.95 - 0.55 * w, 1)
		end
		for i, s in ipairs(sideLeds) do
			s.Color = hueColor(t, i * 1.3, 0.6)
		end
		local base = hueColor(t, 0, 0.9)
		for i, p in ipairs(pars) do
			local on = (math.floor(t * 5) + i) % 4 == 0
			p.Color = on and Color3.fromRGB(255, 255, 255) or base
		end
		if stripMid then stripMid.Color = base end
		local fogCol = Color3.fromHSV(0.5 + 0.25 * (0.5 + 0.5 * sin(t * 0.35)), 0.4, 1)
		for _, e in ipairs(fogEmitters) do
			e.Color = ColorSequence.new(fogCol)
		end

		-- Halus: Cincin neon panggung bernafas lembut (breathing glow)
		local outerCol = hueColor(t, 0.0, 0.85)
		local midCol = hueColor(t, 0.5, 0.85)
		local innerCol = hueColor(t, 1.2, 0.90)
		for _, p in ipairs(outerParts) do p.Color = outerCol end
		for _, p in ipairs(midParts) do p.Color = midCol end
		for _, p in ipairs(innerParts) do p.Color = innerCol end
	end

	-- 5. Animasi Scrolling Ticker Marquee ("Selamat datang AURALISM")
	local glowCol = hueColor(t, 0.2, 0.9)
	for _, m in ipairs(marqueeScreens) do
		local offset = (t * m.speed) % m.unitWidth
		for i, lbl in ipairs(m.labels) do
			lbl.Position = UDim2.new(0, (i - 1) * m.unitWidth - offset, 0, 0)
		end
		if m.topGlow then m.topGlow.BackgroundColor3 = glowCol end
		if m.btmGlow then m.btmGlow.BackgroundColor3 = glowCol end
	end
end)
