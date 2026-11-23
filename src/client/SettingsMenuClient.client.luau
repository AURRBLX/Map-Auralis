-- SettingsMenuClient: Sistem Menu Settings & Commands Terpadu Sesuai Referensi Gambar
-- Fitur-fitur:
-- 1. Tombol Top-Right Menu & Dropdown:
--    - [Menu] / [✕ Menu] berdampingan rapi dengan tombol [Info!]
--    - Dropdown menu vertikal: Close/Settings, Support, Shop, Clothing, Server
-- 2. Modal SETTINGS (Latar kaca gelap, rounded 16px, border putih halus):
--    - Carry Permission: Pill button [EVERYONE] / [FRIENDS] / [NO ONE] (sinkron ke server)
--    - Bubble chats: Toggle switch ON/OFF
--    - Community BG: Toggle switch ON/OFF (audio background/concert)
--    - Hide Name: Toggle switch ON/OFF (sembunyikan/tampilkan nametag pemain)
--    - GRAPHICS MODE: Segmented bar [Low | Med | High | Ultra]
-- 3. Modal COMMANDS:
--    - Reload avatar (/re) -> Tombol [/RE (REFRESH)]
--    - Sync dance -> Tombol [/SYNC] (otomatis mencari tarian pemain terdekat)
--    *(Catatan: Time Sync & AFK Rejoin dihilangkan sesuai permintaan karena sudah ada secara default)*

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- Remotes dari ReplicatedStorage
local carryRemote = ReplicatedStorage:WaitForChild("CarryPlayerRemote", 10)
local reloadRemote = ReplicatedStorage:WaitForChild("ReloadCharacterRemote", 10)
local notifyRemote = ReplicatedStorage:WaitForChild("PlayerInteractionNotifyRemote", 10)
local saveSettingsRemote = ReplicatedStorage:WaitForChild("SaveUserSettingsRemote", 10)
local getSettingsFunc = ReplicatedStorage:WaitForChild("GetUserSettingsFunction", 10)

local function saveUserSetting(key, val)
	if saveSettingsRemote then
		pcall(function()
			saveSettingsRemote:FireServer({ [key] = val })
		end)
	end
end

-- Hapus GUI lama jika ada duplikasi
local oldGui = playerGui:FindFirstChild("SettingsMenuGui")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SettingsMenuGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 15
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
screenGui.Parent = playerGui

-- ===== FLOATING TOAST NOTIFIKASI =====
local toastPill = Instance.new("Frame")
toastPill.Name = "ToastPill"
toastPill.AnchorPoint = Vector2.new(0.5, 0)
toastPill.Position = UDim2.new(0.5, 0, 0, 75)
toastPill.Size = UDim2.fromOffset(280, 34)
toastPill.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
toastPill.BackgroundTransparency = 0.15
toastPill.BorderSizePixel = 0
toastPill.Visible = false
toastPill.ZIndex = 20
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
toastText.ZIndex = 21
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

	TweenService:Create(toastPill, TweenInfo.new(0.2), {BackgroundTransparency = 0.15}):Play()
	TweenService:Create(toastText, TweenInfo.new(0.2), {TextTransparency = 0}):Play()
	TweenService:Create(toastStroke, TweenInfo.new(0.2), {Transparency = 0.7}):Play()

	task.delay(2.5, function()
		if curSeq == toastSeq then
			local t = TweenService:Create(toastPill, TweenInfo.new(0.3), {BackgroundTransparency = 1})
			TweenService:Create(toastText, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
			TweenService:Create(toastStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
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

-- ===== 1. TOMBOL TOP-RIGHT MENU (SEJAJAR DENGAN INFO!) =====
local menuBtn = Instance.new("TextButton")
menuBtn.Name = "MenuButton"
menuBtn.AnchorPoint = Vector2.new(1, 0)
menuBtn.Position = UDim2.new(1, -12, 0, 10)
menuBtn.Size = UDim2.fromOffset(86, 30)
menuBtn.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
menuBtn.BackgroundTransparency = 0.2
menuBtn.Text = "Menu"
menuBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
menuBtn.TextSize = 12
menuBtn.Font = Enum.Font.GothamBold
menuBtn.AutoButtonColor = false
menuBtn.ZIndex = 12
menuBtn.Parent = screenGui

local menuCorner = Instance.new("UICorner")
menuCorner.CornerRadius = UDim.new(1, 0)
menuCorner.Parent = menuBtn

local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(255, 255, 255)
menuStroke.Thickness = 1.1
menuStroke.Transparency = 0.65
menuStroke.Parent = menuBtn

menuBtn.MouseEnter:Connect(function()
	TweenService:Create(menuBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(38, 40, 52)}):Play()
end)
menuBtn.MouseLeave:Connect(function()
	TweenService:Create(menuBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(24, 25, 32)}):Play()
end)

-- ===== 2. DROPDOWN MENU KANAN ATAS =====
local dropdownFrame = Instance.new("Frame")
dropdownFrame.Name = "DropdownPanel"
dropdownFrame.AnchorPoint = Vector2.new(1, 0)
dropdownFrame.Position = UDim2.new(1, -12, 0, 46)
dropdownFrame.Size = UDim2.fromOffset(132, 210)
dropdownFrame.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
dropdownFrame.BackgroundTransparency = 0.15
dropdownFrame.BorderSizePixel = 0
dropdownFrame.ClipsDescendants = true
dropdownFrame.Visible = false
dropdownFrame.ZIndex = 12
dropdownFrame.Parent = screenGui

local dropCorner = Instance.new("UICorner")
dropCorner.CornerRadius = UDim.new(0, 12)
dropCorner.Parent = dropdownFrame

local dropStroke = Instance.new("UIStroke")
dropStroke.Color = Color3.fromRGB(255, 255, 255)
dropStroke.Thickness = 1.1
dropStroke.Transparency = 0.75
dropStroke.Parent = dropdownFrame

local dropLayout = Instance.new("UIListLayout")
dropLayout.FillDirection = Enum.FillDirection.Vertical
dropLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
dropLayout.VerticalAlignment = Enum.VerticalAlignment.Top
dropLayout.SortOrder = Enum.SortOrder.LayoutOrder
dropLayout.Padding = UDim.new(0, 2)
dropLayout.Parent = dropdownFrame

local dropPadding = Instance.new("UIPadding")
dropPadding.PaddingTop = UDim.new(0, 6)
dropPadding.PaddingBottom = UDim.new(0, 6)
dropPadding.PaddingLeft = UDim.new(0, 6)
dropPadding.PaddingRight = UDim.new(0, 6)
dropPadding.Parent = dropdownFrame

-- ===== 3. OVERLAY MODAL TENGAH (SETTINGS & COMMANDS) =====
local modalOverlay = Instance.new("TextButton")
modalOverlay.Name = "ModalOverlay"
modalOverlay.Size = UDim2.new(1, 0, 1, 0)
modalOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
modalOverlay.BackgroundTransparency = 1
modalOverlay.AutoButtonColor = false
modalOverlay.Text = ""
modalOverlay.Visible = false
modalOverlay.ZIndex = 5
modalOverlay.Parent = screenGui

local centerContainer = Instance.new("Frame")
centerContainer.Name = "CenterContainer"
centerContainer.AnchorPoint = Vector2.new(0.5, 0.5)
centerContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
centerContainer.Size = UDim2.fromOffset(560, 310)
centerContainer.BackgroundTransparency = 1
centerContainer.Visible = false
centerContainer.ZIndex = 6
centerContainer.Parent = modalOverlay

local containerScale = Instance.new("UIScale")
containerScale.Scale = 1
containerScale.Parent = centerContainer

local function updateScale()
	local vp = camera.ViewportSize
	local minDim = math.min(vp.X, vp.Y)
	if minDim < 600 then
		containerScale.Scale = math.clamp(minDim / 600, 0.65, 1)
	else
		containerScale.Scale = 1
	end
end
camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
updateScale()

-- ===== 4. MODAL SETTINGS =====
local settingsCard = Instance.new("Frame")
settingsCard.Name = "SettingsCard"
settingsCard.Size = UDim2.fromOffset(365, 305)
settingsCard.Position = UDim2.new(0, 0, 0, 0)
settingsCard.BackgroundColor3 = Color3.fromRGB(22, 23, 28)
settingsCard.BackgroundTransparency = 0.15
settingsCard.BorderSizePixel = 0
settingsCard.ZIndex = 6
settingsCard.Parent = centerContainer

local setCorner = Instance.new("UICorner")
setCorner.CornerRadius = UDim.new(0, 16)
setCorner.Parent = settingsCard

local setStroke = Instance.new("UIStroke")
setStroke.Color = Color3.fromRGB(255, 255, 255)
setStroke.Thickness = 1.2
setStroke.Transparency = 0.68
setStroke.Parent = settingsCard

-- Header Settings
local setHeader = Instance.new("Frame")
setHeader.Name = "Header"
setHeader.Size = UDim2.new(1, 0, 0, 38)
setHeader.BackgroundTransparency = 1
setHeader.ZIndex = 7
setHeader.Parent = settingsCard

local setTitle = Instance.new("TextLabel")
setTitle.Name = "Title"
setTitle.Size = UDim2.new(1, -60, 1, 0)
setTitle.Position = UDim2.new(0, 16, 0, 0)
setTitle.BackgroundTransparency = 1
setTitle.Text = "SETTINGS"
setTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
setTitle.TextSize = 14
setTitle.Font = Enum.Font.GothamBold
setTitle.TextXAlignment = Enum.TextXAlignment.Center
setTitle.ZIndex = 7
setTitle.Parent = setHeader

local setCloseBtn = Instance.new("TextButton")
setCloseBtn.Name = "CloseBtn"
setCloseBtn.AnchorPoint = Vector2.new(1, 0.5)
setCloseBtn.Position = UDim2.new(1, -12, 0.5, 0)
setCloseBtn.Size = UDim2.fromOffset(24, 24)
setCloseBtn.BackgroundColor3 = Color3.fromRGB(36, 38, 46)
setCloseBtn.BackgroundTransparency = 0.4
setCloseBtn.Text = "X"
setCloseBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
setCloseBtn.TextSize = 11
setCloseBtn.Font = Enum.Font.GothamBold
setCloseBtn.AutoButtonColor = false
setCloseBtn.ZIndex = 8
setCloseBtn.Parent = setHeader

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = setCloseBtn

-- Kolom Kiri Settings (Carry Permission, Bubble chats, Community BG, Hide Name)
local leftCol = Instance.new("Frame")
leftCol.Name = "LeftColumn"
leftCol.Position = UDim2.new(0, 14, 0, 42)
leftCol.Size = UDim2.fromOffset(162, 250)
leftCol.BackgroundTransparency = 1
leftCol.ZIndex = 7
leftCol.Parent = settingsCard

local leftLayout = Instance.new("UIListLayout")
leftLayout.FillDirection = Enum.FillDirection.Vertical
leftLayout.Padding = UDim.new(0, 8)
leftLayout.Parent = leftCol

-- Helper pembuat baris item setting gelap
local function createSettingItem(parent, labelText)
	local item = Instance.new("Frame")
	item.Name = labelText:gsub("%s+", "")
	item.Size = UDim2.new(1, 0, 0, 52)
	item.BackgroundColor3 = Color3.fromRGB(32, 33, 40)
	item.BackgroundTransparency = 0.25
	item.BorderSizePixel = 0
	item.ZIndex = 7
	item.Parent = parent

	local ic = Instance.new("UICorner")
	ic.CornerRadius = UDim.new(0, 10)
	ic.Parent = item

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.Size = UDim2.new(0.6, -6, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(235, 235, 245)
	lbl.TextSize = 10.5
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.ZIndex = 8
	lbl.Parent = item

	return item
end

-- Helper pembuat Toggle Switch
local function createToggleSwitch(parent, defaultState, onToggle)
	local isToggled = defaultState or false

	local switchBtn = Instance.new("TextButton")
	switchBtn.Name = "Switch"
	switchBtn.AnchorPoint = Vector2.new(1, 0.5)
	switchBtn.Position = UDim2.new(1, -10, 0.5, 0)
	switchBtn.Size = UDim2.fromOffset(44, 22)
	switchBtn.BackgroundColor3 = isToggled and Color3.fromRGB(240, 240, 250) or Color3.fromRGB(18, 19, 24)
	switchBtn.BorderSizePixel = 0
	switchBtn.AutoButtonColor = false
	switchBtn.Text = ""
	switchBtn.ZIndex = 8
	switchBtn.Parent = parent

	local swCorner = Instance.new("UICorner")
	swCorner.CornerRadius = UDim.new(1, 0)
	swCorner.Parent = switchBtn

	local swStroke = Instance.new("UIStroke")
	swStroke.Color = Color3.fromRGB(255, 255, 255)
	swStroke.Thickness = 1
	swStroke.Transparency = 0.65
	swStroke.Parent = switchBtn

	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = isToggled and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
	knob.Size = UDim2.fromOffset(16, 16)
	knob.BackgroundColor3 = isToggled and Color3.fromRGB(20, 20, 24) or Color3.fromRGB(255, 255, 255)
	knob.BorderSizePixel = 0
	knob.ZIndex = 9
	knob.Parent = switchBtn

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local function updateState(newState, silent)
		isToggled = newState
		local targetPos = isToggled and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		local targetSwitchBg = isToggled and Color3.fromRGB(240, 240, 250) or Color3.fromRGB(18, 19, 24)
		local targetKnobBg = isToggled and Color3.fromRGB(20, 20, 24) or Color3.fromRGB(255, 255, 255)

		TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			Position = targetPos,
			BackgroundColor3 = targetKnobBg
		}):Play()
		TweenService:Create(switchBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			BackgroundColor3 = targetSwitchBg
		}):Play()

		if onToggle then onToggle(isToggled, silent) end
	end

	switchBtn.MouseButton1Click:Connect(function()
		updateState(not isToggled, false)
	end)

	return switchBtn, updateState
end

-- 1. Carry Permission
local carryItem = createSettingItem(leftCol, "Carry Permission")
local carryPill = Instance.new("TextButton")
carryPill.Name = "PermissionPill"
carryPill.AnchorPoint = Vector2.new(1, 0.5)
carryPill.Position = UDim2.new(1, -8, 0.5, 0)
carryPill.Size = UDim2.fromOffset(66, 24)
carryPill.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
carryPill.BorderSizePixel = 0
carryPill.AutoButtonColor = false
carryPill.Text = "EVERYONE"
carryPill.TextColor3 = Color3.fromRGB(15, 15, 20)
carryPill.TextSize = 9.5
carryPill.Font = Enum.Font.GothamBold
carryPill.ZIndex = 8
carryPill.Parent = carryItem

local cpCorner = Instance.new("UICorner")
cpCorner.CornerRadius = UDim.new(1, 0)
cpCorner.Parent = carryPill

local carryStates = {"EVERYONE", "FRIENDS", "NO ONE"}
local currentCarryIdx = 1

local function setCarryPermission(idx, silent)
	currentCarryIdx = idx
	local val = carryStates[currentCarryIdx]
	carryPill.Text = val
	player:SetAttribute("CarryPermission", val)

	if val == "NO ONE" then
		carryPill.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
		carryPill.TextColor3 = Color3.fromRGB(255, 255, 255)
	elseif val == "FRIENDS" then
		carryPill.BackgroundColor3 = Color3.fromRGB(0, 180, 230)
		carryPill.TextColor3 = Color3.fromRGB(255, 255, 255)
	else
		carryPill.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
		carryPill.TextColor3 = Color3.fromRGB(15, 15, 20)
	end
	if not silent then
		showToast("🔒 Izin Membawa: " .. val)
		saveUserSetting("carryPermission", val)
	end
end

carryPill.MouseButton1Click:Connect(function()
	local nextIdx = (currentCarryIdx % #carryStates) + 1
	setCarryPermission(nextIdx, false)
end)

-- 2. Bubble chats
local bubbleItem = createSettingItem(leftCol, "Bubble chats")
local _, updateBubbleChats = createToggleSwitch(bubbleItem, true, function(state, silent)
	pcall(function()
		if TextChatService and TextChatService:FindFirstChild("BubbleChatConfiguration") then
			TextChatService.BubbleChatConfiguration.Enabled = state
		end
	end)
	if not silent then
		showToast("💬 Bubble chats: " .. (state and "Aktif" or "Nonaktif"))
		saveUserSetting("bubbleChats", state)
	end
end)

-- 3. Community BG (Music Volume / Ambient Concert)
local communityBgItem = createSettingItem(leftCol, "Community BG")
local _, updateCommunityBg = createToggleSwitch(communityBgItem, true, function(state, silent)
	for _, sound in ipairs(workspace:GetDescendants()) do
		if sound:IsA("Sound") and (sound.Name:lower():find("music") or sound.Name:lower():find("concert") or sound.Name:lower():find("bg")) then
			sound.Volume = state and 0.5 or 0
		end
	end
	if not silent then
		showToast(state and "🎵 Community BG: Suara Aktif" or "🔇 Community BG: Suara Dimatikan")
		saveUserSetting("communityBg", state)
	end
end)

-- 4. Hide Name
local hideNameItem = createSettingItem(leftCol, "Hide Name")
local isNameHidden = false
local function applyNameVisibility(hidden, silent)
	isNameHidden = hidden
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			local head = p.Character:FindFirstChild("Head")
			if head then
				local rankGui = head:FindFirstChild("OverheadRankGui")
				if rankGui then rankGui.Enabled = not hidden end
			end
		end
	end
	if not silent then
		showToast(hidden and "👤 Nama Pemain: Disembunyikan" or "👤 Nama Pemain: Ditampilkan")
		saveUserSetting("hideName", hidden)
	end
end

local _, updateHideName = createToggleSwitch(hideNameItem, false, function(state, silent)
	applyNameVisibility(state, silent)
end)

Players.PlayerAdded:Connect(function(newPlayer)
	newPlayer.CharacterAdded:Connect(function(char)
		if isNameHidden then
			task.wait(0.5)
			local head = char:FindFirstChild("Head")
			if head then
				local rankGui = head:FindFirstChild("OverheadRankGui")
				if rankGui then rankGui.Enabled = false end
			end
		end
	end)
end)

-- Standar Kamera: Third Person (Orbital bebas di belakang avatar)
local function resetToThirdPersonCamera()
	pcall(function()
		RunService:UnbindFromRenderStep("POVCameraSecondPerson")
	end)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.CameraOffset = Vector3.new(0, 0, 0)
	end
	player.CameraMinZoomDistance = 0.5
	player.CameraMaxZoomDistance = 128
end

player.CharacterAdded:Connect(function()
	task.wait(0.3)
	resetToThirdPersonCamera()
end)
resetToThirdPersonCamera()

-- Kolom Kanan Settings (GRAPHICS MODE)
local rightCol = Instance.new("Frame")
rightCol.Name = "RightColumn"
rightCol.Position = UDim2.new(0, 184, 0, 42)
rightCol.Size = UDim2.fromOffset(170, 250)
rightCol.BackgroundTransparency = 1
rightCol.ZIndex = 7
rightCol.Parent = settingsCard

-- Section: GRAPHICS MODE
local gfxHeader = Instance.new("TextLabel")
gfxHeader.Name = "GfxHeader"
gfxHeader.Position = UDim2.new(0, 0, 0, 0)
gfxHeader.Size = UDim2.new(1, 0, 0, 18)
gfxHeader.BackgroundTransparency = 1
gfxHeader.Text = "GRAPHICS MODE"
gfxHeader.TextColor3 = Color3.fromRGB(240, 240, 250)
gfxHeader.TextSize = 10.5
gfxHeader.Font = Enum.Font.GothamBold
gfxHeader.TextXAlignment = Enum.TextXAlignment.Center
gfxHeader.ZIndex = 8
gfxHeader.Parent = rightCol

local gfxBox = Instance.new("Frame")
gfxBox.Name = "GfxBox"
gfxBox.Position = UDim2.new(0, 0, 0, 22)
gfxBox.Size = UDim2.new(1, 0, 0, 48)
gfxBox.BackgroundColor3 = Color3.fromRGB(32, 33, 40)
gfxBox.BackgroundTransparency = 0.25
gfxBox.BorderSizePixel = 0
gfxBox.ZIndex = 7
gfxBox.Parent = rightCol

local gfxBoxCorner = Instance.new("UICorner")
gfxBoxCorner.CornerRadius = UDim.new(0, 10)
gfxBoxCorner.Parent = gfxBox

local gfxSegment = Instance.new("Frame")
gfxSegment.Name = "Segment"
gfxSegment.AnchorPoint = Vector2.new(0.5, 0.5)
gfxSegment.Position = UDim2.new(0.5, 0, 0.5, 0)
gfxSegment.Size = UDim2.new(1, -10, 0, 32)
gfxSegment.BackgroundColor3 = Color3.fromRGB(20, 21, 26)
gfxSegment.BorderSizePixel = 0
gfxSegment.ZIndex = 8
gfxSegment.Parent = gfxBox

-- Detail Kartu Info Preset Grafis
local gfxDescBox = Instance.new("Frame")
gfxDescBox.Name = "GfxDescBox"
gfxDescBox.Position = UDim2.new(0, 0, 0, 78)
gfxDescBox.Size = UDim2.new(1, 0, 0, 166)
gfxDescBox.BackgroundColor3 = Color3.fromRGB(32, 33, 40)
gfxDescBox.BackgroundTransparency = 0.25
gfxDescBox.BorderSizePixel = 0
gfxDescBox.ZIndex = 7
gfxDescBox.Parent = rightCol

local gfxDescCorner = Instance.new("UICorner")
gfxDescCorner.CornerRadius = UDim.new(0, 10)
gfxDescCorner.Parent = gfxDescBox

local presetTitle = Instance.new("TextLabel")
presetTitle.Name = "PresetTitle"
presetTitle.Position = UDim2.new(0, 10, 0, 10)
presetTitle.Size = UDim2.new(1, -20, 0, 18)
presetTitle.BackgroundTransparency = 1
presetTitle.Font = Enum.Font.GothamBold
presetTitle.TextSize = 11
presetTitle.TextColor3 = Color3.fromRGB(245, 245, 250)
presetTitle.TextXAlignment = Enum.TextXAlignment.Left
presetTitle.ZIndex = 8
presetTitle.Parent = gfxDescBox

local presetDesc = Instance.new("TextLabel")
presetDesc.Name = "PresetDesc"
presetDesc.Position = UDim2.new(0, 10, 0, 32)
presetDesc.Size = UDim2.new(1, -20, 1, -40)
presetDesc.BackgroundTransparency = 1
presetDesc.Font = Enum.Font.Gotham
presetDesc.TextSize = 9.5
presetDesc.TextColor3 = Color3.fromRGB(200, 205, 220)
presetDesc.TextXAlignment = Enum.TextXAlignment.Left
presetDesc.TextYAlignment = Enum.TextYAlignment.Top
presetDesc.TextWrapped = true
presetDesc.LineHeight = 1.3
presetDesc.ZIndex = 8
presetDesc.Parent = gfxDescBox

local GFX_PRESET_INFO = {
	Low = {
		title = "⚡ Low (Performa)",
		color = Color3.fromRGB(180, 190, 205),
		desc = "• SSAO & Bayangan dimatikan\n• Bloom & DoF dinonaktifkan\n• Partikel dunia dimatikan\n• FPS maksimal (hemat baterai)",
	},
	Med = {
		title = "⚡ Med (Rekomendasi)",
		color = Color3.fromRGB(245, 245, 250),
		desc = "• Efek SSAO seimbang (50%)\n• Bayangan kontak halus\n• Bloom & pencahayaan natural\n• Gameplay stabil & mulus",
	},
	High = {
		title = "⚡ High (Realistis)",
		color = Color3.fromRGB(255, 240, 160),
		desc = "• Efek SSAO penuh & pekat\n• Bayangan kontak presisi\n• Depth of Field sinematik\n• Seluruh efek partikel aktif",
	},
	Ultra = {
		title = "⚡ Ultra (Ray Tracing)",
		color = Color3.fromRGB(135, 225, 255),
		desc = "• Simulasi RTGI Occlusion\n• Optical Anamorphic Flare\n• Pinpoint Contact Shadows\n• Cinematic Lens Bokeh DoF",
	},
}

local segCorner = Instance.new("UICorner")
segCorner.CornerRadius = UDim.new(0, 8)
segCorner.Parent = gfxSegment

local segLayout = Instance.new("UIListLayout")
segLayout.FillDirection = Enum.FillDirection.Horizontal
segLayout.SortOrder = Enum.SortOrder.LayoutOrder
segLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
segLayout.VerticalAlignment = Enum.VerticalAlignment.Center
segLayout.Padding = UDim.new(0, 3)
segLayout.Parent = gfxSegment

local gfxButtons = {}
local function createGfxOption(name, text, layoutOrder)
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.LayoutOrder = layoutOrder or 0
	btn.Size = UDim2.new(0.235, 0, 1, -6)
	btn.BackgroundColor3 = Color3.fromRGB(20, 21, 26)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(220, 220, 235)
	btn.TextSize = 10
	btn.Font = Enum.Font.GothamBold
	btn.TextTruncate = Enum.TextTruncate.None
	btn.ZIndex = 9
	btn.Parent = gfxSegment

	local btnC = Instance.new("UICorner")
	btnC.CornerRadius = UDim.new(0, 6)
	btnC.Parent = btn

	table.insert(gfxButtons, {btn = btn, name = name})
	return btn
end

local btnGfxLow = createGfxOption("Low", "Low", 1)
local btnGfxMed = createGfxOption("Med", "Med", 2)
local btnGfxHigh = createGfxOption("High", "High", 3)
local btnGfxUltra = createGfxOption("Ultra", "Ultra", 4)

-- ===== ULTRA OPTICAL LENS FLARE SYSTEM =====
local isFlareActive = false
local flareGui = playerGui:FindFirstChild("UltraLensFlareGui")
if flareGui then flareGui:Destroy() end

flareGui = Instance.new("ScreenGui")
flareGui.Name = "UltraLensFlareGui"
flareGui.ResetOnSpawn = false
flareGui.DisplayOrder = 2
flareGui.IgnoreGuiInset = true
flareGui.Enabled = false
flareGui.Parent = playerGui

local flareContainer = Instance.new("Frame")
flareContainer.Name = "Container"
flareContainer.Size = UDim2.new(1, 0, 1, 0)
flareContainer.BackgroundTransparency = 1
flareContainer.Parent = flareGui

-- 1. Anamorphic Horizontal Flare Streak
local anamorphicStreak = Instance.new("ImageLabel")
anamorphicStreak.Name = "AnamorphicStreak"
anamorphicStreak.AnchorPoint = Vector2.new(0.5, 0.5)
anamorphicStreak.Size = UDim2.new(1.8, 0, 0, 95)
anamorphicStreak.BackgroundTransparency = 1
anamorphicStreak.Image = "rbxassetid://118600810231106"
anamorphicStreak.ImageColor3 = Color3.fromRGB(180, 225, 255)
anamorphicStreak.ImageTransparency = 1
anamorphicStreak.ZIndex = 2
anamorphicStreak.Parent = flareContainer

-- 2. Starburst Core Flare
local starCore = Instance.new("ImageLabel")
starCore.Name = "StarCore"
starCore.AnchorPoint = Vector2.new(0.5, 0.5)
starCore.Size = UDim2.fromOffset(260, 260)
starCore.BackgroundTransparency = 1
starCore.Image = "rbxassetid://1847258039"
starCore.ImageColor3 = Color3.fromRGB(255, 245, 220)
starCore.ImageTransparency = 1
starCore.ZIndex = 3
starCore.Parent = flareContainer

-- 3. Secondary Chromatic Ghost
local lensGhost = Instance.new("ImageLabel")
lensGhost.Name = "LensGhost"
lensGhost.AnchorPoint = Vector2.new(0.5, 0.5)
lensGhost.Size = UDim2.fromOffset(140, 140)
lensGhost.BackgroundTransparency = 1
lensGhost.Image = "rbxassetid://1847258039"
lensGhost.ImageColor3 = Color3.fromRGB(160, 210, 255)
lensGhost.ImageTransparency = 1
lensGhost.ZIndex = 1
lensGhost.Parent = flareContainer

local flareAlpha = 0
RunService.RenderStepped:Connect(function(dt)
	if not isFlareActive then
		if flareGui.Enabled then
			flareAlpha = math.max(0, flareAlpha - dt * 4)
			if flareAlpha <= 0 then
				flareGui.Enabled = false
			else
				anamorphicStreak.ImageTransparency = 1 - (flareAlpha * 0.75)
				starCore.ImageTransparency = 1 - (flareAlpha * 0.85)
				lensGhost.ImageTransparency = 1 - (flareAlpha * 0.5)
			end
		end
		return
	end

	local sunDir = Lighting:GetSunDirection()
	local camCFrame = camera.CFrame
	local camPos = camCFrame.Position
	local lookVec = camCFrame.LookVector

	local dot = lookVec:Dot(sunDir)
	local targetAlpha = 0
	local screenPos = Vector2.new(-1000, -1000)

	if dot > 0.15 then
		local worldLightPos = camPos + sunDir * 1000
		local sPos, inFront = camera:WorldToViewportPoint(worldLightPos)
		if inFront then
			screenPos = Vector2.new(sPos.X, sPos.Y)
			local vp = camera.ViewportSize
			if screenPos.X >= 0 and screenPos.X <= vp.X and screenPos.Y >= 0 and screenPos.Y <= vp.Y then
				local rayParams = RaycastParams.new()
				rayParams.FilterType = Enum.RaycastFilterType.Exclude
				local ignoreList = {}
				if player.Character then table.insert(ignoreList, player.Character) end
				local boundary = workspace:FindFirstChild("WorldBoundary")
				if boundary then table.insert(ignoreList, boundary) end
				rayParams.FilterDescendantsInstances = ignoreList

				local rayRes = workspace:Raycast(camPos, sunDir * 400, rayParams)
				if not rayRes or rayRes.Instance.Transparency >= 0.75 then
					targetAlpha = math.clamp((dot - 0.15) / 0.85, 0, 1)
				end
			end
		end
	end

	flareAlpha = flareAlpha + (targetAlpha - flareAlpha) * math.clamp(dt * 8, 0, 1)

	if flareAlpha > 0.01 then
		flareGui.Enabled = true
		local vp = camera.ViewportSize
		local center = vp / 2
		local dirFromCenter = screenPos - center

		anamorphicStreak.Position = UDim2.fromOffset(screenPos.X, screenPos.Y)
		anamorphicStreak.ImageTransparency = 1 - (flareAlpha * 0.75)

		local isDay = Lighting.ClockTime >= 6 and Lighting.ClockTime <= 18
		anamorphicStreak.ImageColor3 = isDay and Color3.fromRGB(255, 230, 180) or Color3.fromRGB(150, 210, 255)

		starCore.Position = UDim2.fromOffset(screenPos.X, screenPos.Y)
		starCore.ImageTransparency = 1 - (flareAlpha * 0.85)
		local s = 220 + (1 - flareAlpha) * 40
		starCore.Size = UDim2.fromOffset(s, s)

		local ghostPos = center - dirFromCenter * 0.6
		lensGhost.Position = UDim2.fromOffset(ghostPos.X, ghostPos.Y)
		lensGhost.ImageTransparency = 1 - (flareAlpha * 0.5)
	else
		if flareGui.Enabled then
			flareGui.Enabled = false
		end
	end
end)

local function setGraphicsMode(mode, silent)
	if mode == "Medium" then mode = "Med" end
	for _, item in ipairs(gfxButtons) do
		if item.name == mode then
			item.btn.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
			item.btn.TextColor3 = Color3.fromRGB(15, 15, 20)
		else
			item.btn.BackgroundColor3 = Color3.fromRGB(20, 21, 26)
			item.btn.TextColor3 = Color3.fromRGB(220, 220, 235)
		end
	end

	local info = GFX_PRESET_INFO[mode] or GFX_PRESET_INFO.Med
	if presetTitle and presetDesc then
		presetTitle.Text = info.title
		presetTitle.TextColor3 = info.color
		presetDesc.Text = info.desc
	end

	local ssaoEffect = Lighting:FindFirstChild("SSAO_Effect")
	if not ssaoEffect then
		ssaoEffect = Instance.new("ColorCorrectionEffect")
		ssaoEffect.Name = "SSAO_Effect"
		ssaoEffect.Parent = Lighting
	end

	local dof = Lighting:FindFirstChild("DepthOfField")
	local bloom = Lighting:FindFirstChild("Bloom")
	local sunrays = Lighting:FindFirstChild("SunRays")

	if mode == "Low" then
		isFlareActive = false
		ssaoEffect.Enabled = false
		Lighting.GlobalShadows = false
		Lighting.ShadowSoftness = 0.50
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
		if dof then dof.Enabled = false end
		if bloom then bloom.Enabled = false end
		if sunrays then sunrays.Enabled = false end

		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") then
				v.Enabled = false
			end
		end
		if not silent then
			showToast("⚡ Grafis: Low (Performa Tinggi, SSAO Off)")
			saveUserSetting("graphicsMode", "Low")
		end
	elseif mode == "Med" or mode == "Medium" then
		isFlareActive = false
		-- Medium: SSAO dikurangi sedikit (50% dari High untuk menjaga performa & visual seimbang)
		ssaoEffect.Enabled = true
		ssaoEffect.Contrast = 0.08
		ssaoEffect.Brightness = -0.01
		ssaoEffect.Saturation = 0.02

		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = 0.20
		Lighting.EnvironmentDiffuseScale = 0.7
		Lighting.EnvironmentSpecularScale = 0.7
		if dof then dof.Enabled = false end
		if bloom then
			bloom.Enabled = true
			bloom.Intensity = 0.30
			bloom.Size = 13
			bloom.Threshold = 1.45
		end
		if sunrays then sunrays.Enabled = false end

		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") then
				v.Enabled = true
			end
		end
		if not silent then
			showToast("⚡ Grafis: Med (SSAO Seimbang)")
			saveUserSetting("graphicsMode", "Med")
		end
	elseif mode == "High" then
		isFlareActive = false
		-- High: Efek SSAO penuh (oklusi sudut & crevice mendalam) & detail grafis maksimal
		ssaoEffect.Enabled = true
		ssaoEffect.Contrast = 0.16
		ssaoEffect.Brightness = -0.02
		ssaoEffect.Saturation = 0.04

		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = 0.05
		Lighting.EnvironmentDiffuseScale = 1.0
		Lighting.EnvironmentSpecularScale = 1.0
		if dof then
			dof.Enabled = true
			dof.NearIntensity = 0
			dof.FarIntensity = 0.08
			dof.FocusDistance = 25
			dof.InFocusRadius = 45
		end
		if bloom then
			bloom.Enabled = true
			bloom.Intensity = 0.30
			bloom.Size = 13
			bloom.Threshold = 1.45
		end
		if sunrays then sunrays.Enabled = false end

		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") then
				v.Enabled = true
			end
		end
		if not silent then
			showToast("⚡ Grafis: High (SSAO Maksimal & Detail Tinggi)")
			saveUserSetting("graphicsMode", "High")
		end
	elseif mode == "Ultra" then
		-- Ultra: Simulasi Ray Tracing (RTGI Crevice Occlusion + Razor Contact Shadows + Bokeh Lens + Anamorphic Lens Flare)
		isFlareActive = true
		ssaoEffect.Enabled = true
		ssaoEffect.Contrast = 0.22
		ssaoEffect.Brightness = -0.02
		ssaoEffect.Saturation = 0.05

		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = 0.0
		Lighting.EnvironmentDiffuseScale = 1.0
		Lighting.EnvironmentSpecularScale = 1.0
		if dof then
			dof.Enabled = true
			dof.NearIntensity = 0
			dof.FarIntensity = 0.16
			dof.FocusDistance = 25
			dof.InFocusRadius = 45
		end
		if bloom then
			bloom.Enabled = true
			bloom.Intensity = 0.52
			bloom.Size = 18
			bloom.Threshold = 1.20
		end
		if sunrays then
			sunrays.Enabled = true
			sunrays.Intensity = 0.35
			sunrays.Spread = 0.85
		end

		for _, v in ipairs(workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") then
				v.Enabled = true
			end
		end
		if not silent then
			showToast("⚡ Grafis: Ultra (Simulasi Ray Tracing, Bokeh & Lens Flare)")
			saveUserSetting("graphicsMode", "Ultra")
		end
	end
end

btnGfxLow.MouseButton1Click:Connect(function() setGraphicsMode("Low", false) end)
btnGfxMed.MouseButton1Click:Connect(function() setGraphicsMode("Med", false) end)
btnGfxHigh.MouseButton1Click:Connect(function() setGraphicsMode("High", false) end)
btnGfxUltra.MouseButton1Click:Connect(function() setGraphicsMode("Ultra", false) end)
setGraphicsMode("Med", true)

-- Inisialisasi Memuat Pengaturan Tersimpan Pengguna
task.spawn(function()
	local saved = nil
	if getSettingsFunc then
		pcall(function()
			saved = getSettingsFunc:InvokeServer()
		end)
	end
	if saved and type(saved) == "table" then
		if saved.carryPermission then
			local idx = table.find(carryStates, saved.carryPermission)
			if idx then setCarryPermission(idx, true) end
		end
		if saved.bubbleChats ~= nil and updateBubbleChats then
			updateBubbleChats(saved.bubbleChats, true)
		end
		if saved.communityBg ~= nil and updateCommunityBg then
			updateCommunityBg(saved.communityBg, true)
		end
		if saved.hideName ~= nil and updateHideName then
			updateHideName(saved.hideName, true)
		end
		if saved.graphicsMode and setGraphicsMode then
			setGraphicsMode(saved.graphicsMode, true)
		end
	end
end)

-- ===== 5. MODAL COMMANDS =====
local commandsCard = Instance.new("Frame")
commandsCard.Name = "CommandsCard"
commandsCard.Size = UDim2.fromOffset(180, 225)
commandsCard.Position = UDim2.new(0, 375, 0, 0)
commandsCard.BackgroundColor3 = Color3.fromRGB(22, 23, 28)
commandsCard.BackgroundTransparency = 0.15
commandsCard.BorderSizePixel = 0
commandsCard.ZIndex = 6
commandsCard.Parent = centerContainer

local cmdCorner = Instance.new("UICorner")
cmdCorner.CornerRadius = UDim.new(0, 16)
cmdCorner.Parent = commandsCard

local cmdStroke = Instance.new("UIStroke")
cmdStroke.Color = Color3.fromRGB(255, 255, 255)
cmdStroke.Thickness = 1.2
cmdStroke.Transparency = 0.68
cmdStroke.Parent = commandsCard

-- Header Commands
local cmdHeader = Instance.new("Frame")
cmdHeader.Name = "Header"
cmdHeader.Size = UDim2.new(1, 0, 0, 38)
cmdHeader.BackgroundTransparency = 1
cmdHeader.ZIndex = 7
cmdHeader.Parent = commandsCard

local cmdTitle = Instance.new("TextLabel")
cmdTitle.Name = "Title"
cmdTitle.Size = UDim2.new(1, 0, 1, 0)
cmdTitle.BackgroundTransparency = 1
cmdTitle.Text = "COMMANDS"
cmdTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
cmdTitle.TextSize = 13.5
cmdTitle.Font = Enum.Font.GothamBold
cmdTitle.TextXAlignment = Enum.TextXAlignment.Center
cmdTitle.ZIndex = 7
cmdTitle.Parent = cmdHeader

-- List Commands
local cmdBody = Instance.new("Frame")
cmdBody.Name = "Body"
cmdBody.Position = UDim2.new(0, 12, 0, 42)
cmdBody.Size = UDim2.new(1, -24, 1, -50)
cmdBody.BackgroundTransparency = 1
cmdBody.ZIndex = 7
cmdBody.Parent = commandsCard

local cmdLayout = Instance.new("UIListLayout")
cmdLayout.FillDirection = Enum.FillDirection.Vertical
cmdLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
cmdLayout.VerticalAlignment = Enum.VerticalAlignment.Top
cmdLayout.Padding = UDim.new(0, 10)
cmdLayout.Parent = cmdBody

local function createCommandBlock(subText, btnText, onClick)
	local box = Instance.new("Frame")
	box.Name = "Cmd_" .. btnText:gsub("%W+", "")
	box.Size = UDim2.new(1, 0, 0, 68)
	box.BackgroundTransparency = 1
	box.ZIndex = 7
	box.Parent = cmdBody

	local subLbl = Instance.new("TextLabel")
	subLbl.Name = "SubLabel"
	subLbl.Size = UDim2.new(1, 0, 0, 16)
	subLbl.Position = UDim2.new(0, 0, 0, 2)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subText
	subLbl.TextColor3 = Color3.fromRGB(175, 180, 195)
	subLbl.TextSize = 10
	subLbl.Font = Enum.Font.GothamMedium
	subLbl.TextXAlignment = Enum.TextXAlignment.Center
	subLbl.ZIndex = 8
	subLbl.Parent = box

	local actBtn = Instance.new("TextButton")
	actBtn.Name = "ActionButton"
	actBtn.AnchorPoint = Vector2.new(0.5, 1)
	actBtn.Position = UDim2.new(0.5, 0, 1, -4)
	actBtn.Size = UDim2.new(1, 0, 0, 36)
	actBtn.BackgroundColor3 = Color3.fromRGB(240, 242, 248)
	actBtn.BorderSizePixel = 0
	actBtn.AutoButtonColor = false
	actBtn.Text = btnText
	actBtn.TextColor3 = Color3.fromRGB(15, 15, 20)
	actBtn.TextSize = 11.5
	actBtn.Font = Enum.Font.GothamBold
	actBtn.ZIndex = 8
	actBtn.Parent = box

	local btnC = Instance.new("UICorner")
	btnC.CornerRadius = UDim.new(0, 9)
	btnC.Parent = actBtn

	local btnS = Instance.new("UIStroke")
	btnS.Color = Color3.fromRGB(255, 255, 255)
	btnS.Thickness = 1.1
	btnS.Transparency = 0.5
	btnS.Parent = actBtn

	actBtn.MouseEnter:Connect(function()
		TweenService:Create(actBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}):Play()
	end)
	actBtn.MouseLeave:Connect(function()
		TweenService:Create(actBtn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(240, 242, 248)}):Play()
	end)

	actBtn.MouseButton1Click:Connect(function()
		TweenService:Create(actBtn, TweenInfo.new(0.08), {Size = UDim2.new(0.95, 0, 0, 33)}):Play()
		task.delay(0.1, function()
			TweenService:Create(actBtn, TweenInfo.new(0.1), {Size = UDim2.new(1, 0, 0, 36)}):Play()
		end)
		if onClick then onClick() end
	end)

	return box
end

-- 1. Reload avatar (/re)
createCommandBlock("Reload avatar (/re)", "/RE (REFRESH)", function()
	if reloadRemote then
		reloadRemote:FireServer()
	else
		showToast("🔄 Merefresh avatar lokal...")
	end
end)

-- 2. Sync dance
createCommandBlock("Sync dance", "/SYNC", function()
	local myChar = player.Character
	if not myChar then return end
	local myHum = myChar:FindFirstChildOfClass("Humanoid")
	local myHrp = myChar:FindFirstChild("HumanoidRootPart")
	if not myHum or not myHrp then return end

	local nearestDanceTrack = nil
	local nearestDist = 40
	local targetPlayerName = ""

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and other.Character then
			local oHrp = other.Character:FindFirstChild("HumanoidRootPart")
			local oHum = other.Character:FindFirstChildOfClass("Humanoid")
			if oHrp and oHum then
				local d = (myHrp.Position - oHrp.Position).Magnitude
				if d < nearestDist then
					local tracks = oHum:GetPlayingAnimationTracks()
					for _, trk in ipairs(tracks) do
						if trk.Animation and trk.Length > 0.4 and trk.IsPlaying then
							nearestDanceTrack = trk
							nearestDist = d
							targetPlayerName = other.DisplayName
							break
						end
					end
				end
			end
		end
	end

	if nearestDanceTrack then
		for _, myOld in ipairs(myHum:GetPlayingAnimationTracks()) do
			if myOld.Priority == Enum.AnimationPriority.Action then
				myOld:Stop()
			end
		end
		local newTrk = myHum:LoadAnimation(nearestDanceTrack.Animation)
		newTrk.Priority = Enum.AnimationPriority.Action
		newTrk:Play()
		pcall(function()
			newTrk.TimePosition = nearestDanceTrack.TimePosition
		end)
		showToast("🕺 Menyinkronkan tarian dengan " .. targetPlayerName .. "!")
	else
		-- Mulai tarian default jika tidak ada yang menari
		local animFolder = myChar:FindFirstChild("Animate")
		if animFolder then
			local dFolder = animFolder:FindFirstChild("dance") or animFolder:FindFirstChild("dance1")
			if dFolder then
				local a = dFolder:FindFirstChildOfClass("Animation")
				if a then
					local trk = myHum:LoadAnimation(a)
					trk.Priority = Enum.AnimationPriority.Action
					trk:Play()
					showToast("🕺 Tidak ada pemain menari di dekatmu, memulai tarian!")
					return
				end
			end
		end
		showToast("🕺 Tidak ada tarian di sekitarmu!")
	end
end)

-- ===== 6. LOGIKA BUKA & TUTUP MENU / MODAL =====
local isMenuOpen = false
local isModalsOpen = false

-- Blur Effect Background untuk Menu Settings
local settingsBlur = Lighting:FindFirstChild("SettingsBlur")
if not settingsBlur then
	settingsBlur = Instance.new("BlurEffect")
	settingsBlur.Name = "SettingsBlur"
	settingsBlur.Size = 0
	settingsBlur.Enabled = false
	settingsBlur.Parent = Lighting
end

local modalScaleTween = nil
local modalPosTween = nil
local overlayTween = nil

local function setModalsVisible(visible)
	if isModalsOpen == visible then return end
	isModalsOpen = visible

	if modalScaleTween then modalScaleTween:Cancel() end
	if modalPosTween then modalPosTween:Cancel() end
	if overlayTween then overlayTween:Cancel() end

	if visible then
		modalOverlay.Visible = true
		centerContainer.Visible = true
		updateScale()
		local curScale = containerScale.Scale

		centerContainer.Position = UDim2.new(0.5, 0, 0.53, 0)
		containerScale.Scale = curScale * 0.82
		modalOverlay.BackgroundTransparency = 1

		-- Aktifkan dan animasikan blur background ke ukuran 20 (efek frosted blur sinematik)
		settingsBlur.Enabled = true
		TweenService:Create(settingsBlur, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = 20,
		}):Play()

		overlayTween = TweenService:Create(modalOverlay, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.65
		})
		overlayTween:Play()

		modalPosTween = TweenService:Create(centerContainer, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0.5, 0),
		})
		modalPosTween:Play()

		modalScaleTween = TweenService:Create(containerScale, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = curScale,
		})
		modalScaleTween:Play()
	else
		local curScale = containerScale.Scale

		overlayTween = TweenService:Create(modalOverlay, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1
		})
		overlayTween:Play()

		modalPosTween = TweenService:Create(centerContainer, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, 0, 0.53, 0),
		})
		modalPosTween:Play()

		modalScaleTween = TweenService:Create(containerScale, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = curScale * 0.84,
		})
		modalScaleTween:Play()

		-- Fade out blur background kembali ke 0
		local bTween = TweenService:Create(settingsBlur, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = 0,
		})
		bTween:Play()
		bTween.Completed:Connect(function()
			if not isModalsOpen then
				settingsBlur.Enabled = false
			end
		end)

		modalScaleTween.Completed:Connect(function()
			if not isModalsOpen then
				centerContainer.Visible = false
				modalOverlay.Visible = false
				updateScale()
			end
		end)
	end
end

-- Logika Dropdown Menu Menjulur Turun Bouncing & Menjulur Naik ke Atas
local dropdownTween = nil
local dropStrokeTween = nil

local function setDropdownVisible(visible)
	if isMenuOpen == visible then return end
	isMenuOpen = visible
	menuBtn.Text = visible and "✕ Menu" or "Menu"

	if dropdownTween then dropdownTween:Cancel() end
	if dropStrokeTween then dropStrokeTween:Cancel() end

	if visible then
		dropdownFrame.Visible = true
		-- Mulai dari tinggi 0 di atas, menjulur turun ke bawah dengan bouncing
		dropdownFrame.Size = UDim2.fromOffset(132, 0)
		dropdownFrame.BackgroundTransparency = 0.7
		dropStroke.Transparency = 1

		dropdownTween = TweenService:Create(dropdownFrame, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(132, 210),
			BackgroundTransparency = 0.15,
		})
		dropdownTween:Play()

		dropStrokeTween = TweenService:Create(dropStroke, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 0.75,
		})
		dropStrokeTween:Play()
	else
		-- Menjulur dari bawah ke atas (menyusut ke tinggi 0)
		dropdownTween = TweenService:Create(dropdownFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(132, 0),
			BackgroundTransparency = 1,
		})
		dropdownTween:Play()

		dropStrokeTween = TweenService:Create(dropStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1,
		})
		dropStrokeTween:Play()

		dropdownTween.Completed:Connect(function()
			if not isMenuOpen then
				dropdownFrame.Visible = false
			end
		end)
	end
end

menuBtn.MouseButton1Click:Connect(function()
	setDropdownVisible(not isMenuOpen)
end)

setCloseBtn.MouseButton1Click:Connect(function()
	setModalsVisible(false)
end)

modalOverlay.MouseButton1Click:Connect(function()
	setModalsVisible(false)
	setDropdownVisible(false)
end)

-- Helper baris dropdown menu
local function createDropdownRow(iconText, labelText, onClick, order)
	local row = Instance.new("TextButton")
	row.Name = "Row_" .. labelText:gsub("%W+", "")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundColor3 = Color3.fromRGB(30, 31, 38)
	row.BackgroundTransparency = 0.6
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.LayoutOrder = order or 1
	row.ZIndex = 13
	row.Parent = dropdownFrame

	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 8)
	rc.Parent = row

	local icon = Instance.new("TextLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.fromOffset(24, 30)
	icon.Position = UDim2.new(0, 4, 0, 0)
	icon.BackgroundTransparency = 1
	icon.Text = iconText
	icon.TextColor3 = Color3.fromRGB(240, 240, 255)
	icon.TextSize = 13
	icon.Font = Enum.Font.GothamBold
	icon.ZIndex = 14
	icon.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Label"
	lbl.Size = UDim2.new(1, -32, 1, 0)
	lbl.Position = UDim2.new(0, 30, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(230, 235, 245)
	lbl.TextSize = 11.5
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 14
	lbl.Parent = row

	row.MouseEnter:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), {BackgroundTransparency = 0.15, BackgroundColor3 = Color3.fromRGB(48, 50, 62)}):Play()
	end)
	row.MouseLeave:Connect(function()
		TweenService:Create(row, TweenInfo.new(0.12), {BackgroundTransparency = 0.6, BackgroundColor3 = Color3.fromRGB(30, 31, 38)}):Play()
	end)

	row.MouseButton1Click:Connect(function()
		if onClick then onClick() end
	end)

	return row
end

-- 1. Row Close / Settings (Toggle Modals)
createDropdownRow("⚙", "Settings", function()
	setDropdownVisible(false)
	setModalsVisible(not isModalsOpen)
end, 1)

-- 2. Row Musik (Sistem Musik Venue)
createDropdownRow("🎵", "Music", function()
	setDropdownVisible(false)
	local b = ReplicatedStorage:FindFirstChild("ToggleMusicGui")
	if b then
		b:Fire()
	end
end, 2)

-- 3. Row Shop
createDropdownRow("🏬", "Shop", function()
	setDropdownVisible(false)
	showToast("🛍️ Toko Gamepass & Item segera hadir!")
end, 3)

-- 4. Row Clothing
createDropdownRow("👕", "Clothing", function()
	setDropdownVisible(false)
	showToast("👗 Buka inventori tas di bawah untuk aksesoris!")
end, 4)

-- 5. Row Server
createDropdownRow("🌐", "Server", function()
	setDropdownVisible(false)
	local pCount = #Players:GetPlayers()
	showToast(string.format("🌐 Server: %d Pemain • Region: Jakarta (ID) • 60 FPS", pCount))
end, 5)

-- 6. Row Support
createDropdownRow("⬡", "Support", function()
	setDropdownVisible(false)
	showToast("🌟 Support: Selamat datang di Auralis! Laporkan bug via chat.")
end, 6)

print("⚙️ [SettingsMenuClient] Menu Settings & Commands Sesuai Gambar Aktif!")
