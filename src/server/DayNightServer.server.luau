-- DayNightServer: Pengatur Cuaca & Status Realtime Server
local DEFAULT_SPEED = 1.0 -- Kecepatan 1:1 Realtime

local WEATHERS = {
	{name = "Clear", chance = 85},
	{name = "Cloudy", chance = 15},
}

local Players = game:GetService("Players")

local root = script:FindFirstAncestorOfClass("Model") or script.Parent
local speedValue = root:FindFirstChild("TimeSpeed")
if not speedValue then
	speedValue = Instance.new("NumberValue")
	speedValue.Name = "TimeSpeed"
	speedValue.Value = DEFAULT_SPEED
	speedValue.Parent = root
else
	speedValue.Value = DEFAULT_SPEED
end

workspace:SetAttribute("DNC_Speed", 1.0)
workspace:SetAttribute("DNC_Mode", "Realtime")
workspace:SetAttribute("DNC_Weather", "Clear")

local function pickWeather()
	local total = 0
	for _, w in ipairs(WEATHERS) do total += w.chance end
	local r = math.random() * total
	for _, w in ipairs(WEATHERS) do
		r -= w.chance
		if r <= 0 then return w.name end
	end
	return "Clear"
end

-- Siklus pergantian cuaca alami setiap 30 menit
task.spawn(function()
	while true do
		task.wait(1800) -- 30 menit
		workspace:SetAttribute("DNC_Weather", pickWeather())
	end
end)

print("🌍 [DayNightServer] Server Waktu Realtime aktif (Siklus 1:1 & Cuaca Dinamis).")
