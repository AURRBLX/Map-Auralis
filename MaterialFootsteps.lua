-- MaterialFootsteps LocalScript
-- Hanya memutar suara langkah realistis & jelas pada: Rumput, Dedaunan, Lumpur, Pasir, Tanah, dan Kayu
-- Seluruh material lainnya (Besi, Beton, Semen, Lapangan, Plastik, dll.) 100% senyap tanpa suara langkah

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

local runningSound = rootPart:WaitForChild("Running", 10)
if not runningSound then
    runningSound = Instance.new("Sound")
    runningSound.Name = "Running"
    runningSound.Looped = true
    runningSound.Parent = rootPart
end

local landingSound = rootPart:FindFirstChild("Landing")

-- Hanya material alami & kayu yang memiliki suara (dibuat jernih, tajam & realistis)
local ALLOWED_MATERIALS = {
    -- Rumput (Grass) - Suara desiran rumput segar & jelas
    [Enum.Material.Grass]         = { id = "rbxassetid://7003103879", vol = 0.85 },
    -- Dedaunan (LeafyGrass) - Suara dedaunan & ranting halus
    [Enum.Material.LeafyGrass]    = { id = "rbxassetid://9114514963", vol = 0.85 },
    -- Lumpur (Mud) - Suara langkah becek/lumpur basah realistis
    [Enum.Material.Mud]           = { id = "rbxassetid://6877241052", vol = 0.90 },
    -- Pasir (Sand) - Suara gesekan butiran pasir lembut
    [Enum.Material.Sand]          = { id = "rbxassetid://265653329",  vol = 0.85 },
    [Enum.Material.Salt]          = { id = "rbxassetid://265653329",  vol = 0.85 },
    -- Tanah (Ground / Dirt) - Suara pijakan tanah padat alami
    [Enum.Material.Ground]        = { id = "rbxassetid://4359859902", vol = 0.85 },
    -- Kayu & Papan Kayu (Wood) - Suara ketukan papan kayu solid
    [Enum.Material.Wood]          = { id = "rbxassetid://7002935061", vol = 0.80 },
    [Enum.Material.WoodPlanks]    = { id = "rbxassetid://7002935061", vol = 0.80 },
}

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = {character}
rayParams.IgnoreWater = true

local function getFloorMaterial()
    local mat = humanoid.FloorMaterial
    if mat ~= Enum.Material.Air then
        return mat
    end
    local origin = rootPart.Position
    local direction = Vector3.new(0, -4.5, 0)
    local result = workspace:Raycast(origin, direction, rayParams)
    if result and result.Instance and result.Instance.CanCollide then
        return result.Material
    end
    return nil
end

local currentSoundId = ""
local currentAllowed = false

local function updateFootstepSound()
    local mat = getFloorMaterial()
    local soundInfo = mat and ALLOWED_MATERIALS[mat]
    
    if soundInfo then
        currentAllowed = true
        if currentSoundId ~= soundInfo.id then
            currentSoundId = soundInfo.id
            runningSound.SoundId = soundInfo.id
        end
        runningSound.Volume = soundInfo.vol
        if landingSound then
            landingSound.SoundId = soundInfo.id
            landingSound.Volume = soundInfo.vol
        end
    else
        -- Seluruh material lainnya (Besi, Beton, Semen, Plastik, dll.) SENYAP TOTAL
        currentAllowed = false
        currentSoundId = ""
        runningSound.Volume = 0
        if landingSound then
            landingSound.Volume = 0
        end
    end
end

humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(updateFootstepSound)

humanoid.StateChanged:Connect(function(oldState, newState)
    if newState == Enum.HumanoidStateType.Running or newState == Enum.HumanoidStateType.RunningNoPhysics then
        updateFootstepSound()
    end
end)

humanoid.Running:Connect(function(speed)
    updateFootstepSound()
end)

-- Memastikan suara tetap 0 (mute) saat berada di material yang tidak diizinkan
RunService.Heartbeat:Connect(function()
    if not currentAllowed and runningSound.Volume > 0 then
        runningSound.Volume = 0
    end
end)

updateFootstepSound()
