-- =========================================================================
-- ROBLOX VENUE GENERATOR: OUTDOOR BASKETBALL COURT & FESTIVAL NIGHT CONCERT
-- Upgraded to match ClearlyDev Festival Stage & Night Atmosphere
-- =========================================================================

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

-- 1. PENGATURAN TATA CAHAYA & BULAN (MOONLIT NIGHT ATMOSPHERE)
Lighting.ClockTime = 21.2
Lighting.Brightness = 1.3
Lighting.OutdoorAmbient = Color3.fromRGB(65, 75, 100)
Lighting.Ambient = Color3.fromRGB(45, 50, 65)
Lighting.GeographicLatitude = 25
Lighting.FogColor = Color3.fromRGB(25, 30, 50)
Lighting.FogStart = 150
Lighting.FogEnd = 1500

-- Sky & Moon
local sky = Lighting:FindFirstChild("Sky") or Instance.new("Sky")
sky.MoonAngularSize = 22
sky.SunAngularSize = 0
sky.Parent = Lighting

-- Bloom & Atmosphere Glare Reduction
local oldBloom = Lighting:FindFirstChild("ConcertBloom")
if oldBloom then oldBloom:Destroy() end

local defaultBloom = Lighting:FindFirstChild("Bloom") or Instance.new("BloomEffect")
defaultBloom.Name = "Bloom"
defaultBloom.Intensity = 0.35
defaultBloom.Size = 14
defaultBloom.Threshold = 1.4
defaultBloom.Parent = Lighting

local colorCorrection = Lighting:FindFirstChild("ConcertCC") or Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "ConcertCC"
colorCorrection.Brightness = 0.02
colorCorrection.Contrast = 0.08
colorCorrection.Saturation = -0.05
colorCorrection.TintColor = Color3.fromRGB(230, 235, 255)
colorCorrection.Parent = Lighting

local atmosphere = Lighting:FindFirstChild("Atmosphere")
if atmosphere then
    atmosphere.Density = 0.28
    atmosphere.Offset = 0.15
    atmosphere.Haze = 2
    atmosphere.Glare = 0.08
    atmosphere.Color = Color3.fromRGB(120, 135, 175)
    atmosphere.Decay = Color3.fromRGB(55, 65, 95)
end

local sunRays = Lighting:FindFirstChild("SunRays")
if sunRays then
    sunRays.Intensity = 0
end

-- 2. WADAH UTAMA
local function makePart(name, size, cf, color, material, parent, trans, canCollide)
    local p = Instance.new("Part")
    p.Name = name or "Part"
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Anchored = true
    p.CanCollide = (canCollide == nil) and true or canCollide
    p.Transparency = trans or 0
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent or Workspace
    return p
end

-- 3. LANTAI ASPAL AREA (GROUND BASE)
local ground = Workspace:FindFirstChild("MainGround") or makePart("MainGround", Vector3.new(220, 1, 220), CFrame.new(0, 0.5, 0), Color3.fromRGB(38, 40, 44), Enum.Material.Concrete)

-- 4. LAPANGAN BASKET OUTDOOR (STREETBALL STYLE)
local courtModel = Workspace:FindFirstChild("BasketballCourt") or Instance.new("Model")
courtModel.Name = "BasketballCourt"
courtModel.Parent = Workspace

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

-- 5. FESTIVAL CONCERT STAGE (CLEARLYDEV STYLE)
local stageModel = Workspace:FindFirstChild("ConcertStage") or Instance.new("Model")
stageModel.Name = "ConcertStage"
stageModel.Parent = Workspace

local stagePos = Vector3.new(0, 0, -55)
local djFloorY = stagePos.Y + 5.25
local trussColor = Color3.fromRGB(195, 200, 210)
local trussAccent = Color3.fromRGB(160, 165, 175)
local roofY = stagePos.Y + 43
local tX = 46

-- Platform
makePart("StageBase", Vector3.new(92, 5, 42), CFrame.new(stagePos + Vector3.new(0, 2.5, 0)), Color3.fromRGB(18, 18, 22), Enum.Material.Metal, stageModel)
makePart("StageFloorTop", Vector3.new(94, 0.5, 44), CFrame.new(stagePos + Vector3.new(0, 5.25, 0)), Color3.fromRGB(12, 12, 16), Enum.Material.DiamondPlate, stageModel)
local lipGlow = makePart("StageLip", Vector3.new(94, 0.4, 0.6), CFrame.new(stagePos + Vector3.new(0, 5.2, 22)), Color3.fromRGB(0, 180, 255), Enum.Material.Neon, stageModel)
lipGlow.Transparency = 0.2

-- 4 Truss Towers with X-Cross Bracing
for _, tp in ipairs({{x = -tX, z = 20}, {x = tX, z = 20}, {x = -tX, z = -20}, {x = tX, z = -20}}) do
    local bx = stagePos.X + tp.x
    local bz = stagePos.Z + tp.z
    local by = stagePos.Y + 5
    for _, ox in ipairs({-1.5, 1.5}) do
        for _, oz in ipairs({-1.5, 1.5}) do
            makePart("TrussVert", Vector3.new(0.6, 38, 0.6), CFrame.new(bx + ox, by + 19, bz + oz), trussColor, Enum.Material.Metal, stageModel)
        end
    end
end

-- Atap & Canopy
makePart("Canopy", Vector3.new(tX*2 + 6, 0.5, 42), CFrame.new(stagePos.X, roofY + 4, stagePos.Z), Color3.fromRGB(12, 12, 15), Enum.Material.Fabric, stageModel)

-- Bola Disko Gantung Raksasa
local discoBall = makePart("DiscoBall", Vector3.new(5.5, 5.5, 5.5), CFrame.new(stagePos.X, stagePos.Y + 31.5, stagePos.Z + 2), Color3.fromRGB(225, 230, 238), Enum.Material.Metal, stageModel, 0, false)
local sMesh = Instance.new("SpecialMesh")
sMesh.MeshType = Enum.MeshType.Sphere
sMesh.Parent = discoBall
local discoLight = Instance.new("PointLight")
discoLight.Color = Color3.fromRGB(230, 240, 255)
discoLight.Brightness = 1.8
discoLight.Range = 30
discoLight.Parent = discoBall

-- Retro Rainbow Portal & Dual LED Matrix Boards
local bgZ = stagePos.Z - 18.5
local bgCenterY = djFloorY + 12
makePart("BackdropWall", Vector3.new(78, 28, 1), CFrame.new(stagePos.X, bgCenterY + 2, bgZ - 1), Color3.fromRGB(15, 16, 20), Enum.Material.Metal, stageModel)

local stripeColors = {
    Color3.fromRGB(235, 45, 45), Color3.fromRGB(245, 140, 25), Color3.fromRGB(245, 230, 35),
    Color3.fromRGB(45, 215, 75), Color3.fromRGB(0, 215, 245), Color3.fromRGB(35, 85, 245),
    Color3.fromRGB(180, 40, 220)
}
for i, col in ipairs(stripeColors) do
    local sx = stagePos.X - ((#stripeColors * 2.2) / 2) + ((i - 1) * 2.2) + 1.1
    local sPart = makePart("ColorStripe", Vector3.new(2.1, 16, 0.4), CFrame.new(sx, bgCenterY, bgZ), col, Enum.Material.Neon, stageModel)
    sPart.Transparency = 0.1
end

-- Dual Matrix Panels
for _, side in ipairs({-1, 1}) do
    local pcx = stagePos.X + (side * 26)
    makePart("MatrixBoard", Vector3.new(18, 14, 0.8), CFrame.new(pcx, bgCenterY, bgZ), Color3.fromRGB(12, 14, 18), Enum.Material.Metal, stageModel)
    for r = 1, 3 do
        for c = 1, 4 do
            local bx = pcx - (side * 6.5) + ((c - 1) * 4.3 * side)
            local by = (bgCenterY - 4.5) + ((r - 1) * 4.4)
            makePart("LEDUnit", Vector3.new(3.6, 3.4, 0.4), CFrame.new(bx, by, bgZ + 0.45), Color3.fromRGB(0, 195, 255), Enum.Material.Neon, stageModel, 0.15)
        end
    end
end

-- Curved White DJ Console
local deskZ = stagePos.Z + 3
local deskY = djFloorY + 2.2
makePart("CenterDesk", Vector3.new(16, 4.4, 3.2), CFrame.new(stagePos.X, deskY, deskZ), Color3.fromRGB(248, 248, 252), Enum.Material.SmoothPlastic, stageModel)
makePart("DeskWingL", Vector3.new(6.5, 4.4, 2.8), CFrame.new(stagePos.X - 10.5, deskY, deskZ - 1) * CFrame.Angles(0, math.rad(-25), 0), Color3.fromRGB(248, 248, 252), Enum.Material.SmoothPlastic, stageModel)
makePart("DeskWingR", Vector3.new(6.5, 4.4, 2.8), CFrame.new(stagePos.X + 10.5, deskY, deskZ - 1) * CFrame.Angles(0, math.rad(25), 0), Color3.fromRGB(248, 248, 252), Enum.Material.SmoothPlastic, stageModel)

-- Tenda Samping Festival Putih
local tentX = stagePos.X + 54
local tentZ = stagePos.Z + 8
makePart("CanopyBase", Vector3.new(14, 1.2, 14), CFrame.new(tentX, 13.6, tentZ), Color3.fromRGB(250, 250, 255), Enum.Material.Fabric, stageModel)
local cPeak = makePart("CanopyPeak", Vector3.new(11, 4, 11), CFrame.new(tentX, 15.5, tentZ), Color3.fromRGB(250, 250, 255), Enum.Material.Fabric, stageModel)
local pMesh = Instance.new("SpecialMesh")
pMesh.MeshType = Enum.MeshType.Pyramid
pMesh.Parent = cPeak

-- Sound System (Speakers & Subs)
for _, sx in ipairs({-38, 38}) do
    for i = 1, 5 do
        makePart("ArraySpk", Vector3.new(7, 2.8, 4.5), CFrame.new(stagePos.X + sx, roofY - 8 - (i * 3.2), stagePos.Z + 15) * CFrame.Angles(math.rad(8), 0, 0), Color3.fromRGB(16, 16, 20), Enum.Material.Metal, stageModel)
    end
end
for x = -28, 28, 8 do
    makePart("Sub", Vector3.new(7, 3, 4.5), CFrame.new(stagePos.X + x, 1.5, stagePos.Z + 24), Color3.fromRGB(18, 18, 22), Enum.Material.Plastic, stageModel)
end

-- 6. TANGGA & BARIKADE
local stairsModel = Workspace:FindFirstChild("StageStairs") or Instance.new("Model")
stairsModel.Name = "StageStairs"
stairsModel.Parent = Workspace
for s = 1, 5 do
    local y = 1.0 + (s * 0.82) - 0.41
    local z = -36 + ((5 - s + 1) * 2.0) - 1.0
    makePart("Step", Vector3.new(10, 0.82, 2.0), CFrame.new(0, y, z), Color3.fromRGB(35, 38, 42), Enum.Material.Metal, stairsModel)
end

local barModel = Workspace:FindFirstChild("StageBarricade") or Instance.new("Model")
barModel.Name = "StageBarricade"
barModel.Parent = Workspace
makePart("BarTop", Vector3.new(56, 0.5, 0.5), CFrame.new(0, 5.2, -22), Color3.fromRGB(65, 70, 78), Enum.Material.Metal, barModel)

-- 7. LAMPU JALAN & PAGAR KELILING
local fenceModel = Workspace:FindFirstChild("PerimeterFence") or Instance.new("Model")
fenceModel.Name = "PerimeterFence"
fenceModel.Parent = Workspace

print("Complete Venue Script Synchronized!")
