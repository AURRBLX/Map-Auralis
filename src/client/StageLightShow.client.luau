-- StageLightShow: animasi lampu, sinar, disco ball, panel LED, dan warna fog (client-side)
-- Jadwal: MATI pukul 06:00 (ClockTime = 6.00), NYALA pukul 17:42 (ClockTime = 17.70)
if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(0.5)

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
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

-- JADWAL WAKTU
local MORNING_OFF_TIME = 6.00   -- 06:00 Pagi (Mati)
local EVENING_ON_TIME  = 17.70  -- 17:42 Sore/Malam (Nyala: 17 + 42/60 = 17.70)

local function isStageActive()
	local ct = Lighting.ClockTime
	return (ct < MORNING_OFF_TIME or ct >= EVENING_ON_TIME)
end

-- folder untuk efek lokal (titik cahaya, disco)
local fx = workspace:FindFirstChild("StageFX")
if not fx then
	fx = Instance.new("Folder")
	fx.Name = "StageFX"
	fx.Parent = workspace
end

-- filter raycast: abaikan dekorasi stage & karakter pemain
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local function refreshFilter()
	local list = {fx}
	for _, n in ipairs({"Trusses", "Lighting", "LineArrays", "DiscoBall", "Fog", "StageMonitors"}) do
		local o = root:FindFirstChild(n)
		if o then table.insert(list, o) end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then table.insert(list, p.Character) end
	end
	params.FilterDescendantsInstances = list
end
refreshFilter()
local function hookPlayer(p)
	p.CharacterAdded:Connect(function() task.wait(0.2) refreshFilter() end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
Players.PlayerAdded:Connect(hookPlayer)

-- warna lampu: berputar cyan -> biru -> ungu, sesekali putih
local function lightColor(t, ph)
	local hue = 0.5 + 0.3 * (0.5 + 0.5 * sin(t * 0.35 + ph))
	local w = clamp((sin(t * 0.17 + ph * 2.3) - 0.75) / 0.25, 0, 1)
	return Color3.fromHSV(hue, 0.9 - 0.8 * w, 1)
end

local function makePool()
	local p = Instance.new("Part")
	p.Name = "LightPool"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.08, 3, 3)
	p.Material = Enum.Material.Neon
	p.Transparency = 0.55
	p.Anchored = true
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Parent = fx
	return p
end

-- ===== RIG MOVING HEAD =====
local rigs = {}
for _, rig in ipairs(rigsFolder:GetChildren()) do
	local head = rig:FindFirstChild("Head")
	local lens = rig:FindFirstChild("Lens")
	local core = rig:FindFirstChild("BeamCore")
	local halo = rig:FindFirstChild("BeamHalo")
	if head and lens and core and halo then
		table.insert(rigs, {
			head = head, lens = lens, core = core, halo = halo,
			spot = lens:FindFirstChildOfClass("SpotLight"),
			pivot = head.Position,
			yaw0 = rig:GetAttribute("BaseYaw") or 0,
			panR = rig:GetAttribute("PanRange") or 0.5,
			tilt0 = rig:GetAttribute("Tilt0") or -0.5,
			tiltR = rig:GetAttribute("TiltRange") or 0.3,
			ps = rig:GetAttribute("PanSpeed") or 0.5,
			ts = rig:GetAttribute("TiltSpeed") or 0.4,
			ph = rig:GetAttribute("Phase") or 0,
			pool = makePool(),
		})
	end
end

-- ===== DISCO BALL =====
local ballPos = ball.Position
local ballLight = ball:FindFirstChildOfClass("PointLight")
local discoRays = {}
local N = 20
local rayColors = {Color3.fromRGB(255,255,255), Color3.fromRGB(0,210,255), Color3.fromRGB(255,90,220), Color3.fromRGB(120,150,255), Color3.fromRGB(255,240,160)}
for i = 1, N do
	local y = -0.9 + 1.25 * (i - 1) / (N - 1)
	local r = math.sqrt(1 - y * y)
	local th = i * 2.399963
	local col = rayColors[(i % #rayColors) + 1]
	local beam = Instance.new("Part")
	beam.Name = "DiscoBeam"; beam.Size = Vector3.new(0.18, 0.18, 10); beam.Color = col
	beam.Material = Enum.Material.Neon; beam.Transparency = 0.88
	beam.Anchored = true; beam.CanCollide = false; beam.CanQuery = false; beam.CanTouch = false; beam.CastShadow = false
	beam.Parent = fx
	local dot = makePool()
	dot.Name = "DiscoDot"; dot.Color = col; dot.Transparency = 0.2
	local light
	if i % 3 == 0 then
		light = Instance.new("PointLight")
		light.Range = 7; light.Brightness = 1.2; light.Color = col
		light.Parent = dot
	end
	table.insert(discoRays, {dir = Vector3.new(r * math.cos(th), y, r * math.sin(th)), beam = beam, dot = dot, light = light})
end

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
local halo = backdrop:FindFirstChild("RingHalo")
local stripMid = panelsFolder:FindFirstChild("LEDStripMid")
local fogEmitters = {}
for _, d in ipairs(fogFolder:GetDescendants()) do
	if d:IsA("ParticleEmitter") then table.insert(fogEmitters, d) end
end

-- Barikade panggung
local barricade = workspace:FindFirstChild("StageBarricade")
local yellowStrip = barricade and barricade:FindFirstChild("StageBarricadeYellowStrip")

local lastSlow = 0
local wasActive = nil

local function setStageOff()
	-- Padamkan seluruh rig moving heads
	for _, r in ipairs(rigs) do
		if r.spot then r.spot.Enabled = false end
		r.core.Transparency = 1
		r.halo.Transparency = 1
		r.pool.Transparency = 1
		r.lens.Material = Enum.Material.SmoothPlastic
		r.lens.Color = Color3.fromRGB(35, 35, 40)
	end
	-- Padamkan disco ball
	if ballLight then ballLight.Enabled = false end
	for _, ray in ipairs(discoRays) do
		ray.beam.Transparency = 1
		ray.dot.Transparency = 1
		if ray.light then ray.light.Enabled = false end
	end
	-- Padamkan panel LED, dekor, fog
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
	if halo then
		halo.Material = Enum.Material.SmoothPlastic
		halo.Color = Color3.fromRGB(30, 30, 35)
	end
	if stripMid then
		stripMid.Material = Enum.Material.SmoothPlastic
		stripMid.Color = Color3.fromRGB(30, 30, 35)
	end
	for _, e in ipairs(fogEmitters) do
		e.Enabled = false
	end
	-- Padamkan lis barikade panggung
	if yellowStrip then
		for _, d in ipairs(yellowStrip:GetDescendants()) do
			if d:IsA("Light") then
				d.Enabled = false
			elseif d:IsA("BasePart") and d.Material == Enum.Material.Neon then
				d.Material = Enum.Material.SmoothPlastic
				d.Color = Color3.fromRGB(50, 45, 20)
			end
		end
	end
end

local function restoreStageOn()
	for _, r in ipairs(rigs) do
		if r.spot then r.spot.Enabled = true end
		r.lens.Material = Enum.Material.Neon
	end
	if ballLight then ballLight.Enabled = true end
	for _, ray in ipairs(discoRays) do
		if ray.light then ray.light.Enabled = true end
	end
	for _, p in ipairs(panels) do p.Material = Enum.Material.Neon end
	for _, s in ipairs(sideLeds) do s.Material = Enum.Material.Neon end
	for _, p in ipairs(pars) do p.Material = Enum.Material.Neon end
	if halo then halo.Material = Enum.Material.Neon end
	if stripMid then stripMid.Material = Enum.Material.Neon end
	for _, e in ipairs(fogEmitters) do e.Enabled = true end
	if yellowStrip then
		for _, d in ipairs(yellowStrip:GetDescendants()) do
			if d:IsA("Light") then
				d.Enabled = true
			elseif d:IsA("BasePart") then
				d.Material = Enum.Material.Neon
				d.Color = Color3.fromRGB(255, 195, 25)
			end
		end
	end
end

local function hueColor(t, offset, sat)
	local hue = 0.5 + 0.25 * (0.5 + 0.5 * sin(t * 0.5 + offset))
	return Color3.fromHSV(hue, sat or 0.85, 1)
end

RunService.RenderStepped:Connect(function()
	local active = isStageActive()

	-- Deteksi pergantian status
	if active ~= wasActive then
		wasActive = active
		if not active then
			setStageOff()
		else
			restoreStageOn()
		end
	end

	-- Jika sedang siang hari (pukul 06:00 s/d 17:42), jangan jalankan animasi/sinar
	if not active then
		return
	end

	local t = os.clock()

	-- moving heads
	for _, r in ipairs(rigs) do
		local pan = sin(t * r.ps + r.ph) * r.panR
		local tilt = r.tilt0 + sin(t * r.ts + r.ph * 1.7) * r.tiltR
		local cf = CFrame.new(r.pivot) * CFrame.Angles(0, r.yaw0 + pan, 0) * CFrame.Angles(tilt, 0, 0)
		local look = cf.LookVector
		local origin = cf.Position + look * 1.2
		local maxL = 95
		local hit = workspace:Raycast(origin, look * maxL, params)
		local L = hit and (hit.Position - origin).Magnitude or maxL
		local col = lightColor(t, r.ph)

		r.head.CFrame = cf
		r.lens.CFrame = cf * CFrame.new(0, 0, -1.1)
		r.lens.Color = col
		if r.spot then r.spot.Color = col end
		local beamCF = cf * CFrame.new(0, 0, -(1.2 + L / 2))
		r.core.Size = Vector3.new(0.45, 0.45, L)
		r.core.CFrame = beamCF
		r.core.Color = col
		r.core.Transparency = 0.78
		r.halo.Size = Vector3.new(2.2 + L * 0.03, 2.2 + L * 0.03, L)
		r.halo.CFrame = beamCF
		r.halo.Color = col
		r.halo.Transparency = 0.95

		if hit then
			local s = 2.5 + L * 0.07
			r.pool.Size = Vector3.new(0.08, s, s)
			r.pool.CFrame = CFrame.lookAt(hit.Position + hit.Normal * 0.05, hit.Position + hit.Normal) * CFrame.Angles(0, math.rad(90), 0)
			r.pool.Color = col
			r.pool.Transparency = 0.55
		else
			r.pool.Transparency = 1
		end
	end

	-- disco ball berputar, sinar & titik cahayanya ikut berputar
	local ballCF = CFrame.new(ballPos) * CFrame.Angles(0, t * 0.7, 0)
	ball.CFrame = ballCF
	if ballLight then ballLight.Color = lightColor(t, 0.5) end
	for _, ray in ipairs(discoRays) do
		local dir = ballCF:VectorToWorldSpace(ray.dir)
		local origin = ballPos + dir * 3.1
		local hit = workspace:Raycast(origin, dir * 120, params)
		local L = hit and (hit.Position - origin).Magnitude or 120
		ray.beam.Size = Vector3.new(0.18, 0.18, L)
		ray.beam.CFrame = CFrame.lookAt(origin, origin + dir) * CFrame.new(0, 0, -L / 2)
		ray.beam.Transparency = 0.88
		if hit then
			local s = 1 + L * 0.035
			ray.dot.Size = Vector3.new(0.08, s, s)
			ray.dot.CFrame = CFrame.lookAt(hit.Position + hit.Normal * 0.05, hit.Position + hit.Normal) * CFrame.Angles(0, math.rad(90), 0)
			ray.dot.Transparency = 0.15 + 0.25 * (0.5 + 0.5 * sin(t * 9 + L))
		else
			ray.dot.Transparency = 1
		end
	end

	-- bagian lambat (~15 Hz): panel LED, lampu kecil, halo ring, warna fog
	if t - lastSlow > 0.066 then
		lastSlow = t
		for _, p in ipairs(panels) do
			local pos = p.Position
			local w = 0.5 + 0.5 * sin(t * 2.2 - pos.X * 0.18 + pos.Y * 0.3)
			p.Color = Color3.fromHSV(0.5 + 0.22 * (0.5 + 0.5 * sin(t * 0.5 + pos.X * 0.06)), 0.95 - 0.55 * w, 1)
		end
		for i, s in ipairs(sideLeds) do
			s.Color = hueColor(t, i * 1.3, 0.6)
		end
		local base = hueColor(t, 0, 0.9)
		for i, p in ipairs(pars) do
			local on = (math.floor(t * 6) + i) % 4 == 0
			p.Color = on and Color3.fromRGB(255, 255, 255) or base
		end
		if halo then halo.Color = base end
		if stripMid then stripMid.Color = base end
		local fogCol = Color3.fromHSV(0.5 + 0.25 * (0.5 + 0.5 * sin(t * 0.35)), 0.4, 1)
		for _, e in ipairs(fogEmitters) do
			e.Color = ColorSequence.new(fogCol)
		end
	end
end)
