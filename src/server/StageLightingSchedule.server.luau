-- =========================================================================
-- VENUE & STAGE LIGHTING SCHEDULE CONTROLLER
-- Turns OFF venue & stage lights at morning 06:00 (ClockTime = 6.00)
-- Turns ON venue & stage lights at evening 17:42 (ClockTime = 17.70)
-- =========================================================================

local Lighting = game:GetService("Lighting")

local stage = script.Parent

-- Scheduled Times (in 24-hour decimal)
local MORNING_OFF_TIME = 6.00   -- 06:00 (Mati pagi)
local EVENING_ON_TIME  = 17.70  -- 17:42 (Nyala sore/malam: 17 + 42/60 = 17.70)

-- Collect all venue lighting containers to manage
local containers = {
	stage,
	workspace:FindFirstChild("StageBarricade"),
	workspace:FindFirstChild("VenueStreetLamps"),
	workspace:FindFirstChild("VenueFloodlights"),
	workspace:FindFirstChild("FenceLightStrips"),
}

local lightsList = {}
local neonParts = {}
local beamParts = {}
local fixtureParts = {}

for _, container in ipairs(containers) do
	if container then
		for _, desc in ipairs(container:GetDescendants()) do
			if desc:IsA("Light") then
				table.insert(lightsList, {
					instance = desc,
					origEnabled = desc.Enabled,
				})
			elseif desc:IsA("BasePart") then
				if desc.Name == "BeamCore" or desc.Name == "BeamHalo" then
					table.insert(beamParts, {
						instance = desc,
						origTrans = desc.Transparency,
					})
				elseif desc.Name == "Lens" or desc.Name == "MidTrussPar" or desc.Name == "TowerUplight" then
					table.insert(fixtureParts, {
						instance = desc,
						origMat = desc.Material,
						origCol = desc.Color,
					})
				elseif desc.Material == Enum.Material.Neon then
					table.insert(neonParts, {
						instance = desc,
						origMat = desc.Material,
						origCol = desc.Color,
					})
				end
			end
		end
	end
end

local currentState = nil

local function setVenueLightingState(shouldBeOn)
	if currentState == shouldBeOn then return end
	currentState = shouldBeOn

	-- 1. Toggle Lights
	for _, item in ipairs(lightsList) do
		item.instance.Enabled = shouldBeOn and item.origEnabled or false
	end

	-- 2. Toggle Beams
	for _, item in ipairs(beamParts) do
		item.instance.Transparency = shouldBeOn and item.origTrans or 1
	end

	-- 3. Toggle Fixtures (Lenses, Truss Pars, Uplights)
	for _, item in ipairs(fixtureParts) do
		if shouldBeOn then
			item.instance.Material = item.origMat
			item.instance.Color = item.origCol
		else
			item.instance.Material = Enum.Material.SmoothPlastic
			item.instance.Color = Color3.fromRGB(35, 35, 40)
		end
	end

	-- 4. Toggle Neon Displays, LED strips, Street Lamp bulbs, Floodlight panels
	for _, item in ipairs(neonParts) do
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

local function evaluateTime()
	local clock = Lighting.ClockTime
	local isDay = (clock >= MORNING_OFF_TIME and clock < EVENING_ON_TIME)
	setVenueLightingState(not isDay)
end

Lighting:GetPropertyChangedSignal("ClockTime"):Connect(evaluateTime)

task.spawn(function()
	while true do
		evaluateTime()
		task.wait(0.5)
	end
end)

evaluateTime()
