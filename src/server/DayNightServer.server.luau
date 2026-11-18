local DEFAULT_SPEED = 1.5
local START_TIME = 20
local WEATHER_CHANGE_HOURS = 3
local ALLOW_EVERYONE = true
local COOLDOWN = 2

local WEATHERS = {
	{name = "Clear", chance = 100},
}

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayerScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")

local root = script:FindFirstAncestorOfClass("Model") or script.Parent
local speedValue = root:FindFirstChild("TimeSpeed")
if not speedValue then
	speedValue = Instance.new("NumberValue")
	speedValue.Name = "TimeSpeed"
	speedValue.Value = DEFAULT_SPEED
	speedValue.Parent = root
end

local function getSpeed()
	return math.max(speedValue.Value, 0)
end

workspace:SetAttribute("DNC_Speed", getSpeed())
workspace:SetAttribute("DNC_StartTime", START_TIME)
workspace:SetAttribute("DNC_StartStamp", workspace:GetServerTimeNow())
workspace:SetAttribute("DNC_Weather", "Clear")

local remote = ReplicatedStorage:FindFirstChild("DNC_SetTime") or Instance.new("RemoteEvent")
remote.Name = "DNC_SetTime"
remote.Parent = ReplicatedStorage

local lastUse = {}
remote.OnServerEvent:Connect(function(plr, h, m)
	if not ALLOW_EVERYONE and plr.UserId ~= game.CreatorId then return end
	if typeof(h) ~= "number" or typeof(m) ~= "number" then return end
	local now = os.clock()
	if lastUse[plr] and now - lastUse[plr] < COOLDOWN then return end
	lastUse[plr] = now
	h, m = math.floor(h), math.floor(m)
	if h < 0 or h > 23 or m < 0 or m > 59 then return end
	workspace:SetAttribute("DNC_StartTime", h + m / 60)
	workspace:SetAttribute("DNC_StartStamp", workspace:GetServerTimeNow())
end)

local function currentTime()
	local start = workspace:GetAttribute("DNC_StartTime")
	local stamp = workspace:GetAttribute("DNC_StartStamp")
	local speed = workspace:GetAttribute("DNC_Speed")
	return (start + (workspace:GetServerTimeNow() - stamp) * speed / 60) % 24
end

speedValue.Changed:Connect(function()
	workspace:SetAttribute("DNC_StartTime", currentTime())
	workspace:SetAttribute("DNC_StartStamp", workspace:GetServerTimeNow())
	workspace:SetAttribute("DNC_Speed", getSpeed())
end)

Players.PlayerRemoving:Connect(function(plr)
	lastUse[plr] = nil
end)

local client = script.Parent:WaitForChild("ClockClient")
client.Parent = StarterPlayerScripts
for _, p in ipairs(Players:GetPlayers()) do
	client:Clone().Parent = p:WaitForChild("PlayerGui")
end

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

while true do
	local speed = getSpeed()
	task.wait(speed > 0 and WEATHER_CHANGE_HOURS * 60 / speed or 60)
	workspace:SetAttribute("DNC_Weather", pickWeather())
end
