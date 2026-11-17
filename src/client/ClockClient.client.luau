local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

while not workspace:GetAttribute("DNC_StartStamp") do task.wait(0.1) end
local setTime = ReplicatedStorage:WaitForChild("DNC_SetTime")

local function getClockTime()
	local speed = workspace:GetAttribute("DNC_Speed") or 0
	local start = workspace:GetAttribute("DNC_StartTime")
	local stamp = workspace:GetAttribute("DNC_StartStamp")
	return (start + (workspace:GetServerTimeNow() - stamp) * speed / 60) % 24
end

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
	Rain   = {light = 0.55, cover = 0.95, density = 0.6, haze = 3,   temp = -4, rain = 350},
}
local cur = table.clone(WEATHER.Clear)

local atmo = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmo.Parent = Lighting
local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
clouds.Parent = workspace.Terrain

local rainPart = Instance.new("Part")
rainPart.Name = "LocalRain"
rainPart.Anchored = true
rainPart.CanCollide = false
rainPart.CanQuery = false
rainPart.CanTouch = false
rainPart.Transparency = 1
rainPart.Size = Vector3.new(80, 1, 80)
rainPart.Parent = workspace

local rain = Instance.new("ParticleEmitter")
rain.EmissionDirection = Enum.NormalId.Bottom
rain.Rate = 0
rain.Speed = NumberRange.new(70)
rain.Lifetime = NumberRange.new(1)
rain.Size = NumberSequence.new(0.12)
rain.Squash = NumberSequence.new(2.5)
rain.Orientation = Enum.ParticleOrientation.VelocityParallel
rain.Color = ColorSequence.new(Color3.fromRGB(180, 200, 255))
rain.Transparency = NumberSequence.new(0.3)
rain.Parent = rainPart

local gui = Instance.new("ScreenGui")
gui.Name = "ClockGui"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.AnchorPoint = Vector2.new(0.5, 0)
frame.Position = UDim2.new(0.5, 0, 0, 6)
frame.Size = UDim2.fromOffset(230, 34)
frame.BackgroundColor3 = Color3.fromRGB(15, 12, 25)
frame.BackgroundTransparency = 0.15
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(120, 90, 220)
stroke.Thickness = 1.5

local function label(text, x, w, size, align)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.new(0, x, 0, 0)
	l.Size = UDim2.new(0, w, 1, 0)
	l.Font = Enum.Font.GothamBold
	l.TextSize = size
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.Text = text
	l.Parent = frame
	return l
end

local icon  = label("☀️", 10, 24, 16, Enum.TextXAlignment.Center)
local timeL = label("00:00", 40, 70, 16)
local tempL = label("50°F / 10°C", 110, 106, 12, Enum.TextXAlignment.Right)

local credit = Instance.new("TextLabel")
credit.BackgroundTransparency = 1
credit.AnchorPoint = Vector2.new(0.5, 0)
credit.Position = UDim2.new(0.5, 0, 0, 42)
credit.Size = UDim2.fromOffset(230, 12)
credit.Font = Enum.Font.Gotham
credit.TextSize = 10
credit.TextColor3 = Color3.new(1, 1, 1)
credit.TextTransparency = 0.55
credit.Text = "by CMETANKAILOVEMM2"
credit.Parent = gui

local clockButton = Instance.new("TextButton")
clockButton.BackgroundTransparency = 1
clockButton.Text = ""
clockButton.Size = UDim2.fromScale(1, 1)
clockButton.ZIndex = 5
clockButton.Parent = frame

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 60)
panel.Size = UDim2.fromOffset(220, 104)
panel.BackgroundColor3 = Color3.fromRGB(15, 12, 25)
panel.BackgroundTransparency = 0.15
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)
local panelStroke = Instance.new("UIStroke", panel)
panelStroke.Color = Color3.fromRGB(120, 90, 220)
panelStroke.Thickness = 2

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.new(0, 0, 0, 8)
title.Size = UDim2.new(1, 0, 0, 30)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextColor3 = Color3.new(1, 1, 1)
title.Text = "What time?"
title.Parent = panel

local box = Instance.new("TextBox")
box.AnchorPoint = Vector2.new(0.5, 0)
box.Position = UDim2.new(0.5, 0, 0, 48)
box.Size = UDim2.new(1, -30, 0, 40)
box.BackgroundColor3 = Color3.fromRGB(35, 30, 55)
box.Font = Enum.Font.GothamBold
box.TextSize = 20
box.TextColor3 = Color3.new(1, 1, 1)
box.PlaceholderText = "11:10"
box.PlaceholderColor3 = Color3.fromRGB(140, 130, 170)
box.ClearTextOnFocus = false
box.Text = ""
box.Parent = panel
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

local WHITE = Color3.new(1, 1, 1)
local RED = Color3.fromRGB(255, 110, 110)

local function focusBox()
	task.delay(0.05, function()
		box.Text = ""
		box:CaptureFocus()
	end)
end

local function setPanel(state)
	panel.Visible = state
	if state then
		title.Text = "What time?"
		title.TextColor3 = WHITE
		focusBox()
	end
end

local function submit()
	local text = box.Text
	local h, m = string.match(text, "^%s*(%d+)%s*[:%.]%s*(%d+)%s*$")
	if not h then
		h = string.match(text, "^%s*(%d+)%s*$")
		m = "0"
	end
	h, m = tonumber(h), tonumber(m)
	if h and m and h >= 0 and h <= 23 and m >= 0 and m <= 59 then
		setTime:FireServer(h, m)
		setPanel(false)
	else
		title.Text = "Example: 11:10"
		title.TextColor3 = RED
		focusBox()
	end
end

box.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		submit()
	elseif title.TextColor3 ~= RED then
		setPanel(false)
	end
end)

clockButton.Activated:Connect(function()
	setPanel(not panel.Visible)
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.One then
		setPanel(not panel.Visible)
	end
end)

local function getIcon(t, weather)
	if weather == "Rain" then return "🌧️" end
	if weather == "Cloudy" then return "☁️" end
	if t >= 5.5 and t < 7.5 then return "🌅" end
	if t >= 17 and t < 19.5 then return "🌇" end
	if t >= 7.5 and t < 17 then return "☀️" end
	return "🌙"
end

local GREY = Color3.fromRGB(110, 110, 120)

RunService.RenderStepped:Connect(function(dt)
	local t = getClockTime()
	Lighting.ClockTime = t

	local weatherName = workspace:GetAttribute("DNC_Weather") or "Clear"
	local w = WEATHER[weatherName] or WEATHER.Clear
	local s = math.min(dt * 0.4, 1)
	for k, v in pairs(w) do cur[k] += (v - cur[k]) * s end

	local amb, out, atm, bright = sample(t)
	local wet = 1 - cur.light
	Lighting.Ambient = amb
	Lighting.OutdoorAmbient = out:Lerp(GREY, wet)
	Lighting.Brightness = bright * cur.light
	atmo.Color = atm:Lerp(GREY, wet)
	atmo.Decay = atm:Lerp(Color3.new(0, 0, 0), 0.4)
	atmo.Density = 0.3 + wet * 0.4
	atmo.Haze = cur.haze
	clouds.Cover = cur.cover
	clouds.Density = cur.density
	rain.Rate = cur.rain
	rainPart.Position = camera.CFrame.Position + Vector3.new(0, 40, 0)

	local h = math.floor(t)
	local m = math.floor((t - h) * 60)
	timeL.Text = string.format("%02d:%02d", h, m)

	local c = math.floor(12 + 6 * math.sin((t - 9) / 24 * math.pi * 2) + cur.temp + 0.5)
	tempL.Text = string.format("%d°F / %d°C", math.floor(c * 9 / 5 + 32 + 0.5), c)
	icon.Text = getIcon(t, weatherName)
end)
