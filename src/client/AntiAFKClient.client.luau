-- AntiAFKClient: Proteksi AFK 24/7 Tanpa Batas Waktu (Client-Side)
-- 1. Menyimulasikan input virtual saat event Player.Idled terdeteksi (VirtualUser Click).
-- 2. Mengawasi inaktivitas fisik: Pada menit ke-18 me-refresh sesi ke server secara mulus (tanpa popup obtrusive).
-- 3. Badge AFK responsif: Otomatis hilang saat pemain bergerak (WASD / Space / Mobile Joystick / Jump) atau klik tombol tutup.

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local refreshRemote = ReplicatedStorage:WaitForChild("AntiAFKRefreshRemote", 15)
local afkRemote = ReplicatedStorage:WaitForChild("ToggleAFKRemote", 15)

-- ===== 1. SIMULASI INPUT VIRTUAL PADA EVENT IDLED (ANTI-KICK 20 MENIT) =====
player.Idled:Connect(function(timeElapsed)
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(0, 0))
	end)
end)

-- ===== 2. WATCHDOG INAKTIVITAS FISIK (18 MENIT REFRESH SILENT) =====
local REFRESH_THRESHOLD_SECONDS = 18 * 60 -- 18 menit (1080 detik)
local lastPhysicalInputTime = os.clock()
local isAutoRefreshing = false

local function markActive()
	lastPhysicalInputTime = os.clock()
end

UserInputService.InputBegan:Connect(markActive)
UserInputService.InputEnded:Connect(markActive)
UserInputService.TouchStarted:Connect(markActive)

-- ===== 3. UI BADGE AFK NON-INTRUSIVE =====
local oldGui = playerGui:FindFirstChild("AntiAFKScreenGui")
if oldGui then oldGui:Destroy() end

local afkScreenGui = Instance.new("ScreenGui")
afkScreenGui.Name = "AntiAFKScreenGui"
afkScreenGui.ResetOnSpawn = false
afkScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
afkScreenGui.DisplayOrder = 10
afkScreenGui.Parent = playerGui

-- Badge AFK Mengambang (Posisinya di bawah jam agar tidak bertumpuk)
local badgeFrame = Instance.new("Frame")
badgeFrame.Name = "AFKBadge"
badgeFrame.Size = UDim2.new(0, 310, 0, 38)
badgeFrame.Position = UDim2.new(0.5, -155, 0, -60) -- Posisi awal di luar layar
badgeFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
badgeFrame.BackgroundTransparency = 0.15
badgeFrame.BorderSizePixel = 0
badgeFrame.Visible = false
badgeFrame.Parent = afkScreenGui

local badgeCorner = Instance.new("UICorner")
badgeCorner.CornerRadius = UDim.new(0, 19)
badgeCorner.Parent = badgeFrame

local badgeStroke = Instance.new("UIStroke")
badgeStroke.Color = Color3.fromRGB(255, 190, 45)
badgeStroke.Thickness = 1.4
badgeStroke.Transparency = 0.2
badgeStroke.Parent = badgeFrame

local iconLabel = Instance.new("TextLabel")
iconLabel.Name = "Icon"
iconLabel.Size = UDim2.new(0, 32, 1, 0)
iconLabel.Position = UDim2.new(0, 10, 0, 0)
iconLabel.BackgroundTransparency = 1
iconLabel.Text = "💤"
iconLabel.TextSize = 18
iconLabel.Font = Enum.Font.GothamBold
iconLabel.Parent = badgeFrame

local textLabel = Instance.new("TextLabel")
textLabel.Name = "StatusText"
textLabel.Size = UDim2.new(1, -75, 1, 0)
textLabel.Position = UDim2.new(0, 42, 0, 0)
textLabel.BackgroundTransparency = 1
textLabel.Text = "Mode AFK Aktif • Anti-Kick 24/7"
textLabel.TextColor3 = Color3.fromRGB(255, 230, 150)
textLabel.TextSize = 12
textLabel.Font = Enum.Font.GothamBold
textLabel.TextXAlignment = Enum.TextXAlignment.Left
textLabel.Parent = badgeFrame

-- Tombol Silang (X) untuk Menutup Badge Secara Manual
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 50)
closeBtn.BackgroundTransparency = 0.3
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 11
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = badgeFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

local isBadgeShown = false

local function setBadgeVisible(show)
	if show == isBadgeShown then return end
	isBadgeShown = show

	if show then
		badgeFrame.Visible = true
		badgeFrame.Position = UDim2.new(0.5, -155, 0, -60)
		TweenService:Create(badgeFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -155, 0, 62) -- Di bawah kapsul jam
		}):Play()
	else
		local tween = TweenService:Create(badgeFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, -155, 0, -60)
		})
		tween:Play()
		tween.Completed:Connect(function()
			if not isBadgeShown then
				badgeFrame.Visible = false
			end
		end)
	end
end

closeBtn.MouseButton1Click:Connect(function()
	if afkRemote then
		afkRemote:FireServer()
	end
end)

-- Dengarkan perubahan atribut IsAFK
player:GetAttributeChangedSignal("IsAFK"):Connect(function()
	setBadgeVisible(player:GetAttribute("IsAFK") == true)
end)
if player:GetAttribute("IsAFK") == true then
	setBadgeVisible(true)
end

-- ===== 4. DETEKSI GERAKAN KARAKTER (AUTO-EXIT AFK) =====
-- Mendukung PC (WASD/Panah), Mobile (Virtual Joystick/Thumbstick), & Controller (Gamepad)
local function monitorCharacter(char)
	local humanoid = char:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid:GetPropertyChangedSignal("MoveDirection"):Connect(function()
			if humanoid.MoveDirection.Magnitude > 0.05 then
				markActive()
				if player:GetAttribute("IsAFK") == true then
					if afkRemote then
						afkRemote:FireServer()
					end
				end
			end
		end)

		humanoid.Jumping:Connect(function(active)
			if active then
				markActive()
				if player:GetAttribute("IsAFK") == true then
					if afkRemote then
						afkRemote:FireServer()
					end
				end
			end
		end)
	end
end

if player.Character then
	task.spawn(monitorCharacter, player.Character)
end
player.CharacterAdded:Connect(monitorCharacter)

-- Keyboard Fallback (Tanpa gameProcessed filter)
UserInputService.InputBegan:Connect(function(input, _)
	local k = input.KeyCode
	if k == Enum.KeyCode.W or k == Enum.KeyCode.A or k == Enum.KeyCode.S or k == Enum.KeyCode.D or k == Enum.KeyCode.Space then
		markActive()
		if player:GetAttribute("IsAFK") == true then
			if afkRemote then
				afkRemote:FireServer()
			end
		end
	end
end)

-- ===== 5. SILENT REFRESH WATCHDOG =====
task.spawn(function()
	while true do
		task.wait(10)
		local idleDuration = os.clock() - lastPhysicalInputTime
		if idleDuration >= REFRESH_THRESHOLD_SECONDS and not isAutoRefreshing then
			isAutoRefreshing = true
			if refreshRemote then
				refreshRemote:FireServer()
			end
			lastPhysicalInputTime = os.clock()
			task.wait(20)
			isAutoRefreshing = false
		end
	end
end)

print("🛡️ [AntiAFKClient] Pelindung Anti-Disconnect AFK 24/7 aktif & responsif.")
