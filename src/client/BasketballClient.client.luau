-- BasketballClient (StarterPlayerScripts)
-- Mengontrol penembakan bola basket saat tool "Bola Basket" di-equip:
-- 1. Mendeteksi kapan tool "Bola Basket" dipegang karakter.
-- 2. Tahan klik kiri (PC) / tahan tap layar (Mobile) untuk mengisi Power Bar.
-- 3. Lepaskan untuk menembak ke arah bidikan kamera!

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local throwRemote = ReplicatedStorage:WaitForChild("BB_Throw", 15)
if not throwRemote then
	warn("[BasketballClient] Remote BB_Throw tidak ditemukan")
	return
end

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- ===== Power Bar UI =====
local oldGui = playerGui:FindFirstChild("BasketballPowerBar")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BasketballPowerBar"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 5
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "PowerFrame"
frame.AnchorPoint = Vector2.new(0.5, 1)
frame.Position = UDim2.new(0.5, 0, 0.82, 0)
frame.Size = UDim2.new(0, 38, 0, 160)
frame.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
frame.BackgroundTransparency = 0.25
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(0, 200, 255)
stroke.Thickness = 1.4
stroke.Transparency = 0.4
stroke.Parent = frame

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.AnchorPoint = Vector2.new(0.5, 1)
fill.Position = UDim2.new(0.5, 0, 1, -4)
fill.Size = UDim2.new(1, -8, 0, 0)
fill.BackgroundColor3 = Color3.fromRGB(50, 220, 120)
fill.BorderSizePixel = 0
fill.Parent = frame

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 6)
fillCorner.Parent = fill

local label = Instance.new("TextLabel")
label.Name = "PowerLabel"
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.new(0.5, 0, 1, 6)
label.Size = UDim2.new(1, 40, 0, 18)
label.BackgroundTransparency = 1
label.Text = "POWER"
label.TextColor3 = Color3.fromRGB(240, 245, 255)
label.TextSize = 12
label.Font = Enum.Font.GothamBold
label.Parent = frame

local function updateBar(power)
	fill.Size = UDim2.new(1, -8, power, -8)
	if power < 0.5 then
		fill.BackgroundColor3 = Color3.fromRGB(60, 230, 120)
	elseif power < 0.85 then
		fill.BackgroundColor3 = Color3.fromRGB(255, 205, 50)
	else
		fill.BackgroundColor3 = Color3.fromRGB(255, 75, 75)
	end
end

-- ===== State Charging & Handling =====
local CHARGE_TIME = 1.0  -- detik sampai full power
local MIN_POWER = 0.15   -- tap cepat tetap melempar
local charging = false
local chargeStart = 0
local isToolEquipped = false

local function isThrowInput(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

-- Input Began
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if not isToolEquipped then return end
	if not isThrowInput(input) then return end
	if charging then return end

	charging = true
	chargeStart = os.clock()
	gui.Enabled = true
	updateBar(0)
end)

-- Input Ended
UserInputService.InputEnded:Connect(function(input)
	if not isThrowInput(input) then return end
	if not charging then return end

	charging = false
	gui.Enabled = false

	local elapsed = os.clock() - chargeStart
	local power = math.clamp(elapsed / CHARGE_TIME, MIN_POWER, 1.0)
	local aimDir = camera and camera.CFrame.LookVector or Vector3.new(0, 0.2, -1)

	throwRemote:FireServer(power, aimDir)
end)

-- Render loop untuk mengisi power bar secara mulus
RunService.RenderStepped:Connect(function()
	if charging then
		local elapsed = os.clock() - chargeStart
		local power = math.clamp(elapsed / CHARGE_TIME, 0, 1.0)
		updateBar(power)
	end
end)

-- Deteksi apakah tool "Bola Basket" sedang di-equip
local function checkTool(child)
	if child:IsA("Tool") and child.Name == "Bola Basket" then
		isToolEquipped = true
	end
end

local function onChildRemoved(child)
	if child:IsA("Tool") and child.Name == "Bola Basket" then
		isToolEquipped = false
		if charging then
			charging = false
			gui.Enabled = false
		end
	end
end

local function watchCharacter(char)
	isToolEquipped = false
	charging = false
	gui.Enabled = false

	for _, c in ipairs(char:GetChildren()) do
		checkTool(c)
	end

	char.ChildAdded:Connect(checkTool)
	char.ChildRemoved:Connect(onChildRemoved)
end

if player.Character then
	watchCharacter(player.Character)
end
player.CharacterAdded:Connect(watchCharacter)

print("🏀 [BasketballClient] Client Kontrol Bola Basket Siap!")
