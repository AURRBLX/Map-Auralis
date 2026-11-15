-- =========================================================================
-- ROBLOX VENUE GENERATOR: OUTDOOR BASKETBALL COURT & NIGHT CONCERT STAGE
-- Generated for Roblox Studio
-- =========================================================================

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

-- 1. PENGATURAN TATA CAHAYA MALAM HARI (SEJUK & NYAMAN DI MATA)
Lighting.ClockTime = 21.2
Lighting.Brightness = 0.8
Lighting.OutdoorAmbient = Color3.fromRGB(50, 55, 68)
Lighting.Ambient = Color3.fromRGB(35, 38, 48)
Lighting.FogEnd = 100000

-- Bloom & Glare Removal
local oldBloom = Lighting:FindFirstChild("ConcertBloom")
if oldBloom then oldBloom:Destroy() end

local defaultBloom = Lighting:FindFirstChild("Bloom") or Instance.new("BloomEffect")
defaultBloom.Name = "Bloom"
defaultBloom.Intensity = 0.1
defaultBloom.Size = 6
defaultBloom.Threshold = 1.5
defaultBloom.Parent = Lighting

local colorCorrection = Lighting:FindFirstChild("ConcertCC") or Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "ConcertCC"
colorCorrection.Brightness = 0
colorCorrection.Contrast = 0.05
colorCorrection.Saturation = 0.05
colorCorrection.Parent = Lighting

local atmosphere = Lighting:FindFirstChild("Atmosphere")
if atmosphere then
    atmosphere.Density = 0.25
    atmosphere.Haze = 0
    atmosphere.Glare = 0
end

local sunRays = Lighting:FindFirstChild("SunRays")
if sunRays then
    sunRays.Intensity = 0
end

-- 2. WADAH UTAMA MODEL
local oldModel = Workspace:FindFirstChild("Outdoor_Concert_Basketball_Night")
if oldModel then oldModel:Destroy() end

local rootModel = Instance.new("Model")
rootModel.Name = "Outdoor_Concert_Basketball_Night"

local function makePart(name, size, cf, color, material, parent, canCollide)
    local p = Instance.new("Part")
    p.Name = name or "Part"
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Anchored = true
    p.CanCollide = (canCollide == nil) and true or canCollide
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or rootModel
    return p
end

-- 3. LANTAI ASPAL AREA (GROUND BASE)
makePart("MainGround", Vector3.new(220, 1, 220), CFrame.new(0, 0.5, 0), Color3.fromRGB(38, 40, 44), Enum.Material.Concrete, rootModel)

-- 4. LAPANGAN BASKET OUTDOOR (STREETBALL STYLE)
local courtModel = Instance.new("Model")
courtModel.Name = "BasketballCourt"
courtModel.Parent = rootModel

local courtPos = Vector3.new(0, 1.05, 30)
makePart("CourtBorder", Vector3.new(96, 0.2, 62), CFrame.new(courtPos - Vector3.new(0, 0.05, 0)), Color3.fromRGB(180, 50, 40), Enum.Material.Concrete, courtModel)
makePart("CourtFloor", Vector3.new(88, 0.25, 54), CFrame.new(courtPos), Color3.fromRGB(28, 58, 108), Enum.Material.Concrete, courtModel)

local lMat = Enum.Material.SmoothPlastic
local lCol = Color3.fromRGB(245, 245, 245)
makePart("CenterLine", Vector3.new(0.6, 0.3, 54), CFrame.new(courtPos + Vector3.new(0, 0.08, 0)), lCol, lMat, courtModel)
local centerCircle = makePart("CenterCircle", Vector3.new(12, 0.28, 12), CFrame.new(courtPos + Vector3.new(0, 0.06, 0)), Color3.fromRGB(180, 50, 40), Enum.Material.Concrete, courtModel)
local centerCyl = Instance.new("CylinderMesh")
centerCyl.Parent = centerCircle

for _, side in ipairs({-1, 1}) do
    local keyX = courtPos.X + (side * 32)
    makePart("KeyArea", Vector3.new(20, 0.28, 16), CFrame.new(keyX, courtPos.Y + 0.04, courtPos.Z), Color3.fromRGB(180, 50, 40), Enum.Material.Concrete, courtModel)
    makePart("KeyBorder", Vector3.new(0.5, 0.3, 16), CFrame.new(courtPos.X + (side * 22), courtPos.Y + 0.08, courtPos.Z), lCol, lMat, courtModel)
end

local function createHoop(pos, dir)
    local hoopModel = Instance.new("Model")
    hoopModel.Name = "Hoop"
    hoopModel.Parent = courtModel

    makePart("PoleBase", Vector3.new(3, 1, 3), CFrame.new(pos + Vector3.new(0, 0.5, 0)), Color3.fromRGB(20, 20, 20), Enum.Material.Metal, hoopModel)
    makePart("MainPole", Vector3.new(1.6, 15, 1.6), CFrame.new(pos + Vector3.new(0, 7.5, 0)), Color3.fromRGB(25, 25, 28), Enum.Material.Metal, hoopModel)
    
    local armOffset = dir * 3.5
    makePart("OverhangArm", Vector3.new(1.4, 1.4, 4), CFrame.new(pos + Vector3.new(0, 14, 0) + armOffset/2), Color3.fromRGB(25, 25, 28), Enum.Material.Metal, hoopModel)
    
    local boardPos = pos + Vector3.new(0, 14.5, 0) + armOffset
    local backboard = makePart("Backboard", Vector3.new(0.4, 6, 8.5), CFrame.new(boardPos) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(225, 235, 250), Enum.Material.Glass, hoopModel)
    backboard.Transparency = 0.3
    
    makePart("BoardFrame", Vector3.new(0.45, 2.5, 3.5), CFrame.new(boardPos + (dir * 0.1)) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 60, 20), Enum.Material.SmoothPlastic, hoopModel)

    local rimPos = boardPos + (dir * 2.2) - Vector3.new(0, 1.5, 0)
    makePart("Rim", Vector3.new(2.8, 0.4, 2.8), CFrame.new(rimPos), Color3.fromRGB(190, 45, 15), Enum.Material.Neon, hoopModel, false)
    
    local net = makePart("Net", Vector3.new(2, 2.4, 2), CFrame.new(rimPos - Vector3.new(0, 1.2, 0)), Color3.fromRGB(255, 255, 255), Enum.Material.Fabric, hoopModel, false)
    net.Transparency = 0.4
end

createHoop(courtPos + Vector3.new(-44, 0, 0), Vector3.new(1, 0, 0))
createHoop(courtPos + Vector3.new(44, 0, 0), Vector3.new(-1, 0, 0))

-- 5. PANGGUNG KONSER (CONCERT STAGE)
local stageModel = Instance.new("Model")
stageModel.Name = "ConcertStage"
stageModel.Parent = rootModel

local stagePos = Vector3.new(0, 3, -55)
makePart("StageBase", Vector3.new(84, 4, 38), CFrame.new(stagePos), Color3.fromRGB(20, 20, 24), Enum.Material.WoodPlanks, stageModel)
makePart("StageTrim", Vector3.new(86, 0.6, 40), CFrame.new(stagePos + Vector3.new(0, 2.1, 0)), Color3.fromRGB(15, 15, 18), Enum.Material.Metal, stageModel)

local trussCol = Color3.fromRGB(80, 85, 95)
makePart("TrussFL", Vector3.new(2.8, 32, 2.8), CFrame.new(stagePos + Vector3.new(-40, 16, 17)), trussCol, Enum.Material.DiamondPlate, stageModel)
makePart("TrussFR", Vector3.new(2.8, 32, 2.8), CFrame.new(stagePos + Vector3.new(40, 16, 17)), trussCol, Enum.Material.DiamondPlate, stageModel)
makePart("TrussBL", Vector3.new(2.8, 32, 2.8), CFrame.new(stagePos + Vector3.new(-40, 16, -17)), trussCol, Enum.Material.DiamondPlate, stageModel)
makePart("TrussBR", Vector3.new(2.8, 32, 2.8), CFrame.new(stagePos + Vector3.new(40, 16, -17)), trussCol, Enum.Material.DiamondPlate, stageModel)
makePart("RoofGrid", Vector3.new(86, 1, 40), CFrame.new(stagePos + Vector3.new(0, 32.5, 0)), Color3.fromRGB(15, 15, 18), Enum.Material.Fabric, stageModel)

makePart("LEDBackdrop", Vector3.new(72, 25, 1.2), CFrame.new(stagePos + Vector3.new(0, 15, -16)), Color3.fromRGB(70, 18, 95), Enum.Material.Neon, stageModel)

for _, xSide in ipairs({-35, 35}) do
    for i = 1, 5 do
        local spk = makePart("ArraySpeaker", Vector3.new(7, 3, 4.5), CFrame.new(stagePos + Vector3.new(xSide, 23 - (i * 3.4), 14)) * CFrame.Angles(math.rad(10), 0, 0), Color3.fromRGB(18, 18, 20), Enum.Material.Metal, stageModel)
        makePart("SpeakerGrill", Vector3.new(6.6, 2.6, 0.2), spk.CFrame * CFrame.new(0, 0, 2.3), Color3.fromRGB(38, 38, 42), Enum.Material.DiamondPlate, stageModel)
    end
end

for x = -30, 30, 10 do
    makePart("Subwoofer", Vector3.new(8.5, 3, 4.5), CFrame.new(stagePos.X + x, 1.5, stagePos.Z + 21), Color3.fromRGB(22, 22, 25), Enum.Material.Plastic, stageModel)
end

local djTable = makePart("DJBooth", Vector3.new(10, 3.8, 3.5), CFrame.new(stagePos + Vector3.new(0, 3.9, 1)), Color3.fromRGB(25, 25, 30), Enum.Material.Metal, stageModel)
makePart("DJMixer", Vector3.new(8, 0.3, 2.5), CFrame.new(stagePos + Vector3.new(0, 5.9, 1)), Color3.fromRGB(45, 45, 50), Enum.Material.SmoothPlastic, stageModel)
makePart("DJLaptop", Vector3.new(2.2, 0.2, 1.6), CFrame.new(stagePos + Vector3.new(-2.5, 6.1, 1)), Color3.fromRGB(200, 200, 200), Enum.Material.Metal, stageModel)
makePart("LaptopScreen", Vector3.new(2.2, 1.5, 0.1), CFrame.new(stagePos + Vector3.new(-2.5, 6.9, 0.2)), Color3.fromRGB(0, 140, 170), Enum.Material.Neon, stageModel)

local concertColors = {
    Color3.fromRGB(255, 0, 128),
    Color3.fromRGB(0, 240, 255),
    Color3.fromRGB(255, 225, 0),
    Color3.fromRGB(170, 0, 255)
}

for idx, lx in ipairs({-30, -18, -6, 6, 18, 30}) do
    local cCol = concertColors[(idx % #concertColors) + 1]
    local fixture = makePart("StageLight", Vector3.new(1.8, 1.8, 2.2), CFrame.new(stagePos + Vector3.new(lx, 30, 16)), Color3.fromRGB(20, 20, 22), Enum.Material.Metal, stageModel)
    local bulb = makePart("StageBulb", Vector3.new(1.4, 1.4, 0.3), fixture.CFrame * CFrame.new(0, 0, 1.1), cCol, Enum.Material.Neon, stageModel)
    bulb.Transparency = 0.2
    
    local sl = Instance.new("SpotLight")
    sl.Color = cCol
    sl.Brightness = 2.0
    sl.Range = 65
    sl.Angle = 60
    sl.Face = Enum.NormalId.Front
    sl.Shadows = true
    sl.Parent = bulb

    local beam = makePart("LaserSkyBeam", Vector3.new(0.8, 85, 0.8), CFrame.new(stagePos + Vector3.new(lx, 44, -4)) * CFrame.Angles(math.rad(24), 0, math.rad(lx * 0.7)), cCol, Enum.Material.Neon, stageModel, false)
    beam.Transparency = 0.88
end

-- 6. TANGGA NAIK KE PANGGUNG
local stairsModel = Instance.new("Model")
stairsModel.Name = "StageStairs"
stairsModel.Parent = rootModel

local stairWidth = 10
local numSteps = 5
local stepHeight = 0.82
local stepDepth = 2.0

for step = 1, numSteps do
    local y = 1.0 + (step * stepHeight) - (stepHeight / 2)
    local z = -36 + ((numSteps - step + 1) * stepDepth) - (stepDepth / 2)
    makePart("StairStep_" .. step, Vector3.new(stairWidth, stepHeight, stepDepth), CFrame.new(0, y, z), Color3.fromRGB(35, 38, 42), Enum.Material.Metal, stairsModel)
    
    local strip = makePart("StepStrip", Vector3.new(stairWidth - 0.4, 0.05, 0.25), CFrame.new(0, y + (stepHeight / 2) + 0.03, z + (stepDepth / 2) - 0.15), Color3.fromRGB(240, 190, 40), Enum.Material.Neon, stairsModel, false)
    strip.Transparency = 0.3
end

for _, sideX in ipairs({-(stairWidth/2 + 0.4), (stairWidth/2 + 0.4)}) do
    for s = 1, numSteps, 2 do
        local y = 1.0 + (s * stepHeight) + 1.8
        local z = -36 + ((numSteps - s + 1) * stepDepth) - (stepDepth / 2)
        makePart("RailPost", Vector3.new(0.4, 3.6, 0.4), CFrame.new(sideX, y, z), Color3.fromRGB(50, 55, 60), Enum.Material.Metal, stairsModel)
    end
    local railLen = math.sqrt((numSteps * stepHeight)^2 + (numSteps * stepDepth)^2) + 2
    local railAngle = math.atan2(numSteps * stepHeight, numSteps * stepDepth)
    local midY = 1.0 + ((numSteps * stepHeight) / 2) + 3.2
    local midZ = -36 + ((numSteps * stepDepth) / 2)
    makePart("Handrail", Vector3.new(0.5, 0.5, railLen), CFrame.new(sideX, midY, midZ) * CFrame.Angles(railAngle, 0, 0), Color3.fromRGB(60, 65, 70), Enum.Material.Metal, stairsModel)
end

-- 7. PEMBATAS BESI DI DEPAN STAGE DENGAN LORONG KIRI-KANAN
local barricadeModel = Instance.new("Model")
barricadeModel.Name = "StageBarricade"
barricadeModel.Parent = rootModel

local barZ = -22
local barHeight = 4.2
local barWidth = 56
local barColor = Color3.fromRGB(65, 70, 78)

makePart("TopRail", Vector3.new(barWidth, 0.5, 0.5), CFrame.new(0, barHeight + 1, barZ), barColor, Enum.Material.Metal, barricadeModel)
makePart("BottomRail", Vector3.new(barWidth, 0.5, 0.5), CFrame.new(0, 1.6, barZ), barColor, Enum.Material.Metal, barricadeModel)

for x = -26, 26, 6.5 do
    makePart("BarPost", Vector3.new(0.5, barHeight, 0.5), CFrame.new(x, (barHeight/2) + 1, barZ), barColor, Enum.Material.Metal, barricadeModel)
    makePart("BasePlate", Vector3.new(1.2, 0.2, 3.5), CFrame.new(x, 1.1, barZ + 0.8), Color3.fromRGB(45, 48, 52), Enum.Material.DiamondPlate, barricadeModel)
end

local meshPlate = makePart("BarricadeMesh", Vector3.new(barWidth - 1, barHeight - 0.8, 0.2), CFrame.new(0, (barHeight/2) + 1.2, barZ), Color3.fromRGB(55, 60, 65), Enum.Material.DiamondPlate, barricadeModel)
meshPlate.Transparency = 0.4

-- 8. TIANG LAMPU STADION LAPANGAN
local floodModel = Instance.new("Model")
floodModel.Name = "StadiumFloodlights"
floodModel.Parent = rootModel

local function createStadiumTower(pos, angleDeg)
    local tower = Instance.new("Model")
    tower.Name = "Tower"
    tower.Parent = floodModel

    makePart("TowerMast", Vector3.new(2.4, 40, 2.4), CFrame.new(pos + Vector3.new(0, 20, 0)), Color3.fromRGB(45, 50, 55), Enum.Material.Metal, tower)
    local headCF = CFrame.new(pos + Vector3.new(0, 40, 0)) * CFrame.Angles(0, math.rad(angleDeg), 0) * CFrame.Angles(math.rad(-30), 0, 0)
    local head = makePart("LampBank", Vector3.new(12, 4, 2.5), headCF, Color3.fromRGB(30, 32, 36), Enum.Material.Metal, tower)
    local bulb = makePart("LampPanel", Vector3.new(11, 3.2, 0.4), head.CFrame * CFrame.new(0, 0, -1.3), Color3.fromRGB(225, 220, 205), Enum.Material.SmoothPlastic, tower)

    local sl = Instance.new("SpotLight")
    sl.Color = Color3.fromRGB(255, 250, 240)
    sl.Brightness = 2.5
    sl.Range = 100
    sl.Angle = 80
    sl.Face = Enum.NormalId.Back
    sl.Shadows = true
    sl.Parent = bulb
end

createStadiumTower(Vector3.new(-65, 0, 65), -135)
createStadiumTower(Vector3.new(65, 0, 65), 135)
createStadiumTower(Vector3.new(-65, 0, -10), -45)
createStadiumTower(Vector3.new(65, 0, -10), 45)

-- 9. LAMPU JALAN WARNA KUNING
local streetLampsModel = Instance.new("Model")
streetLampsModel.Name = "StreetLamps"
streetLampsModel.Parent = rootModel

local streetWarmYellow = Color3.fromRGB(255, 215, 75)

local function createStreetLamp(x, z, rotY)
    local lamp = Instance.new("Model")
    lamp.Name = "StreetLamp"
    lamp.Parent = streetLampsModel

    local basePos = Vector3.new(x, 1, z)
    makePart("LampBase", Vector3.new(2, 0.6, 2), CFrame.new(basePos + Vector3.new(0, 0.3, 0)), Color3.fromRGB(28, 30, 32), Enum.Material.Metal, lamp)
    makePart("LampPole", Vector3.new(1.1, 16, 1.1), CFrame.new(basePos + Vector3.new(0, 8.3, 0)), Color3.fromRGB(35, 38, 42), Enum.Material.Metal, lamp)
    
    local armCF = CFrame.new(basePos + Vector3.new(0, 16.5, 0)) * CFrame.Angles(0, math.rad(rotY or 0), 0)
    local arm = makePart("LampArm", Vector3.new(0.9, 0.9, 3.5), armCF * CFrame.new(0, 0, 1.5) * CFrame.Angles(math.rad(-15), 0, 0), Color3.fromRGB(35, 38, 42), Enum.Material.Metal, lamp)
    
    local headPos = arm.CFrame * CFrame.new(0, -0.4, 1.6)
    makePart("LanternHead", Vector3.new(2.2, 0.8, 2.2), headPos, Color3.fromRGB(25, 26, 28), Enum.Material.Metal, lamp)
    
    local bulb = makePart("WarmBulb", Vector3.new(1.6, 0.5, 1.6), headPos * CFrame.new(0, -0.5, 0), streetWarmYellow, Enum.Material.Neon, lamp)
    bulb.Transparency = 0.1

    local spot = Instance.new("SpotLight")
    spot.Color = streetWarmYellow
    spot.Brightness = 2.2
    spot.Range = 36
    spot.Angle = 80
    spot.Face = Enum.NormalId.Bottom
    spot.Shadows = true
    spot.Parent = bulb

    local point = Instance.new("PointLight")
    point.Color = streetWarmYellow
    point.Brightness = 1.0
    point.Range = 22
    point.Parent = bulb
end

createStreetLamp(-14, 122, 90)
createStreetLamp(14, 122, -90)
createStreetLamp(-14, 106, 90)
createStreetLamp(14, 106, -90)
createStreetLamp(-50, 40, 90)
createStreetLamp(50, 40, -90)
createStreetLamp(-50, -5, 90)
createStreetLamp(50, -5, -90)
createStreetLamp(-38, -25, 45)
createStreetLamp(38, -25, -45)

-- 10. PAGAR KELILING DENGAN LIST KUNING
local fenceModel = Instance.new("Model")
fenceModel.Name = "PerimeterFence"
fenceModel.Parent = rootModel

local fenceCol = Color3.fromRGB(85, 90, 95)
local postCol = Color3.fromRGB(38, 40, 44)
local fHeight = 12
local span = 200
local halfSpan = span / 2

local function buildFence(startP, endP)
    local delta = (endP - startP)
    local len = delta.Magnitude
    local cf = CFrame.lookAt((startP + endP)/2, endP)

    local wire = makePart("FenceMesh", Vector3.new(0.35, fHeight, len), cf * CFrame.new(0, fHeight/2, 0), fenceCol, Enum.Material.DiamondPlate, fenceModel)
    wire.Transparency = 0.52

    local topRail = makePart("TopRail", Vector3.new(0.6, 0.6, len), cf * CFrame.new(0, fHeight, 0), postCol, Enum.Material.Metal, fenceModel)

    local spacing = 16
    for d = 0, len, spacing do
        local pPos = startP + (delta.Unit * d) + Vector3.new(0, fHeight/2, 0)
        makePart("Post", Vector3.new(1, fHeight + 1, 1), CFrame.new(pPos), postCol, Enum.Material.Metal, fenceModel)
    end
end

buildFence(Vector3.new(-halfSpan, 1, -halfSpan), Vector3.new(-halfSpan, 1, halfSpan))
buildFence(Vector3.new(halfSpan, 1, -halfSpan), Vector3.new(halfSpan, 1, halfSpan))
buildFence(Vector3.new(-halfSpan, 1, -halfSpan), Vector3.new(halfSpan, 1, -halfSpan))
buildFence(Vector3.new(-halfSpan, 1, halfSpan), Vector3.new(-15, 1, halfSpan))
buildFence(Vector3.new(15, 1, halfSpan), Vector3.new(halfSpan, 1, halfSpan))

makePart("GatePillarL", Vector3.new(3, 16, 3), CFrame.new(-15, 8, halfSpan), Color3.fromRGB(40, 42, 46), Enum.Material.Concrete, fenceModel)
makePart("GatePillarR", Vector3.new(3, 16, 3), CFrame.new(15, 8, halfSpan), Color3.fromRGB(40, 42, 46), Enum.Material.Concrete, fenceModel)
makePart("GateArch", Vector3.new(33, 2.5, 3), CFrame.new(0, 16, halfSpan), Color3.fromRGB(28, 30, 34), Enum.Material.Metal, fenceModel)
local sign = makePart("NeonSign", Vector3.new(20, 3.5, 0.6), CFrame.new(0, 15.5, halfSpan + 0.8), Color3.fromRGB(0, 150, 180), Enum.Material.Neon, fenceModel)

-- List Neon Kuning di Pagar Luar
local fenceStripsModel = Instance.new("Model")
fenceStripsModel.Name = "FenceLightStrips"
fenceStripsModel.Parent = rootModel

local fenceY = 13.1
local warmYellow = Color3.fromRGB(255, 205, 55)

local function makeFenceStrip(p1, p2)
    local delta = (p2 - p1)
    local len = delta.Magnitude
    local cf = CFrame.lookAt((p1 + p2)/2, p2)
    
    local strip = makePart("YellowStrip", Vector3.new(0.4, 0.4, len), cf, warmYellow, Enum.Material.Neon, fenceStripsModel, false)
    strip.Transparency = 0.15

    local numLights = math.floor(len / 35)
    for i = 1, numLights do
        local lPos = p1 + (delta.Unit * (i * (len / (numLights + 1))))
        local lightPart = makePart("AccentLightPart", Vector3.new(0.5, 0.5, 0.5), CFrame.new(lPos), warmYellow, Enum.Material.Neon, fenceStripsModel, false)
        lightPart.Transparency = 1
        
        local pl = Instance.new("PointLight")
        pl.Color = warmYellow
        pl.Brightness = 1.0
        pl.Range = 20
        pl.Parent = lightPart
    end
end

makeFenceStrip(Vector3.new(-halfSpan, fenceY, -halfSpan), Vector3.new(-halfSpan, fenceY, halfSpan))
makeFenceStrip(Vector3.new(halfSpan, fenceY, -halfSpan), Vector3.new(halfSpan, fenceY, halfSpan))
makeFenceStrip(Vector3.new(-halfSpan, fenceY, -halfSpan), Vector3.new(halfSpan, fenceY, -halfSpan))
makeFenceStrip(Vector3.new(-halfSpan, fenceY, halfSpan), Vector3.new(-15, fenceY, halfSpan))
makeFenceStrip(Vector3.new(15, fenceY, halfSpan), Vector3.new(halfSpan, fenceY, halfSpan))

-- 11. JALUR MASUK & SPAWN LOCATION LUAR GERBANG
local pathway = makePart("EntrancePathway", Vector3.new(44, 1, 35), CFrame.new(0, 0.5, halfSpan + 15), Color3.fromRGB(40, 42, 46), Enum.Material.Concrete, rootModel)

for _, x in ipairs({-20, 20}) do
    local bollard = makePart("EntranceBollard", Vector3.new(1.4, 4.5, 1.4), CFrame.new(x, 2.75, halfSpan + 15), Color3.fromRGB(30, 32, 35), Enum.Material.Metal, rootModel)
    local bulb = makePart("Bulb", Vector3.new(1.1, 0.8, 1.1), bollard.CFrame * CFrame.new(0, 2.3, 0), Color3.fromRGB(0, 230, 255), Enum.Material.Neon, rootModel, false)
    local pl = Instance.new("PointLight")
    pl.Color = Color3.fromRGB(0, 230, 255)
    pl.Brightness = 2.0
    pl.Range = 20
    pl.Parent = bulb
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "EntranceSpawn"
spawn.Size = Vector3.new(10, 0.5, 10)
spawn.CFrame = CFrame.lookAt(Vector3.new(0, 1.25, halfSpan + 16), Vector3.new(0, 1.25, halfSpan))
spawn.Color = Color3.fromRGB(48, 52, 58)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Anchored = true
spawn.CanCollide = true
spawn.TopSurface = Enum.SurfaceType.Smooth
spawn.Parent = rootModel

rootModel.Parent = Workspace
print("Venue setup complete!")
