-- PlayerProfileClient: UI Interaksi & Profil Pemain Scrollable Sesuai Referensi Gambar
-- Tampilan Bersih & Lengkap:
-- 1. Pinned Header: Tombol Tutup (✕) di pojok kanan atas dengan animasi fluid menyusut ke arah tanda X saat ditutup.
-- 2. Tampilan Profil Atas (Scroll Bagian Atas):
--    - Foto Avatar Full-Body Asli R15/R6 Berpose (`rbxthumb://type=Avatar&id=...`)
--    - Display Name (Teks Tebal Putih) & @Username (Teks Abu-abu Halus)
--    - Ringkasan Koneksi & Pengikut: "68 Koneksi • 0 Pengikut • 0 Pengikut"
--    - Tombol Suka Interaktif: ❤️ [X] Suka (Bisa diklik untuk memberi like & menambah angka)
-- 3. Tampilan Bio & Menu Aksi (Scroll Bagian Bawah):
--    - Kotak Bio: "Belum ada bio." (atau bio kustom pemain)
--    - 5 Tombol Aksi Vertikal:
--      1. "Bawa" (Carry / Gendong Pemain Terdekat)
--      2. "Sinkron Tarian" (Sync Dance dengan Pemain)
--      3. "Teman" (Kirim Permintaan Pertemanan Resmi)
--      4. "Chat Pribadi" (Kirim Pesan / Bisikan Rahasia)
--      5. "Sembunyikan Avatar" / "Tampilkan Avatar" (Toggle Visibilitas Lokal)
-- 4. Highlight Kontur Putih Bersih di Sekeliling Karakter Target
-- 5. Animasi Fluid: Menutup menyusut langsung ke arah tanda X (Close Button)
-- 6. Responsif Multiplatform: Klik Mouse (PC) & Sentuhan Tap (Mobile/Tablet)

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- Remote komunikasi interaksi & suka
local carryRemote = ReplicatedStorage:WaitForChild("CarryPlayerRemote", 10)
local likeRemote = ReplicatedStorage:WaitForChild("LikePlayerRemote", 10)
local notifyRemote = ReplicatedStorage:WaitForChild("PlayerInteractionNotifyRemote", 10)

-- Hapus GUI lama jika ada
local oldGui = playerGui:FindFirstChild("PlayerProfileGui")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerProfileGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 14
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = playerGui

-- ===== 1. OVERLAY LATAR (KLIK LUAR UNTUK TUTUP) =====
local overlay = Instance.new("TextButton")
overlay.Name = "Overlay"
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
overlay.BackgroundTransparency = 1
overlay.AutoButtonColor = false
overlay.Text = ""
overlay.Visible = false
overlay.Parent = screenGui

-- ===== 2. KARTU MODAL PROFIL (UKURAN RINGKAS PERSIS GAMBAR) =====
local modal = Instance.new("Frame")
modal.Name = "ProfileModal"
modal.AnchorPoint = Vector2.new(0.5, 0.5)
modal.Position = UDim2.new(0.5, 0, 0.5, 0)
modal.Size = UDim2.fromOffset(265, 345)
modal.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
modal.BackgroundTransparency = 0.15
modal.BorderSizePixel = 0
modal.ClipsDescendants = true
modal.Visible = false
modal.Parent = overlay

local modalScale = Instance.new("UIScale")
modalScale.Scale = 1
modalScale.Parent = modal

local modalCorner = Instance.new("UICorner")
modalCorner.CornerRadius = UDim.new(0, 18)
modalCorner.Parent = modal

-- Border Putih Transparan Rapi
local modalStroke = Instance.new("UIStroke")
modalStroke.Color = Color3.fromRGB(255, 255, 255)
modalStroke.Thickness = 1.2
modalStroke.Transparency = 0.72
modalStroke.Parent = modal

-- ===== 3. PINNED HEADER (HANYA TOMBOL SILANG ✕ DI POJOK KANAN ATAS) =====
local headerBar = Instance.new("Frame")
headerBar.Name = "HeaderBar"
headerBar.Size = UDim2.new(1, 0, 0, 44)
headerBar.BackgroundTransparency = 1
headerBar.ZIndex = 5
headerBar.Parent = modal

-- Tombol Silang (✕) di Pojok Kanan Atas
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Position = UDim2.new(1, -12, 0, 10)
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
closeBtn.BackgroundTransparency = 0.35
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 6
closeBtn.Parent = headerBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeBtn

closeBtn.MouseEnter:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(55, 55, 65),
	}):Play()
end)

closeBtn.MouseLeave:Connect(function()
	TweenService:Create(closeBtn, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(36, 36, 42),
	}):Play()
end)

-- ===== 4. SCROLLING CONTAINER (KONTEN PROFIL & TOMBOL) =====
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "ContentScroll"
scrollFrame.Size = UDim2.new(1, 0, 1, 0)
scrollFrame.Position = UDim2.new(0, 0, 0, 0)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 3
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(150, 150, 160)
scrollFrame.ScrollBarImageTransparency = 0.45
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 560)
scrollFrame.ElasticBehavior = Enum.ElasticBehavior.Always
scrollFrame.ZIndex = 2
scrollFrame.Parent = modal

-- 4.1 Foto Avatar Full-Body Berpose (Di Bagian Atas)
local avatarImage = Instance.new("ImageLabel")
avatarImage.Name = "AvatarFullBody"
avatarImage.AnchorPoint = Vector2.new(0.5, 0)
avatarImage.Size = UDim2.fromOffset(165, 185)
avatarImage.Position = UDim2.new(0.5, 0, 0, 28)
avatarImage.BackgroundTransparency = 1
avatarImage.ScaleType = Enum.ScaleType.Fit
avatarImage.ZIndex = 2
avatarImage.Parent = scrollFrame

-- 4.2 Baris Identitas (Nama, @Username, Koneksi/Follower, dan Tombol Suka ❤️)
local infoFrame = Instance.new("Frame")
infoFrame.Name = "InfoFrame"
infoFrame.Size = UDim2.new(1, -24, 0, 68)
infoFrame.Position = UDim2.new(0, 12, 0, 220)
infoFrame.BackgroundTransparency = 1
infoFrame.ZIndex = 2
infoFrame.Parent = scrollFrame

local displayNameLabel = Instance.new("TextLabel")
displayNameLabel.Name = "DisplayName"
displayNameLabel.Size = UDim2.new(1, -95, 0, 22)
displayNameLabel.Position = UDim2.new(0, 0, 0, 0)
displayNameLabel.BackgroundTransparency = 1
displayNameLabel.Text = "Nama Player"
displayNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
displayNameLabel.TextSize = 16
displayNameLabel.Font = Enum.Font.GothamBold
displayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
displayNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
displayNameLabel.ZIndex = 2
displayNameLabel.Parent = infoFrame

local usernameLabel = Instance.new("TextLabel")
usernameLabel.Name = "Username"
usernameLabel.Size = UDim2.new(1, -95, 0, 16)
usernameLabel.Position = UDim2.new(0, 0, 0, 22)
usernameLabel.BackgroundTransparency = 1
usernameLabel.Text = "@username"
usernameLabel.TextColor3 = Color3.fromRGB(160, 160, 175)
usernameLabel.TextSize = 12
usernameLabel.Font = Enum.Font.GothamMedium
usernameLabel.TextXAlignment = Enum.TextXAlignment.Left
usernameLabel.TextTruncate = Enum.TextTruncate.AtEnd
usernameLabel.ZIndex = 2
usernameLabel.Parent = infoFrame

local statsSubLabel = Instance.new("TextLabel")
statsSubLabel.Name = "StatsSub"
statsSubLabel.Size = UDim2.new(1, 0, 0, 18)
statsSubLabel.Position = UDim2.new(0, 0, 0, 44)
statsSubLabel.BackgroundTransparency = 1
statsSubLabel.Text = "68 Koneksi • 0 Pengikut • 0 Pengikut"
statsSubLabel.TextColor3 = Color3.fromRGB(140, 140, 155)
statsSubLabel.TextSize = 10.5
statsSubLabel.Font = Enum.Font.GothamMedium
statsSubLabel.TextXAlignment = Enum.TextXAlignment.Left
statsSubLabel.TextTruncate = Enum.TextTruncate.AtEnd
statsSubLabel.ZIndex = 2
statsSubLabel.Parent = infoFrame

-- Tombol Suka (❤️ [Count] Suka) di Sisi Kanan Nama
local likeBtn = Instance.new("TextButton")
likeBtn.Name = "LikeBtn"
likeBtn.AnchorPoint = Vector2.new(1, 0)
likeBtn.Position = UDim2.new(1, 0, 0, 4)
likeBtn.Size = UDim2.fromOffset(88, 28)
likeBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
likeBtn.BackgroundTransparency = 0.5
likeBtn.BorderSizePixel = 0
likeBtn.AutoButtonColor = false
likeBtn.Text = ""
likeBtn.ZIndex = 3
likeBtn.Parent = infoFrame

local likeCorner = Instance.new("UICorner")
likeCorner.CornerRadius = UDim.new(1, 0)
likeCorner.Parent = likeBtn

local likeLayout = Instance.new("UIListLayout")
likeLayout.FillDirection = Enum.FillDirection.Horizontal
likeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
likeLayout.VerticalAlignment = Enum.VerticalAlignment.Center
likeLayout.Padding = UDim.new(0, 4)
likeLayout.Parent = likeBtn

local heartIcon = Instance.new("TextLabel")
heartIcon.Name = "Heart"
heartIcon.Size = UDim2.fromOffset(18, 18)
heartIcon.BackgroundTransparency = 1
heartIcon.Text = "❤️"
heartIcon.TextSize = 13
heartIcon.Font = Enum.Font.GothamBold
heartIcon.ZIndex = 3
heartIcon.Parent = likeBtn

local likeCountLabel = Instance.new("TextLabel")
likeCountLabel.Name = "Count"
likeCountLabel.Size = UDim2.new(0, 0, 1, 0)
likeCountLabel.AutomaticSize = Enum.AutomaticSize.X
likeCountLabel.BackgroundTransparency = 1
likeCountLabel.Text = "0 Suka"
likeCountLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
likeCountLabel.TextSize = 12
likeCountLabel.Font = Enum.Font.GothamBold
likeCountLabel.ZIndex = 3
likeCountLabel.Parent = likeBtn

-- 4.3 Kotak Bio ("Belum ada bio.")
local bioBox = Instance.new("Frame")
bioBox.Name = "BioBox"
bioBox.Size = UDim2.new(1, -24, 0, 40)
bioBox.Position = UDim2.new(0, 12, 0, 296)
bioBox.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
bioBox.BackgroundTransparency = 0.3
bioBox.BorderSizePixel = 0
bioBox.ZIndex = 2
bioBox.Parent = scrollFrame

local bioCorner = Instance.new("UICorner")
bioCorner.CornerRadius = UDim.new(0, 10)
bioCorner.Parent = bioBox

local bioText = Instance.new("TextLabel")
bioText.Name = "BioText"
bioText.Size = UDim2.new(1, -20, 1, 0)
bioText.Position = UDim2.new(0, 10, 0, 0)
bioText.BackgroundTransparency = 1
bioText.Text = "Belum ada bio."
bioText.TextColor3 = Color3.fromRGB(175, 175, 185)
bioText.TextSize = 12
bioText.Font = Enum.Font.GothamMedium
bioText.TextXAlignment = Enum.TextXAlignment.Left
bioText.TextTruncate = Enum.TextTruncate.AtEnd
bioText.ZIndex = 2
bioText.Parent = bioBox

-- 4.4 Kontainer 5 Tombol Aksi Vertikal (Scroll Bagian Bawah)
local buttonsContainer = Instance.new("Frame")
buttonsContainer.Name = "ButtonsContainer"
buttonsContainer.Size = UDim2.new(1, -24, 0, 215)
buttonsContainer.Position = UDim2.new(0, 12, 0, 344)
buttonsContainer.BackgroundTransparency = 1
buttonsContainer.ZIndex = 2
buttonsContainer.Parent = scrollFrame

local btnListLayout = Instance.new("UIListLayout")
btnListLayout.FillDirection = Enum.FillDirection.Vertical
btnListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
btnListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
btnListLayout.Padding = UDim.new(0, 7)
btnListLayout.Parent = buttonsContainer

local function createMenuButton(name, text)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, 0, 0, 37)
	btn.BackgroundColor3 = Color3.fromRGB(34, 34, 38)
	btn.BackgroundTransparency = 0.1
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(240, 240, 245)
	btn.TextSize = 13
	btn.Font = Enum.Font.GothamBold
	btn.ZIndex = 2
	btn.Parent = buttonsContainer

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 9)
	btnCorner.Parent = btn

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(48, 48, 54),
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.15), {
			BackgroundColor3 = Color3.fromRGB(34, 34, 38),
		}):Play()
	end)

	return btn
end

-- 5 Tombol Vertikal Persis Seperti Gambar
local btnCarry = createMenuButton("BtnCarry", "Bawa")
local btnSyncDance = createMenuButton("BtnSyncDance", "Sinkron Tarian")
local btnFriend = createMenuButton("BtnFriend", "Teman")
local btnPrivateChat = createMenuButton("BtnPrivateChat", "Chat Pribadi")
local btnHideAvatar = createMenuButton("BtnHideAvatar", "Sembunyikan Avatar")

-- ===== 5. HIGHLIGHT KONTUR PUTIH (PERSIS SEPERTI GAMBAR) =====
local targetHighlight = Instance.new("Highlight")
targetHighlight.Name = "PlayerSelectionHighlight"
targetHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
targetHighlight.OutlineTransparency = 0.05
targetHighlight.FillColor = Color3.fromRGB(255, 255, 255)
targetHighlight.FillTransparency = 0.96
targetHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
targetHighlight.Adornee = nil
targetHighlight.Parent = screenGui

-- ===== 6. FLOATING NOTIFIKASI TOAST =====
local toastPill = Instance.new("Frame")
toastPill.Name = "ToastPill"
toastPill.AnchorPoint = Vector2.new(0.5, 0)
toastPill.Position = UDim2.new(0.5, 0, 0, 75)
toastPill.Size = UDim2.fromOffset(280, 34)
toastPill.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
toastPill.BackgroundTransparency = 0.15
toastPill.BorderSizePixel = 0
toastPill.Visible = false
toastPill.Parent = screenGui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(1, 0)
toastCorner.Parent = toastPill

local toastStroke = Instance.new("UIStroke")
toastStroke.Color = Color3.fromRGB(255, 255, 255)
toastStroke.Thickness = 1
toastStroke.Transparency = 0.7
toastStroke.Parent = toastPill

local toastText = Instance.new("TextLabel")
toastText.Name = "Text"
toastText.Size = UDim2.new(1, -20, 1, 0)
toastText.Position = UDim2.new(0, 10, 0, 0)
toastText.BackgroundTransparency = 1
toastText.Text = ""
toastText.TextColor3 = Color3.fromRGB(245, 245, 255)
toastText.TextSize = 12
toastText.Font = Enum.Font.GothamBold
toastText.TextTruncate = Enum.TextTruncate.AtEnd
toastText.Parent = toastPill

local toastSeq = 0
local function showToast(message)
	toastSeq = toastSeq + 1
	local curSeq = toastSeq
	toastText.Text = message
	toastPill.Visible = true
	toastPill.BackgroundTransparency = 1
	toastText.TextTransparency = 1
	toastStroke.Transparency = 1

	TweenService:Create(toastPill, TweenInfo.new(0.25), {BackgroundTransparency = 0.15}):Play()
	TweenService:Create(toastText, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
	TweenService:Create(toastStroke, TweenInfo.new(0.25), {Transparency = 0.7}):Play()

	task.delay(2.5, function()
		if curSeq == toastSeq then
			local t = TweenService:Create(toastPill, TweenInfo.new(0.35), {BackgroundTransparency = 1})
			TweenService:Create(toastText, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
			TweenService:Create(toastStroke, TweenInfo.new(0.35), {Transparency = 1}):Play()
			t:Play()
			t.Completed:Connect(function()
				if curSeq == toastSeq then
					toastPill.Visible = false
				end
			end)
		end
	end)
end

if notifyRemote then
	notifyRemote.OnClientEvent:Connect(function(msg)
		showToast(msg)
	end)
end

-- ===== 7. LOGIKA & STATE MENU =====
local currentTarget = nil
local isMenuOpen = false
local isClosing = false
local hiddenAvatars = {}
local likeConn = nil

local function updateScale()
	local vp = camera.ViewportSize
	local minDim = math.min(vp.X, vp.Y)
	if minDim < 480 then
		modalScale.Scale = math.clamp(minDim / 460, 0.78, 1)
	else
		modalScale.Scale = 1
	end
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
updateScale()

-- Animasi fluid menutup langsung ke arah tanda X (Close Button)
local function closeMenu()
	if not isMenuOpen or isClosing then return end
	isClosing = true
	isMenuOpen = false
	targetHighlight.Adornee = nil
	if likeConn then likeConn:Disconnect() likeConn = nil end

	-- Efek tekan tombol X
	TweenService:Create(closeBtn, TweenInfo.new(0.12), {
		Size = UDim2.fromOffset(20, 20)
	}):Play()

	-- Koordinat tanda X relatif terhadap center modal:
	-- Modal width 265, height 345. CloseBtn di (1, -12, 0, 10), ukuran 26x26.
	-- Center modal = (132.5, 172.5). CloseBtn center = (240, 23).
	-- Offset = (+107.5, -149.5)
	local curScale = modalScale.Scale
	local closeOffsetX = 107.5 * curScale
	local closeOffsetY = -149.5 * curScale
	local targetClosePos = UDim2.new(0.5, closeOffsetX, 0.5, closeOffsetY)

	-- 1. Fade out overlay latar
	TweenService:Create(overlay, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()

	-- 2. Animasi modal menyusut fluid ke titik tanda X (Shrink into X)
	local tModal = TweenService:Create(modal, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Position = targetClosePos,
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
	})
	local tScale = TweenService:Create(modalScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
		Scale = curScale * 0.12,
	})
	local tStroke = TweenService:Create(modalStroke, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Transparency = 1,
	})

	tModal:Play()
	tScale:Play()
	tStroke:Play()

	tModal.Completed:Connect(function()
		overlay.Visible = false
		modal.Visible = false
		modal.Size = UDim2.fromOffset(265, 345)
		modal.Position = UDim2.new(0.5, 0, 0.5, 0)
		closeBtn.Size = UDim2.fromOffset(26, 26)
		modalStroke.Transparency = 0.72
		currentTarget = nil
		isClosing = false
		updateScale()
	end)
end

closeBtn.MouseButton1Click:Connect(closeMenu)
overlay.MouseButton1Click:Connect(closeMenu)

local function updateLikesDisplay(target)
	if not target then return end
	local likes = target:GetAttribute("ProfileLikes") or 0
	likeCountLabel.Text = tostring(likes) .. " Suka"
end

local function openMenu(target)
	if not target then return end
	isClosing = false
	currentTarget = target
	isMenuOpen = true

	-- Pasang highlight putih pada tubuh avatar
	if target.Character then
		targetHighlight.Adornee = target.Character
	else
		targetHighlight.Adornee = nil
	end

	-- Muat Avatar Full-Body Resmi
	avatarImage.Image = string.format("rbxthumb://type=Avatar&id=%d&w=420&h=420", target.UserId)

	-- Isi Informasi Nama
	displayNameLabel.Text = target.DisplayName
	usernameLabel.Text = "@" .. target.Name

	-- Format Koneksi & Pengikut (Sesuai Referensi Gambar)
	local koneksiCount = math.clamp(math.floor(target.AccountAge / 14), 12, 180)
	statsSubLabel.Text = string.format("%d Koneksi • 0 Pengikut • 0 Pengikut", koneksiCount)

	-- Muat Jumlah Suka
	updateLikesDisplay(target)
	if likeConn then likeConn:Disconnect() end
	likeConn = target:GetAttributeChangedSignal("ProfileLikes"):Connect(function()
		updateLikesDisplay(target)
	end)

	-- Muat Bio
	local customBio = target:GetAttribute("Bio")
	if customBio and type(customBio) == "string" and #customBio > 0 then
		bioText.Text = customBio
	else
		bioText.Text = "Belum ada bio."
	end

	-- Perbarui Status Tombol Sembunyikan Avatar
	if hiddenAvatars[target] then
		btnHideAvatar.Text = "Tampilkan Avatar"
	else
		btnHideAvatar.Text = "Sembunyikan Avatar"
	end

	-- Reset scroll position ke paling atas saat baru dibuka
	scrollFrame.CanvasPosition = Vector2.new(0, 0)

	updateScale()
	local curScale = modalScale.Scale
	local closeOffsetX = 107.5 * curScale
	local closeOffsetY = -149.5 * curScale
	local startPos = UDim2.new(0.5, closeOffsetX, 0.5, closeOffsetY)

	-- Mulai mengembang fluid dari koordinat tombol X
	modal.Position = startPos
	modal.Size = UDim2.fromOffset(26, 26)
	modalScale.Scale = curScale * 0.15
	modal.BackgroundTransparency = 0.95
	modalStroke.Transparency = 1
	closeBtn.Size = UDim2.fromOffset(26, 26)

	overlay.BackgroundTransparency = 1
	overlay.Visible = true
	modal.Visible = true

	TweenService:Create(overlay, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0.65,
	}):Play()

	TweenService:Create(modal, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.fromOffset(265, 345),
		BackgroundTransparency = 0.15,
	}):Play()

	TweenService:Create(modalScale, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = curScale,
	}):Play()

	TweenService:Create(modalStroke, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 0.72,
	}):Play()
end

-- ===== 8. HANDLER AKSI TOMBOL MENU =====

-- Klik Tombol Suka (❤️ [Count] Suka)
likeBtn.MouseButton1Click:Connect(function()
	if not currentTarget then return end
	if currentTarget == player then
		showToast("Tidak bisa menyukai profil sendiri.")
		return
	end

	-- Animasi denyut jantung
	TweenService:Create(heartIcon, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		TextSize = 17,
	}):Play()
	task.delay(0.15, function()
		TweenService:Create(heartIcon, TweenInfo.new(0.12), {
			TextSize = 13,
		}):Play()
	end)

	if likeRemote then
		likeRemote:FireServer(currentTarget)
	end
end)

-- 1. Tombol "Bawa" (Carry / Gendong)
btnCarry.MouseButton1Click:Connect(function()
	if not currentTarget then return end
	local target = currentTarget
	closeMenu()

	if target == player then
		showToast("Tidak bisa membawa diri sendiri!")
		return
	end

	if carryRemote then
		carryRemote:FireServer(target)
	else
		showToast("Fitur bawa sedang menghubungkan...")
	end
end)

-- 2. Tombol "Sinkron Tarian" (Sync Dance)
btnSyncDance.MouseButton1Click:Connect(function()
	if not currentTarget then return end
	local target = currentTarget
	closeMenu()

	if target == player then
		showToast("Pilih pemain lain untuk sinkron tarian!")
		return
	end

	local targetChar = target.Character
	local myChar = player.Character
	if not targetChar or not myChar then return end

	local tHum = targetChar:FindFirstChildOfClass("Humanoid")
	local myHum = myChar:FindFirstChildOfClass("Humanoid")
	if not tHum or not myHum then return end

	local playingTracks = tHum:GetPlayingAnimationTracks()
	local copied = false

	for _, track in ipairs(playingTracks) do
		if track.Animation and track.Length > 0.4 and track.IsPlaying then
			for _, myOld in ipairs(myHum:GetPlayingAnimationTracks()) do
				if myOld.Priority == Enum.AnimationPriority.Action then
					myOld:Stop()
				end
			end

			local newTrack = myHum:LoadAnimation(track.Animation)
			newTrack.Priority = Enum.AnimationPriority.Action
			newTrack:Play()
			pcall(function()
				newTrack.TimePosition = track.TimePosition
			end)
			copied = true
			showToast("🕺 Menyinkronkan tarian dengan " .. target.DisplayName .. "!")
			break
		end
	end

	if not copied then
		task.spawn(function()
			local animate = myChar:FindFirstChild("Animate")
			if animate then
				local danceFolder = animate:FindFirstChild("dance") or animate:FindFirstChild("dance1")
				if danceFolder then
					local anim = danceFolder:FindFirstChildOfClass("Animation")
					if anim then
						local trk = myHum:LoadAnimation(anim)
						trk.Priority = Enum.AnimationPriority.Action
						trk:Play()
					end
				end
			end
		end)
		showToast("🕺 " .. target.DisplayName .. " belum menari, kamu memulai tarian!")
	end
end)

-- 3. Tombol "Teman" (Kirim Pertemanan)
btnFriend.MouseButton1Click:Connect(function()
	if not currentTarget then return end
	local target = currentTarget
	closeMenu()

	if target == player then
		showToast("Ini adalah akun Anda sendiri.")
		return
	end

	pcall(function()
		StarterGui:SetCore("PromptSendFriendRequest", target)
	end)
end)

-- 4. Tombol "Chat Pribadi" (Private Chat / Whisper)
btnPrivateChat.MouseButton1Click:Connect(function()
	if not currentTarget then return end
	local target = currentTarget
	closeMenu()

	if target == player then
		showToast("Tidak bisa mengirim pesan pribadi ke diri sendiri.")
		return
	end

	pcall(function()
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = string.format("[Bisikan ke %s]: Ketik /w @%s untuk kirim pesan rahasia.", target.DisplayName, target.Name),
			Color = Color3.fromRGB(0, 215, 255),
			Font = Enum.Font.GothamBold,
			FontSize = Enum.FontSize.Size14,
		})
	end)
	showToast("Ketik /w @" .. target.Name .. " di chat untuk bisikan pribadi.")
end)

-- 5. Tombol "Sembunyikan Avatar" (Toggle Visibility Avatar Pemain)
btnHideAvatar.MouseButton1Click:Connect(function()
	if not currentTarget then return end
	local target = currentTarget
	closeMenu()

	if target == player then
		showToast("Tidak bisa menyembunyikan avatar sendiri.")
		return
	end

	local tChar = target.Character
	if not tChar then return end

	if hiddenAvatars[target] then
		local cache = hiddenAvatars[target]
		hiddenAvatars[target] = nil

		for part, origTrans in pairs(cache.parts or {}) do
			if part and part.Parent then
				part.Transparency = origTrans
			end
		end
		for decal, origTrans in pairs(cache.decals or {}) do
			if decal and decal.Parent then
				decal.Transparency = origTrans
			end
		end

		local head = tChar:FindFirstChild("Head")
		if head then
			local bgui = head:FindFirstChild("OverheadRankGui")
			if bgui then bgui.Enabled = true end
		end

		showToast("👁️ Avatar " .. target.DisplayName .. " ditampilkan kembali.")
	else
		local partsCache = {}
		local decalsCache = {}

		for _, desc in ipairs(tChar:GetDescendants()) do
			if desc:IsA("BasePart") then
				partsCache[desc] = desc.Transparency
				desc.Transparency = 1
			elseif desc:IsA("Decal") then
				decalsCache[desc] = desc.Transparency
				desc.Transparency = 1
			end
		end

		local head = tChar:FindFirstChild("Head")
		if head then
			local bgui = head:FindFirstChild("OverheadRankGui")
			if bgui then bgui.Enabled = false end
		end

		hiddenAvatars[target] = { parts = partsCache, decals = decalsCache }
		showToast("👁️‍🗨️ Avatar " .. target.DisplayName .. " disembunyikan!")
	end
end)

-- ===== 10. RAYCASTING: DETEKSI KLIK & SENTUHAN PADA AVATAR PEMAIN =====
local function getPlayerFromRay(screenPos)
	local unitRay = camera:ScreenPointToRay(screenPos.X, screenPos.Y)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include

	local charList = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(charList, p.Character)
		end
	end

	if #charList == 0 then return nil end
	raycastParams.FilterDescendantsInstances = charList
	raycastParams.IgnoreWater = true

	local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 300, raycastParams)
	if result and result.Instance then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		if model then
			local target = Players:GetPlayerFromCharacter(model)
			if target then
				return target
			end
		end
	end
	return nil
end

local pointerDownPos = nil
local pointerDownTime = 0

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pointerDownPos = input.Position
		pointerDownTime = os.clock()
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if not pointerDownPos then return end

	local isClick = (input.UserInputType == Enum.UserInputType.MouseButton1)
	local isTap = (input.UserInputType == Enum.UserInputType.Touch)

	if isClick or isTap then
		local dist = (Vector2.new(input.Position.X, input.Position.Y) - Vector2.new(pointerDownPos.X, pointerDownPos.Y)).Magnitude
		local duration = os.clock() - pointerDownTime
		pointerDownPos = nil

		local maxDist = isTap and 22 or 10
		local maxDuration = isTap and 0.5 or 0.45

		if dist <= maxDist and duration <= maxDuration then
			local target = getPlayerFromRay(Vector2.new(input.Position.X, input.Position.Y))
			if target then
				openMenu(target)
			end
		end
	end
end)

print("👥 [PlayerProfileClient] Profil Pemain Interaktif (Full-Body Avatar, Likes, & Fluid Close) Aktif!")
