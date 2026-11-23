-- WelcomePopupClient: Pop-up Panduan Fitur Map Saat Player Baru Spawn
-- Fitur:
-- 1. Otomatis muncul dengan animasi pop-up modern saat player pertama kali spawn di map.
-- 2. Menampilkan 6 fitur unggulan map (Waktu Realtime & Kustom, Panggung Festival, Lapangan Basket, Level Waktu, Inventori Dock, & Anti-AFK 24/7).
-- 3. Responsif di PC, Tablet, dan Mobile.
-- 4. Animasi Close Super Fluid: Mengecil dan menyusut mulus langsung ke arah titik tanda ✕ (Close Button)!
-- 5. Tombol pembuka panduan ("✨ Menu Fitur") diposisikan rapi di POJOK KANAN ATAS layar.

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- Hapus GUI lama jika ada
local oldGui = playerGui:FindFirstChild("WelcomePopupGui")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WelcomePopupGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 15
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = playerGui

-- ===== 1. OVERLAY LATAR BELAKANG GELAP =====
local overlay = Instance.new("TextButton")
overlay.Name = "Overlay"
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(5, 7, 12)
overlay.BackgroundTransparency = 1
overlay.AutoButtonColor = false
overlay.Text = ""
overlay.Visible = false
overlay.Parent = screenGui

-- ===== 2. KARTU MODAL UTAMA =====
local modal = Instance.new("Frame")
modal.Name = "WelcomeModal"
modal.AnchorPoint = Vector2.new(0.5, 0.5)
modal.Position = UDim2.new(0.5, 0, 0.5, 0)
modal.Size = UDim2.fromOffset(530, 500)
modal.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
modal.BackgroundTransparency = 0.05
modal.BorderSizePixel = 0
modal.ClipsDescendants = true
modal.Visible = false
modal.Parent = overlay

local modalCorner = Instance.new("UICorner")
modalCorner.CornerRadius = UDim.new(0, 20)
modalCorner.Parent = modal

local modalStroke = Instance.new("UIStroke")
modalStroke.Color = Color3.fromRGB(0, 210, 255)
modalStroke.Thickness = 1.6
modalStroke.Transparency = 0.25
modalStroke.Parent = modal

-- Header Container
local header = Instance.new("Frame")
header.Name = "Header"
header.Position = UDim2.new(0, 24, 0, 16)
header.Size = UDim2.new(1, -48, 0, 75)
header.BackgroundTransparency = 1
header.Parent = modal

local tagLabel = Instance.new("TextLabel")
tagLabel.Name = "Tag"
tagLabel.Size = UDim2.new(1, -40, 0, 18)
tagLabel.BackgroundTransparency = 1
tagLabel.Font = Enum.Font.GothamBold
tagLabel.TextSize = 11
tagLabel.TextColor3 = Color3.fromRGB(0, 225, 255)
tagLabel.TextXAlignment = Enum.TextXAlignment.Left
tagLabel.Text = "✨ PANDUAN PENGUNJUNG • AURALIS VENUE"
tagLabel.Parent = header

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Position = UDim2.new(0, 0, 0, 20)
titleLabel.Size = UDim2.new(1, -40, 0, 30)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 22
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "Selamat Datang di Auralis! 🎵"
titleLabel.Parent = header

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Name = "Subtitle"
subtitleLabel.Position = UDim2.new(0, 0, 0, 50)
subtitleLabel.Size = UDim2.new(1, -40, 0, 20)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Font = Enum.Font.GothamMedium
subtitleLabel.TextSize = 12
subtitleLabel.TextColor3 = Color3.fromRGB(175, 190, 215)
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subtitleLabel.Text = "Berikut fitur-fitur menarik yang siap kamu nikmati di map ini:"
subtitleLabel.Parent = header

-- Tombol Silang (✕) di Pojok Kanan Atas Modal
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, 0, 0, 2)
closeBtn.Size = UDim2.fromOffset(30, 30)
closeBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 50)
closeBtn.BackgroundTransparency = 0.3
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(220, 230, 250)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

local closeStroke = Instance.new("UIStroke")
closeStroke.Color = Color3.fromRGB(0, 200, 255)
closeStroke.Thickness = 1
closeStroke.Transparency = 0.5
closeStroke.Parent = closeBtn

-- ===== 3. KONTEN FITUR (SCROLLING FRAME) =====
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "FeaturesList"
scroll.Position = UDim2.new(0, 20, 0, 98)
scroll.Size = UDim2.new(1, -40, 0, 328)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 200, 255)
scroll.ScrollBarImageTransparency = 0.4
scroll.CanvasSize = UDim2.new(0, 0, 0, 330)
scroll.Parent = modal

local listLayout = Instance.new("UIListLayout")
listLayout.FillDirection = Enum.FillDirection.Vertical
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 9)
listLayout.Parent = scroll

-- Data 6 Fitur Utama Map
local FEATURES = {
	{
		order = 1,
		icon = "⏰",
		iconBg = Color3.fromRGB(25, 55, 80),
		iconStroke = Color3.fromRGB(0, 200, 255),
		title = "Waktu Realtime & Kustomisasi Jam",
		desc = "Waktu berjalan 1:1 realtime. Klik kapsul jam di atas layar untuk mengatur suasana (Siang, Senja, Malam Konser, Fajar, atau Slider Bebas).",
	},
	{
		order = 2,
		icon = "🎤",
		iconBg = Color3.fromRGB(60, 25, 75),
		iconStroke = Color3.fromRGB(220, 80, 255),
		title = "Panggung Festival & Konser Megah",
		desc = "Lampu panggung moving head, sentrong volumetrik, cincin neon melengkung halus, dan audio equalizer musik yang menari di malam hari.",
	},
	{
		order = 3,
		icon = "🏀",
		iconBg = Color3.fromRGB(75, 45, 20),
		iconStroke = Color3.fromRGB(255, 160, 50),
		title = "Lapangan Basket Outdoor",
		desc = "Bola basket ada di inventory setiap player (Slot 1 / Hotkey 1). Tahan klik/tap untuk atur power lempar! Bola otomatis kembali ke inventory jika ditinggal > 12 detik.",
	},
	{
		order = 4,
		icon = "⭐",
		iconBg = Color3.fromRGB(70, 60, 20),
		iconStroke = Color3.fromRGB(255, 215, 60),
		title = "Sistem Level Waktu Bermain",
		desc = "Naik 1 Level setiap 10 menit bermain! Level dan waktu bermain tersimpan permanen di DataStore, lengkap dengan nametag di kepala.",
	},
	{
		order = 5,
		icon = "🎒",
		iconBg = Color3.fromRGB(30, 45, 60),
		iconStroke = Color3.fromRGB(70, 160, 240),
		title = "Inventori Dock & Aksesoris Seru",
		desc = "Klik tombol tas di bawah layar untuk membuka slot item aksesoris (Glowstick Neon, Balon Pesta, Papan Kayu Custom).",
	},
	{
		order = 6,
		icon = "💤",
		iconBg = Color3.fromRGB(40, 30, 65),
		iconStroke = Color3.fromRGB(180, 120, 255),
		title = "Proteksi Anti-AFK 24/7 (Bebas Kick)",
		desc = "Fitur anti-disconnect otomatis mencegah terputus dari aturan idle 20 menit Roblox. Kamu bebas AFK selama yang kamu inginkan!",
	},
}

for _, item in ipairs(FEATURES) do
	local card = Instance.new("Frame")
	card.Name = "Card_" .. item.order
	card.LayoutOrder = item.order
	card.Size = UDim2.new(1, -6, 0, 48)
	card.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
	card.BackgroundTransparency = 0.35
	card.BorderSizePixel = 0
	card.Parent = scroll

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 12)
	cardCorner.Parent = card

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = Color3.fromRGB(45, 55, 75)
	cardStroke.Thickness = 1
	cardStroke.Transparency = 0.6
	cardStroke.Parent = card

	-- Icon Box
	local iconBox = Instance.new("Frame")
	iconBox.Name = "IconBox"
	iconBox.Position = UDim2.new(0, 8, 0.5, -16)
	iconBox.Size = UDim2.fromOffset(32, 32)
	iconBox.BackgroundColor3 = item.iconBg
	iconBox.BackgroundTransparency = 0.2
	iconBox.BorderSizePixel = 0
	iconBox.Parent = card

	local ibCorner = Instance.new("UICorner")
	ibCorner.CornerRadius = UDim.new(0, 8)
	ibCorner.Parent = iconBox

	local ibStroke = Instance.new("UIStroke")
	ibStroke.Color = item.iconStroke
	ibStroke.Thickness = 1
	ibStroke.Transparency = 0.3
	ibStroke.Parent = iconBox

	local iconTxt = Instance.new("TextLabel")
	iconTxt.Size = UDim2.new(1, 0, 1, 0)
	iconTxt.BackgroundTransparency = 1
	iconTxt.Text = item.icon
	iconTxt.TextSize = 16
	iconTxt.Font = Enum.Font.GothamBold
	iconTxt.Parent = iconBox

	-- Text Container
	local cardTitle = Instance.new("TextLabel")
	cardTitle.Name = "Title"
	cardTitle.Position = UDim2.new(0, 48, 0, 6)
	cardTitle.Size = UDim2.new(1, -54, 0, 16)
	cardTitle.BackgroundTransparency = 1
	cardTitle.Font = Enum.Font.GothamBold
	cardTitle.TextSize = 12
	cardTitle.TextColor3 = Color3.fromRGB(245, 248, 255)
	cardTitle.TextXAlignment = Enum.TextXAlignment.Left
	cardTitle.Text = item.title
	cardTitle.Parent = card

	local cardDesc = Instance.new("TextLabel")
	cardDesc.Name = "Desc"
	cardDesc.Position = UDim2.new(0, 48, 0, 22)
	cardDesc.Size = UDim2.new(1, -54, 0, 22)
	cardDesc.BackgroundTransparency = 1
	cardDesc.Font = Enum.Font.GothamMedium
	cardDesc.TextSize = 10
	cardDesc.TextColor3 = Color3.fromRGB(165, 180, 205)
	cardDesc.TextXAlignment = Enum.TextXAlignment.Left
	cardDesc.TextWrapped = true
	cardDesc.Text = item.desc
	cardDesc.Parent = card
end

-- ===== 4. TOMBOL UTAMA "MULAI BERMAIN" =====
local startBtn = Instance.new("TextButton")
startBtn.Name = "StartPlayButton"
startBtn.AnchorPoint = Vector2.new(0.5, 1)
startBtn.Position = UDim2.new(0.5, 0, 1, -16)
startBtn.Size = UDim2.new(1, -48, 0, 44)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 230)
startBtn.BorderSizePixel = 0
startBtn.AutoButtonColor = false
startBtn.Text = "Mulai Bermain! 🚀"
startBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
startBtn.TextSize = 15
startBtn.Font = Enum.Font.GothamBold
startBtn.Parent = modal

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 12)
btnCorner.Parent = startBtn

local btnGradient = Instance.new("UIGradient")
btnGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.0, Color3.fromRGB(0, 210, 255)),
	ColorSequenceKeypoint.new(1.0, Color3.fromRGB(0, 130, 230)),
})
btnGradient.Parent = startBtn

local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(255, 255, 255)
btnStroke.Thickness = 1.2
btnStroke.Transparency = 0.5
btnStroke.Parent = startBtn

-- ===== 5. TOMBOL MENU FITUR (INFO!) DI POJOK KANAN ATAS LAYAR =====
local reopenBtn = Instance.new("TextButton")
reopenBtn.Name = "ReopenGuideBtn"
reopenBtn.AnchorPoint = Vector2.new(1, 0)
reopenBtn.Position = UDim2.new(1, -108, 0, 10) -- POJOK KANAN ATAS (BERDAMPINGAN DENGAN MENU)
reopenBtn.Size = UDim2.fromOffset(68, 30)
reopenBtn.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
reopenBtn.BackgroundTransparency = 0.2
reopenBtn.Text = "Info!"
reopenBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
reopenBtn.TextSize = 12
reopenBtn.Font = Enum.Font.GothamBold
reopenBtn.AutoButtonColor = false
reopenBtn.Visible = true
reopenBtn.Parent = screenGui

local roCorner = Instance.new("UICorner")
roCorner.CornerRadius = UDim.new(1, 0)
roCorner.Parent = reopenBtn

local roStroke = Instance.new("UIStroke")
roStroke.Color = Color3.fromRGB(255, 255, 255)
roStroke.Thickness = 1.1
roStroke.Transparency = 0.65
roStroke.Parent = reopenBtn

-- ===== 6. LOGIKA BUKA & TUTUP DENGAN ANIMASI FLUID KE ARAH TANDA X =====
local isOpen = false
local currentW = 530
local currentH = 500

local function openPopup()
	if isOpen then return end
	isOpen = true

	local vpX = camera.ViewportSize.X
	local vpY = camera.ViewportSize.Y
	currentW = math.clamp(vpX - 32, 280, 520)
	currentH = math.clamp(vpY - 50, 360, 500)

	-- Hitung posisi tanda X relatif terhadap center
	local closeOffsetX = (currentW / 2) - 39
	local closeOffsetY = -(currentH / 2) + 33

	overlay.Visible = true
	modal.Visible = true

	-- Start state: Berasal dari titik tanda X di pojok kanan atas modal
	modal.Position = UDim2.new(0.5, closeOffsetX, 0.5, closeOffsetY)
	modal.Size = UDim2.fromOffset(24, 24)
	modal.BackgroundTransparency = 0.9
	modalStroke.Transparency = 1
	scroll.Size = UDim2.new(1, -40, 1, -172)

	-- Fade In Overlay
	TweenService:Create(overlay, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0.5
	}):Play()

	-- Mengembang mulus dari tanda X ke tengah layar (Fluid Expansion)
	TweenService:Create(modal, TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(currentW, currentH),
		BackgroundTransparency = 0.05
	}):Play()

	TweenService:Create(modalStroke, TweenInfo.new(0.35), {
		Transparency = 0.25
	}):Play()
end

local function closePopup()
	if not isOpen then return end
	isOpen = false

	-- Efek tekan pada tombol X
	TweenService:Create(closeBtn, TweenInfo.new(0.12), {
		Size = UDim2.fromOffset(24, 24)
	}):Play()

	-- Titik koordinat tanda X pada layar:
	-- Modal berada di (0.5, 0.5). Tanda X berada di pojok kanan atas modal:
	local closeOffsetX = (currentW / 2) - 39
	local closeOffsetY = -(currentH / 2) + 33
	local targetClosePos = UDim2.new(0.5, closeOffsetX, 0.5, closeOffsetY)

	-- 1. Fade out overlay
	TweenService:Create(overlay, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1
	}):Play()

	-- 2. Animasi mengecil langsung ke arah tanda X (Super Fluid Shrink Into X)
	-- Menggunakan EasingStyle.Back (In) untuk sedikit tarikan elastis lalu menyusut tajam ke titik X
	local shrinkTween = TweenService:Create(modal, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Position = targetClosePos,
		Size = UDim2.fromOffset(12, 12),
		BackgroundTransparency = 0.95
	})
	shrinkTween:Play()

	TweenService:Create(modalStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1
	}):Play()

	shrinkTween.Completed:Connect(function()
		if not isOpen then
			overlay.Visible = false
			modal.Visible = false
			closeBtn.Size = UDim2.fromOffset(30, 30) -- Reset ukuran tombol X
		end
	end)
end

startBtn.MouseButton1Click:Connect(closePopup)
closeBtn.MouseButton1Click:Connect(closePopup)
reopenBtn.MouseButton1Click:Connect(openPopup)

-- Hover Effects
startBtn.MouseEnter:Connect(function()
	TweenService:Create(btnStroke, TweenInfo.new(0.18), { Transparency = 0.1, Thickness = 2 }):Play()
end)
startBtn.MouseLeave:Connect(function()
	TweenService:Create(btnStroke, TweenInfo.new(0.18), { Transparency = 0.5, Thickness = 1.2 }):Play()
end)

closeBtn.MouseEnter:Connect(function()
	TweenService:Create(closeStroke, TweenInfo.new(0.18), { Transparency = 0.1, Thickness = 1.6 }):Play()
	TweenService:Create(closeBtn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(180, 40, 50) }):Play()
end)
closeBtn.MouseLeave:Connect(function()
	TweenService:Create(closeStroke, TweenInfo.new(0.18), { Transparency = 0.5, Thickness = 1 }):Play()
	TweenService:Create(closeBtn, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(35, 38, 50) }):Play()
end)

reopenBtn.MouseEnter:Connect(function()
	TweenService:Create(roStroke, TweenInfo.new(0.18), { Transparency = 0.1, Thickness = 1.8 }):Play()
	TweenService:Create(reopenBtn, TweenInfo.new(0.18), { BackgroundTransparency = 0.05 }):Play()
end)
reopenBtn.MouseLeave:Connect(function()
	TweenService:Create(roStroke, TweenInfo.new(0.18), { Transparency = 0.35, Thickness = 1.3 }):Play()
	TweenService:Create(reopenBtn, TweenInfo.new(0.18), { BackgroundTransparency = 0.2 }):Play()
end)

-- ===== 7. TRIGGER SAAT PLAYER BARU SPAWN =====
local hasSpawnedOnce = false

local function onSpawn(char)
	if hasSpawnedOnce then return end
	hasSpawnedOnce = true

	task.wait(0.8) -- Beri waktu 0.8 detik agar dunia 3D & lighting ter-render
	openPopup()
end

if player.Character then
	task.spawn(onSpawn, player.Character)
end
player.CharacterAdded:Connect(onSpawn)

print("🌟 [WelcomePopupClient] UI Pop-up Panduan Fitur Map aktif (Menu Pojok Kanan Atas & Fluid Close ke Tanda X).")
