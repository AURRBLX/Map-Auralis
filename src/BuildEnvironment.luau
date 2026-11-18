-- =========================================================================
-- ROBLOX VENUE GENERATOR: OUTDOOR BASKETBALL COURT & FESTIVAL NIGHT CONCERT
-- Clear Moonlit Night Venue (Clean & Dry Surface, No Rain/Puddles)
-- =========================================================================

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Terrain = Workspace.Terrain

-- 1. PENGATURAN TATA CAHAYA & BULAN MALAM CERAH (CLEAR MOONLIT NIGHT)
Lighting.ClockTime = 21.2
Lighting.Brightness = 1.3
Lighting.OutdoorAmbient = Color3.fromRGB(65, 75, 100)
Lighting.Ambient = Color3.fromRGB(45, 50, 65)
Lighting.GeographicLatitude = 25
Lighting.FogColor = Color3.fromRGB(25, 30, 50)
Lighting.FogStart = 150
Lighting.FogEnd = 1500
Lighting.EnvironmentSpecularScale = 1.0
Lighting.EnvironmentDiffuseScale = 1.0

local sky = Lighting:FindFirstChildOfClass("Sky")
if sky then
    sky.MoonAngularSize = 22
    sky.SunAngularSize = 0
end

local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
if atmo then
    atmo.Density = 0.28
    atmo.Haze = 2.0
    atmo.Glare = 0.08
    atmo.Offset = 0.15
    atmo.Color = Color3.fromRGB(120, 135, 175)
    atmo.Decay = Color3.fromRGB(55, 65, 95)
end

local bloom = Lighting:FindFirstChild("Bloom")
if bloom then
    bloom.Intensity = 0.35
    bloom.Size = 14
    bloom.Threshold = 1.4
end

local cc = Lighting:FindFirstChild("ConcertCC")
if cc then
    cc.Brightness = 0.02
    cc.Contrast = 0.08
    cc.Saturation = -0.05
    cc.TintColor = Color3.fromRGB(230, 235, 255)
end

-- 2. HAPUS CUACA HUJAN & AWAN JIKA ADA
local weather = Workspace:FindFirstChild("WeatherSystem")
if weather then weather:Destroy() end

local clouds = Terrain:FindFirstChildOfClass("Clouds")
if clouds then clouds:Destroy() end

-- 3. PASTIKAN LANTAI BERSIH & KERING (REFLECTANCE = 0)
local ground = Workspace:FindFirstChild("MainGround")
if ground then ground.Reflectance = 0 end

local pathway = Workspace:FindFirstChild("EntrancePathway")
if pathway then pathway.Reflectance = 0 end

local court = Workspace:FindFirstChild("BasketballCourt")
if court then
    for _, desc in ipairs(court:GetDescendants()) do
        if desc:IsA("BasePart") then desc.Reflectance = 0 end
    end
end

-- 4. VERIFIKASI SISTEM LAMPU CREATOR STORE & LIS KUNING STAGE BARRICADE
local venueLamps = Workspace:FindFirstChild("VenueStreetLamps")
if venueLamps then
    for _, desc in ipairs(venueLamps:GetDescendants()) do
        if desc:IsA("BasePart") then desc.Anchored = true end
    end
end

local floodlights = Workspace:FindFirstChild("VenueFloodlights")
if floodlights then
    for _, desc in ipairs(floodlights:GetDescendants()) do
        if desc:IsA("BasePart") then desc.Anchored = true end
    end
end

local barricade = Workspace:FindFirstChild("StageBarricade")
if barricade then
    local yellowStrip = barricade:FindFirstChild("StageBarricadeYellowStrip")
    if yellowStrip then
        for _, desc in ipairs(yellowStrip:GetDescendants()) do
            if desc:IsA("BasePart") then desc.Anchored = true end
        end
    end
end

-- 5. VERIFIKASI RING BASKET CREATOR STORE
if court then
    local hl = court:FindFirstChild("BasketballHoop_Left")
    if hl then
        for _, desc in ipairs(hl:GetDescendants()) do
            if desc:IsA("BasePart") then desc.Anchored = true end
        end
    end
    local hr = court:FindFirstChild("BasketballHoop_Right")
    if hr then
        for _, desc in ipairs(hr:GetDescendants()) do
            if desc:IsA("BasePart") then desc.Anchored = true end
        end
    end
end

-- 6. VERIFIKASI JADWAL OTOMASI LAMPU PANGGUNG
local stage = Workspace:FindFirstChild("ConcertStage")
if stage then
    local schedule = stage:FindFirstChild("StageLightingSchedule")
    if schedule then
        schedule.Enabled = true
    end
end

-- 7. VERIFIKASI PAPAN NAMA AURALIS
local sign = Workspace:FindFirstChild("AuralisSign")
if sign then
    for _, desc in ipairs(sign:GetDescendants()) do
        if desc:IsA("BasePart") then desc.Anchored = true end
    end
end

print("Clear Moonlit Night Venue Synchronized (Clean & Dry, Hoops, Lights, Stage Schedule & Signature Auralis Sign Verified)!")
