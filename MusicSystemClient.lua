--!strict
-- MusicSystemClient: GUI Sistem Musik Venue Auralis (NEKODJ-Style Modern UI)
-- Menampilkan Vinyl Turntable dengan Radial Spectrum Visualizer, Up Next Queue, Playlist Browser, & DJ Admin Panel.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Remote Events & Functions
local musicRemote = ReplicatedStorage:WaitForChild("MusicSystemRemote", 15) :: RemoteEvent?
local musicFunc = ReplicatedStorage:WaitForChild("MusicSystemFunc", 15) :: RemoteFunction?

-- BindableEvent untuk sinkronisasi dengan Menu Dropdown (SettingsMenuClient)
local toggleMusicBindable = ReplicatedStorage:FindFirstChild("ToggleMusicGui") :: BindableEvent?
if not toggleMusicBindable then
	local b = Instance.new("BindableEvent")
	b.Name = "ToggleMusicGui"
	b.Parent = ReplicatedStorage
	toggleMusicBindable = b
end

-- Sound Group & Global Venue Sound Reference
local musicSoundGroup = SoundService:WaitForChild("MusicSoundGroup", 10) :: SoundGroup?
local venueSound = SoundService:WaitForChild("GlobalVenueMusic", 10) :: Sound?

-- State Lokal
local activePlaylist = {}
local currentTrack = {
	title = "Memuat musik...",
	artist = "Auralis DJ",
	genre = "Dugem / EDM",
	duration = 180,
	soundId = ""
}
local isPlaying = false
local isAdmin = false
local currentTab = "HOME" -- "HOME", "BROWSE"
local localVolumePercent = 100 -- 0 - 100%

-- Format Waktu Detik ke MM:SS
local function formatTime(seconds: number?): string
	if not seconds or seconds ~= seconds or seconds <= 0 then
		return "0:00"
	end
	local m = math.floor(seconds / 60)
	local s = math.floor(seconds % 60)
	return string.format("%d:%02d", m, s)
end

-- Hapus GUI lama jika ada
local oldGui = playerGui:FindFirstChild("MusicSystemGui")
if oldGui then
	oldGui:Destroy()
end

-- Buat ScreenGui Utama
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MusicSystemGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 16
screenGui.Parent = playerGui

-- Modal Backdrop Semi-Transparan
local backdrop = Instance.new("TextButton")
backdrop.Name = "Backdrop"
backdrop.Size = UDim2.new(1, 0, 1, 0)
backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
backdrop.BackgroundTransparency = 1
backdrop.Text = ""
backdrop.AutoButtonColor = false
backdrop.Visible = false
backdrop.Parent = screenGui

-- Main Container Window (Ukuran 710 x 450 px)
local modal = Instance.new("Frame")
modal.Name = "MainModal"
modal.AnchorPoint = Vector2.new(0.5, 0.5)
modal.Position = UDim2.new(0.5, 0, 0.5, 0)
modal.Size = UDim2.new(0, 710, 0, 450)
modal.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
modal.BackgroundTransparency = 0
modal.BorderSizePixel = 0
modal.ClipsDescendants = true
modal.Visible = false
modal.Parent = screenGui

local modalScale = Instance.new("UIScale")
modalScale.Name = "ModalScale"
modalScale.Scale = 1
modalScale.Parent = modal

local modalCorner = Instance.new("UICorner")
modalCorner.CornerRadius = UDim.new(0, 16)
modalCorner.Parent = modal

local modalStroke = Instance.new("UIStroke")
modalStroke.Thickness = 1.4
modalStroke.Color = Color3.fromRGB(38, 46, 68)
modalStroke.Transparency = 0.3
modalStroke.Parent = modal

--------------------------------------------------------------------------------
-- TOP BAR (HEADER)
--------------------------------------------------------------------------------
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 46)
topBar.BackgroundTransparency = 1
topBar.Parent = modal

-- Judul Pojok Kiri Atas: AURALIS (Permintaan Khusus User)
local logoLabel = Instance.new("TextLabel")
logoLabel.Name = "LogoLabel"
logoLabel.Position = UDim2.new(0, 24, 0, 12)
logoLabel.Size = UDim2.new(0, 200, 0, 24)
logoLabel.Font = Enum.Font.GothamBold
logoLabel.Text = "AURALIS"
logoLabel.TextColor3 = Color3.fromRGB(245, 250, 255)
logoLabel.TextSize = 17
logoLabel.TextXAlignment = Enum.TextXAlignment.Left
logoLabel.BackgroundTransparency = 1
logoLabel.Parent = topBar

-- Action Buttons Pojok Kanan Atas: Refresh & Close
local headerActions = Instance.new("Frame")
headerActions.Name = "HeaderActions"
headerActions.AnchorPoint = Vector2.new(1, 0.5)
headerActions.Position = UDim2.new(1, -18, 0.5, 0)
headerActions.Size = UDim2.new(0, 72, 0, 30)
headerActions.BackgroundTransparency = 1
headerActions.Parent = topBar

local refreshBtn = Instance.new("TextButton")
refreshBtn.Name = "RefreshBtn"
refreshBtn.Position = UDim2.new(0, 0, 0, 0)
refreshBtn.Size = UDim2.new(0, 30, 0, 30)
refreshBtn.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
refreshBtn.Text = "🔄"
refreshBtn.TextColor3 = Color3.fromRGB(170, 190, 220)
refreshBtn.TextSize = 13
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.AutoButtonColor = false
refreshBtn.Parent = headerActions

local rfCorner = Instance.new("UICorner")
rfCorner.CornerRadius = UDim.new(1, 0)
rfCorner.Parent = refreshBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Position = UDim2.new(0, 38, 0, 0)
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(180, 200, 230)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.AutoButtonColor = false
closeBtn.Parent = headerActions

local clCorner = Instance.new("UICorner")
clCorner.CornerRadius = UDim.new(1, 0)
clCorner.Parent = closeBtn

--------------------------------------------------------------------------------
-- MAIN CONTENT CONTAINER
--------------------------------------------------------------------------------
local contentArea = Instance.new("Frame")
contentArea.Name = "ContentArea"
contentArea.Position = UDim2.new(0, 24, 0, 48)
contentArea.Size = UDim2.new(1, -48, 1, -100)
contentArea.BackgroundTransparency = 1
contentArea.Parent = modal

--------------------------------------------------------------------------------
-- TAB 1: HOME VIEW (TURNTABLE PLAYER + UP NEXT QUEUE)
--------------------------------------------------------------------------------
local homeView = Instance.new("Frame")
homeView.Name = "HomeView"
homeView.Size = UDim2.new(1, 0, 1, 0)
homeView.BackgroundTransparency = 1
homeView.Visible = true
homeView.Parent = contentArea

-- LEFT COLUMN: TURNTABLE & PLAYER (Lebar 310 px)
local leftCol = Instance.new("Frame")
leftCol.Name = "LeftColumn"
leftCol.Size = UDim2.new(0, 310, 1, 0)
leftCol.BackgroundTransparency = 1
leftCol.Parent = homeView

-- Turntable & Radial Visualizer Frame
local visualizerCenter = Instance.new("Frame")
visualizerCenter.Name = "VisualizerCenter"
visualizerCenter.Position = UDim2.new(0.5, 0, 0, 95)
visualizerCenter.Size = UDim2.new(0, 190, 0, 190)
visualizerCenter.AnchorPoint = Vector2.new(0.5, 0.5)
visualizerCenter.BackgroundTransparency = 1
visualizerCenter.Parent = leftCol

-- Radial Equalizer Bars (44 bars melingkar 360 derajat mengelilingi piringan vinyl)
local RADIAL_BAR_COUNT = 44
local radialBars = {}
local innerRadius = 54
local barBaseHeight = 6

for i = 1, RADIAL_BAR_COUNT do
	local angle = (i / RADIAL_BAR_COUNT) * 2 * math.pi
	local nx = math.cos(angle)
	local ny = math.sin(angle)

	local bar = Instance.new("Frame")
	bar.Name = "RadBar_" .. i
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, nx * innerRadius, 0.5, ny * innerRadius)
	bar.Size = UDim2.fromOffset(2.2, barBaseHeight)
	bar.Rotation = math.deg(angle) + 90
	bar.BackgroundColor3 = Color3.fromRGB(150, 180, 215)
	bar.BorderSizePixel = 0
	bar.Parent = visualizerCenter

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(1, 0)
	bCorner.Parent = bar

	table.insert(radialBars, {
		frame = bar,
		angle = angle,
		phase = (i / RADIAL_BAR_COUNT) * math.pi * 2,
	})
end

-- Vinyl Progress Ring (Glowing Cyan Arc)
local vinylOuterRing = Instance.new("Frame")
vinylOuterRing.Name = "VinylOuterRing"
vinylOuterRing.AnchorPoint = Vector2.new(0.5, 0.5)
vinylOuterRing.Position = UDim2.new(0.5, 0, 0.5, 0)
vinylOuterRing.Size = UDim2.new(0, 102, 0, 102)
vinylOuterRing.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
vinylOuterRing.BorderSizePixel = 0
vinylOuterRing.Parent = visualizerCenter

local vorCorner = Instance.new("UICorner")
vorCorner.CornerRadius = UDim.new(1, 0)
vorCorner.Parent = vinylOuterRing

local vorStroke = Instance.new("UIStroke")
vorStroke.Thickness = 2.2
vorStroke.Color = Color3.fromRGB(0, 210, 255)
vorStroke.Transparency = 0.2
vorStroke.Parent = vinylOuterRing

-- Turntable Disc Body (Black Vinyl Grooves)
local vinylDisc = Instance.new("Frame")
vinylDisc.Name = "VinylDisc"
vinylDisc.AnchorPoint = Vector2.new(0.5, 0.5)
vinylDisc.Position = UDim2.new(0.5, 0, 0.5, 0)
vinylDisc.Size = UDim2.new(0, 96, 0, 96)
vinylDisc.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
vinylDisc.BorderSizePixel = 0
vinylDisc.Parent = visualizerCenter

local vdCorner = Instance.new("UICorner")
vdCorner.CornerRadius = UDim.new(1, 0)
vdCorner.Parent = vinylDisc

-- Concentric Grooves
local grooveRing1 = Instance.new("Frame")
grooveRing1.AnchorPoint = Vector2.new(0.5, 0.5)
grooveRing1.Position = UDim2.new(0.5, 0, 0.5, 0)
grooveRing1.Size = UDim2.new(0, 78, 0, 78)
grooveRing1.BackgroundTransparency = 1
grooveRing1.BorderSizePixel = 0
grooveRing1.Parent = vinylDisc

local gr1Stroke = Instance.new("UIStroke")
gr1Stroke.Thickness = 1
gr1Stroke.Color = Color3.fromRGB(34, 40, 56)
gr1Stroke.Parent = grooveRing1

local gr1Corner = Instance.new("UICorner")
gr1Corner.CornerRadius = UDim.new(1, 0)
gr1Corner.Parent = grooveRing1

-- Vinyl Center Label (AURALIS DJ Core)
local vinylCenterLabel = Instance.new("Frame")
vinylCenterLabel.Name = "VinylCenterLabel"
vinylCenterLabel.AnchorPoint = Vector2.new(0.5, 0.5)
vinylCenterLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
vinylCenterLabel.Size = UDim2.new(0, 42, 0, 42)
vinylCenterLabel.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
vinylCenterLabel.BorderSizePixel = 0
vinylCenterLabel.Parent = vinylDisc

local vclCorner = Instance.new("UICorner")
vclCorner.CornerRadius = UDim.new(1, 0)
vclCorner.Parent = vinylCenterLabel

local vclStroke = Instance.new("UIStroke")
vclStroke.Thickness = 1
vclStroke.Color = Color3.fromRGB(0, 210, 255)
vclStroke.Transparency = 0.5
vclStroke.Parent = vinylCenterLabel

local labelIcon = Instance.new("TextLabel")
labelIcon.Name = "LabelIcon"
labelIcon.Size = UDim2.new(1, 0, 1, 0)
labelIcon.BackgroundTransparency = 1
labelIcon.Font = Enum.Font.GothamBold
labelIcon.Text = "🎧"
labelIcon.TextSize = 16
labelIcon.TextColor3 = Color3.fromRGB(200, 230, 255)
labelIcon.Parent = vinylCenterLabel

-- Live Time Counter: "4:05 / 5:03"
local timeDisplay = Instance.new("TextLabel")
timeDisplay.Name = "TimeDisplay"
timeDisplay.Position = UDim2.new(0, 0, 0, 192)
timeDisplay.Size = UDim2.new(1, 0, 0, 16)
timeDisplay.Font = Enum.Font.GothamMedium
timeDisplay.Text = "0:00 / 0:00"
timeDisplay.TextColor3 = Color3.fromRGB(130, 145, 175)
timeDisplay.TextSize = 12
timeDisplay.TextXAlignment = Enum.TextXAlignment.Center
timeDisplay.BackgroundTransparency = 1
timeDisplay.Parent = leftCol

-- Song Title & Artist Info
local trackTitle = Instance.new("TextLabel")
trackTitle.Name = "TrackTitle"
trackTitle.Position = UDim2.new(0, 8, 0, 212)
trackTitle.Size = UDim2.new(1, -16, 0, 22)
trackTitle.Font = Enum.Font.GothamBold
trackTitle.Text = "Memuat musik..."
trackTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
trackTitle.TextSize = 15
trackTitle.TextXAlignment = Enum.TextXAlignment.Center
trackTitle.TextTruncate = Enum.TextTruncate.AtEnd
trackTitle.BackgroundTransparency = 1
trackTitle.Parent = leftCol

local trackSub = Instance.new("TextLabel")
trackSub.Name = "TrackSub"
trackSub.Position = UDim2.new(0, 8, 0, 234)
trackSub.Size = UDim2.new(1, -16, 0, 16)
trackSub.Font = Enum.Font.Gotham
trackSub.Text = "DJ Remix • by Auralis"
trackSub.TextColor3 = Color3.fromRGB(120, 140, 170)
trackSub.TextSize = 11
trackSub.TextXAlignment = Enum.TextXAlignment.Center
trackSub.TextTruncate = Enum.TextTruncate.AtEnd
trackSub.BackgroundTransparency = 1
trackSub.Parent = leftCol

-- Playback Controls (Loop, Circular Play/Pause, Next)
local controlsRow = Instance.new("Frame")
controlsRow.Name = "ControlsRow"
controlsRow.Position = UDim2.new(0.5, 0, 0, 256)
controlsRow.Size = UDim2.new(0, 160, 0, 42)
controlsRow.AnchorPoint = Vector2.new(0.5, 0)
controlsRow.BackgroundTransparency = 1
controlsRow.Parent = leftCol

-- Rewind / Previous Track Button (Ganti Tombol Loop yang Useless)
local prevBtn = Instance.new("TextButton")
prevBtn.Name = "PrevBtn"
prevBtn.AnchorPoint = Vector2.new(0, 0.5)
prevBtn.Position = UDim2.new(0, 6, 0.5, 0)
prevBtn.Size = UDim2.new(0, 32, 0, 32)
prevBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
prevBtn.Text = "◀◀"
prevBtn.TextColor3 = Color3.fromRGB(180, 200, 230)
prevBtn.TextSize = 11
prevBtn.Font = Enum.Font.GothamBold
prevBtn.AutoButtonColor = false
prevBtn.Parent = controlsRow

local pbCorner = Instance.new("UICorner")
pbCorner.CornerRadius = UDim.new(1, 0)
pbCorner.Parent = prevBtn

-- Center Main Play/Pause Button (Circular Glowing Button)
local playToggleBtn = Instance.new("TextButton")
playToggleBtn.Name = "PlayToggleBtn"
playToggleBtn.AnchorPoint = Vector2.new(0.5, 0.5)
playToggleBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
playToggleBtn.Size = UDim2.new(0, 42, 0, 42)
playToggleBtn.BackgroundColor3 = Color3.fromRGB(245, 250, 255)
playToggleBtn.Text = "⏸"
playToggleBtn.TextColor3 = Color3.fromRGB(12, 14, 20)
playToggleBtn.TextSize = 17
playToggleBtn.Font = Enum.Font.GothamBold
playToggleBtn.AutoButtonColor = false
playToggleBtn.Parent = controlsRow

local ptCorner = Instance.new("UICorner")
ptCorner.CornerRadius = UDim.new(1, 0)
ptCorner.Parent = playToggleBtn

local ptStroke = Instance.new("UIStroke")
ptStroke.Thickness = 2
ptStroke.Color = Color3.fromRGB(0, 210, 255)
ptStroke.Transparency = 0.3
ptStroke.Parent = playToggleBtn

-- Next Track Button
local nextBtn = Instance.new("TextButton")
nextBtn.Name = "NextBtn"
nextBtn.AnchorPoint = Vector2.new(1, 0.5)
nextBtn.Position = UDim2.new(1, -6, 0.5, 0)
nextBtn.Size = UDim2.new(0, 32, 0, 32)
nextBtn.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
nextBtn.Text = "▶▶"
nextBtn.TextColor3 = Color3.fromRGB(180, 200, 230)
nextBtn.TextSize = 11
nextBtn.Font = Enum.Font.GothamBold
nextBtn.AutoButtonColor = false
nextBtn.Parent = controlsRow

local nxCorner = Instance.new("UICorner")
nxCorner.CornerRadius = UDim.new(1, 0)
nxCorner.Parent = nextBtn

-- Volume Slider Row
local volumeContainer = Instance.new("Frame")
volumeContainer.Name = "VolumeContainer"
volumeContainer.Position = UDim2.new(0, 12, 0, 312)
volumeContainer.Size = UDim2.new(1, -24, 0, 24)
volumeContainer.BackgroundTransparency = 1
volumeContainer.Parent = leftCol

local speakerIcon = Instance.new("TextLabel")
speakerIcon.Name = "SpeakerIcon"
speakerIcon.Position = UDim2.new(0, 0, 0, 2)
speakerIcon.Size = UDim2.new(0, 22, 0, 18)
speakerIcon.BackgroundTransparency = 1
speakerIcon.Font = Enum.Font.GothamBold
speakerIcon.Text = "🔊"
speakerIcon.TextSize = 13
speakerIcon.TextColor3 = Color3.fromRGB(140, 160, 190)
speakerIcon.Parent = volumeContainer

-- Slider Bar Track
local sliderTrack = Instance.new("TextButton")
sliderTrack.Name = "SliderTrack"
sliderTrack.Position = UDim2.new(0, 28, 0, 8)
sliderTrack.Size = UDim2.new(1, -74, 0, 6)
sliderTrack.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
sliderTrack.BorderSizePixel = 0
sliderTrack.Text = ""
sliderTrack.AutoButtonColor = false
sliderTrack.Parent = volumeContainer

local stCorner = Instance.new("UICorner")
stCorner.CornerRadius = UDim.new(1, 0)
stCorner.Parent = sliderTrack

local sliderFill = Instance.new("Frame")
sliderFill.Name = "SliderFill"
sliderFill.Size = UDim2.new(1, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(240, 248, 255)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderTrack

local sfCorner = Instance.new("UICorner")
sfCorner.CornerRadius = UDim.new(1, 0)
sfCorner.Parent = sliderFill

local sliderKnob = Instance.new("Frame")
sliderKnob.Name = "SliderKnob"
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(1, 0, 0.5, 0)
sliderKnob.Size = UDim2.new(0, 12, 0, 12)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.BorderSizePixel = 0
sliderKnob.Parent = sliderFill

local skCorner = Instance.new("UICorner")
skCorner.CornerRadius = UDim.new(1, 0)
skCorner.Parent = sliderKnob

local volumeText = Instance.new("TextLabel")
volumeText.Name = "VolumeText"
volumeText.AnchorPoint = Vector2.new(1, 0)
volumeText.Position = UDim2.new(1, 0, 0, 2)
volumeText.Size = UDim2.new(0, 40, 0, 18)
volumeText.BackgroundTransparency = 1
volumeText.Font = Enum.Font.GothamMedium
volumeText.Text = "100%"
volumeText.TextColor3 = Color3.fromRGB(140, 160, 190)
volumeText.TextSize = 11
volumeText.TextXAlignment = Enum.TextXAlignment.Right
volumeText.Parent = volumeContainer

--------------------------------------------------------------------------------
-- RIGHT COLUMN: UP NEXT QUEUE (Lebar ~330 px)
--------------------------------------------------------------------------------
local rightCol = Instance.new("Frame")
rightCol.Name = "RightColumn"
rightCol.Position = UDim2.new(0, 330, 0, 0)
rightCol.Size = UDim2.new(1, -330, 1, 0)
rightCol.BackgroundTransparency = 1
rightCol.Parent = homeView

-- Header Up Next
local unHeader = Instance.new("Frame")
unHeader.Name = "UpNextHeader"
unHeader.Size = UDim2.new(1, 0, 0, 30)
unHeader.BackgroundTransparency = 1
unHeader.Parent = rightCol

local heartIcon = Instance.new("TextLabel")
heartIcon.Name = "HeartIcon"
heartIcon.Position = UDim2.new(0, 4, 0, 4)
heartIcon.Size = UDim2.new(0, 20, 0, 20)
heartIcon.BackgroundTransparency = 1
heartIcon.Font = Enum.Font.GothamBold
heartIcon.Text = "❤️"
heartIcon.TextSize = 14
heartIcon.Parent = unHeader

local upNextTitle = Instance.new("TextLabel")
upNextTitle.Name = "UpNextTitle"
upNextTitle.Position = UDim2.new(0, 28, 0, 5)
upNextTitle.Size = UDim2.new(0, 120, 0, 18)
upNextTitle.Font = Enum.Font.GothamBold
upNextTitle.Text = "UP NEXT"
upNextTitle.TextColor3 = Color3.fromRGB(235, 242, 255)
upNextTitle.TextSize = 12
upNextTitle.TextXAlignment = Enum.TextXAlignment.Left
upNextTitle.BackgroundTransparency = 1
upNextTitle.Parent = unHeader

local queueCountBadge = Instance.new("TextLabel")
queueCountBadge.Name = "QueueCountBadge"
queueCountBadge.AnchorPoint = Vector2.new(1, 0.5)
queueCountBadge.Position = UDim2.new(1, -6, 0.5, 0)
queueCountBadge.Size = UDim2.new(0, 48, 0, 20)
queueCountBadge.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
queueCountBadge.Font = Enum.Font.GothamMedium
queueCountBadge.Text = "0/20"
queueCountBadge.TextColor3 = Color3.fromRGB(140, 160, 195)
queueCountBadge.TextSize = 11
queueCountBadge.Parent = unHeader

local qbCorner = Instance.new("UICorner")
qbCorner.CornerRadius = UDim.new(1, 0)
qbCorner.Parent = queueCountBadge

-- Scrollable Up Next Queue Cards
local queueScroll = Instance.new("ScrollingFrame")
queueScroll.Name = "QueueScroll"
queueScroll.Position = UDim2.new(0, 0, 0, 36)
queueScroll.Size = UDim2.new(1, 0, 1, -42)
queueScroll.BackgroundTransparency = 1
queueScroll.BorderSizePixel = 0
queueScroll.ScrollBarThickness = 3
queueScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 210, 255)
queueScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
queueScroll.Parent = rightCol

local qsLayout = Instance.new("UIListLayout")
qsLayout.Padding = UDim.new(0, 6)
qsLayout.SortOrder = Enum.SortOrder.LayoutOrder
qsLayout.Parent = queueScroll

local qsPadding = Instance.new("UIPadding")
qsPadding.PaddingRight = UDim.new(0, 4)
qsPadding.PaddingBottom = UDim.new(0, 10)
qsPadding.Parent = queueScroll

-- Empty Queue Label (Sesuai Referensi Gambar)
local emptyQueueLabel = Instance.new("TextLabel")
emptyQueueLabel.Name = "EmptyQueueLabel"
emptyQueueLabel.Position = UDim2.new(0.5, 0, 0.5, -20)
emptyQueueLabel.AnchorPoint = Vector2.new(0.5, 0.5)
emptyQueueLabel.Size = UDim2.new(1, -40, 0, 60)
emptyQueueLabel.BackgroundTransparency = 1
emptyQueueLabel.Font = Enum.Font.Gotham
emptyQueueLabel.Text = "Nothing queued\nAdd something from Browse"
emptyQueueLabel.TextColor3 = Color3.fromRGB(100, 115, 140)
emptyQueueLabel.TextSize = 13
emptyQueueLabel.Visible = false
emptyQueueLabel.Parent = rightCol

--------------------------------------------------------------------------------
-- TAB 2: BROWSE VIEW (FULL PLAYLIST LIBRARY)
--------------------------------------------------------------------------------
local browseView = Instance.new("Frame")
browseView.Name = "BrowseView"
browseView.Size = UDim2.new(1, 0, 1, 0)
browseView.BackgroundTransparency = 1
browseView.Visible = false
browseView.Parent = contentArea

-- Search & Filter Bar
local searchBox = Instance.new("TextBox")
searchBox.Name = "SearchBox"
searchBox.Position = UDim2.new(0, 0, 0, 0)
searchBox.Size = UDim2.new(1, 0, 0, 36)
searchBox.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
searchBox.PlaceholderText = "🔍 Cari lagu, artis, atau genre dugem..."
searchBox.PlaceholderColor3 = Color3.fromRGB(100, 115, 145)
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(245, 250, 255)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 13
searchBox.ClearTextOnFocus = false
searchBox.Parent = browseView

local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = UDim.new(0, 10)
sbCorner.Parent = searchBox

local sbPadding = Instance.new("UIPadding")
sbPadding.PaddingLeft = UDim.new(0, 14)
sbPadding.PaddingRight = UDim.new(0, 14)
sbPadding.Parent = searchBox

local sbStroke = Instance.new("UIStroke")
sbStroke.Thickness = 1
sbStroke.Color = Color3.fromRGB(36, 44, 64)
sbStroke.Parent = searchBox

local browseScroll = Instance.new("ScrollingFrame")
browseScroll.Name = "BrowseScroll"
browseScroll.Position = UDim2.new(0, 0, 0, 46)
browseScroll.Size = UDim2.new(1, 0, 1, -50)
browseScroll.BackgroundTransparency = 1
browseScroll.BorderSizePixel = 0
browseScroll.ScrollBarThickness = 4
browseScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 210, 255)
browseScroll.Parent = browseView

local bsLayout = Instance.new("UIListLayout")
bsLayout.Padding = UDim.new(0, 6)
bsLayout.SortOrder = Enum.SortOrder.LayoutOrder
bsLayout.Parent = browseScroll

local bsPadding = Instance.new("UIPadding")
bsPadding.PaddingRight = UDim.new(0, 6)
bsPadding.PaddingBottom = UDim.new(0, 10)
bsPadding.Parent = browseScroll

--------------------------------------------------------------------------------
-- BOTTOM FLOATING PILL DOCK (HOME / BROWSE)
--------------------------------------------------------------------------------
local pillDock = Instance.new("Frame")
pillDock.Name = "BottomPillDock"
pillDock.AnchorPoint = Vector2.new(0.5, 1)
pillDock.Position = UDim2.new(0.5, 0, 1, -12)
pillDock.Size = UDim2.new(0, 160, 0, 34)
pillDock.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
pillDock.BorderSizePixel = 0
pillDock.Parent = modal

local pdCorner = Instance.new("UICorner")
pdCorner.CornerRadius = UDim.new(1, 0)
pdCorner.Parent = pillDock

local pdStroke = Instance.new("UIStroke")
pdStroke.Thickness = 1.2
pdStroke.Color = Color3.fromRGB(34, 42, 60)
pdStroke.Parent = pillDock

local dockLayout = Instance.new("UIListLayout")
dockLayout.FillDirection = Enum.FillDirection.Horizontal
dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
dockLayout.SortOrder = Enum.SortOrder.LayoutOrder
dockLayout.Padding = UDim.new(0, 4)
dockLayout.Parent = pillDock

local function createTabBtn(name: string, text: string, order: number): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = "Tab_" .. name
	btn.Size = UDim2.new(0, 72, 0, 26)
	btn.BackgroundColor3 = (name == "HOME") and Color3.fromRGB(28, 36, 52) or Color3.fromRGB(16, 20, 28)
	btn.Text = text
	btn.TextColor3 = (name == "HOME") and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 140, 170)
	btn.TextSize = 11.5
	btn.Font = Enum.Font.GothamBold
	btn.LayoutOrder = order
	btn.AutoButtonColor = false
	btn.Parent = pillDock

	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(1, 0)
	bc.Parent = btn

	return btn
end

local tabHomeBtn = createTabBtn("HOME", "HOME", 1)
local tabBrowseBtn = createTabBtn("BROWSE", "BROWSE", 2)

--------------------------------------------------------------------------------
-- TAB SWITCHING LOGIC
--------------------------------------------------------------------------------
local function switchTab(tab: string)
	currentTab = tab
	homeView.Visible = (tab == "HOME")
	browseView.Visible = (tab == "BROWSE")

	local tabs = {
		{btn = tabHomeBtn, name = "HOME"},
		{btn = tabBrowseBtn, name = "BROWSE"},
	}

	for _, t in ipairs(tabs) do
		local isActive = (t.name == tab)
		TweenService:Create(t.btn, TweenInfo.new(0.2), {
			BackgroundColor3 = isActive and Color3.fromRGB(28, 36, 52) or Color3.fromRGB(16, 20, 28),
			TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(120, 140, 170)
		}):Play()
	end
end

tabHomeBtn.MouseButton1Click:Connect(function() switchTab("HOME") end)
tabBrowseBtn.MouseButton1Click:Connect(function() switchTab("BROWSE") end)

--------------------------------------------------------------------------------
-- RENDER PLAYLIST LISTS (UP NEXT QUEUE & BROWSE LIBRARY)
--------------------------------------------------------------------------------
local function renderQueues()
	-- 1. Bersihkan Up Next Queue Scroll
	for _, ch in ipairs(queueScroll:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("TextButton") then
			ch:Destroy()
		end
	end

	-- 2. Bersihkan Browse Scroll
	for _, ch in ipairs(browseScroll:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("TextButton") then
			ch:Destroy()
		end
	end

	local totalCount = #activePlaylist
	queueCountBadge.Text = string.format("%d/20", totalCount)

	if totalCount == 0 then
		emptyQueueLabel.Visible = true
		return
	else
		emptyQueueLabel.Visible = false
	end

	-- Render UP NEXT Queue Cards
	local queueCardHeight = 52
	queueScroll.CanvasSize = UDim2.new(0, 0, 0, totalCount * (queueCardHeight + 6))

	for i, track in ipairs(activePlaylist) do
		local card = Instance.new("Frame")
		card.Name = "QTrack_" .. i
		card.Size = UDim2.new(1, 0, 0, queueCardHeight)
		card.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
		card.BorderSizePixel = 0
		card.LayoutOrder = i
		card.Parent = queueScroll

		local cCorner = Instance.new("UICorner")
		cCorner.CornerRadius = UDim.new(0, 8)
		cCorner.Parent = card

		local cStroke = Instance.new("UIStroke")
		cStroke.Thickness = 1
		cStroke.Color = Color3.fromRGB(28, 34, 48)
		cStroke.Parent = card

		-- Vinyl Icon / Index
		local iconBg = Instance.new("TextLabel")
		iconBg.Name = "IconBg"
		iconBg.Position = UDim2.new(0, 10, 0.5, -13)
		iconBg.Size = UDim2.new(0, 26, 0, 26)
		iconBg.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
		iconBg.Font = Enum.Font.GothamBold
		iconBg.Text = tostring(i)
		iconBg.TextColor3 = Color3.fromRGB(0, 210, 255)
		iconBg.TextSize = 11.5
		iconBg.Parent = card

		local ibCorner = Instance.new("UICorner")
		ibCorner.CornerRadius = UDim.new(0, 6)
		ibCorner.Parent = iconBg

		-- Track Info
		local tTitle = Instance.new("TextLabel")
		tTitle.Name = "Title"
		tTitle.Position = UDim2.new(0, 44, 0, 8)
		tTitle.Size = UDim2.new(1, -115, 0, 18)
		tTitle.Font = Enum.Font.GothamBold
		tTitle.Text = track.title or "Unknown Track"
		tTitle.TextColor3 = Color3.fromRGB(240, 246, 255)
		tTitle.TextSize = 12
		tTitle.TextXAlignment = Enum.TextXAlignment.Left
		tTitle.TextTruncate = Enum.TextTruncate.AtEnd
		tTitle.BackgroundTransparency = 1
		tTitle.Parent = card

		local tSub = Instance.new("TextLabel")
		tSub.Name = "Sub"
		tSub.Position = UDim2.new(0, 44, 0, 26)
		tSub.Size = UDim2.new(1, -115, 0, 16)
		tSub.Font = Enum.Font.Gotham
		tSub.Text = (track.artist or "Artis") .. " • " .. (track.genre or "General")
		tSub.TextColor3 = Color3.fromRGB(115, 135, 165)
		tSub.TextSize = 10.5
		tSub.TextXAlignment = Enum.TextXAlignment.Left
		tSub.TextTruncate = Enum.TextTruncate.AtEnd
		tSub.BackgroundTransparency = 1
		tSub.Parent = card

		-- Play Action Button
		local playBtn = Instance.new("TextButton")
		playBtn.Name = "PlayBtn"
		playBtn.AnchorPoint = Vector2.new(1, 0.5)
		playBtn.Position = UDim2.new(1, -8, 0.5, 0)
		playBtn.Size = UDim2.new(0, 28, 0, 28)
		playBtn.BackgroundColor3 = Color3.fromRGB(28, 36, 52)
		playBtn.Text = "▶"
		playBtn.TextColor3 = Color3.fromRGB(0, 210, 255)
		playBtn.TextSize = 12
		playBtn.Font = Enum.Font.GothamBold
		playBtn.AutoButtonColor = false
		playBtn.Parent = card

		local pbCorner = Instance.new("UICorner")
		pbCorner.CornerRadius = UDim.new(0, 6)
		pbCorner.Parent = playBtn

		playBtn.MouseButton1Click:Connect(function()
			if musicRemote then
				musicRemote:FireServer({action = "play", index = i})
			end
		end)
	end

	-- Render BROWSE Library Cards
	browseScroll.CanvasSize = UDim2.new(0, 0, 0, totalCount * 60)
	for i, track in ipairs(activePlaylist) do
		local bCard = Instance.new("Frame")
		bCard.Name = "BTrack_" .. i
		bCard.Size = UDim2.new(1, 0, 0, 54)
		bCard.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
		bCard.BorderSizePixel = 0
		bCard.LayoutOrder = i
		bCard.Parent = browseScroll

		local bcCorner = Instance.new("UICorner")
		bcCorner.CornerRadius = UDim.new(0, 8)
		bcCorner.Parent = bCard

		local bcStroke = Instance.new("UIStroke")
		bcStroke.Thickness = 1
		bcStroke.Color = Color3.fromRGB(28, 34, 48)
		bcStroke.Parent = bCard

		local bIcon = Instance.new("TextLabel")
		bIcon.Name = "BIcon"
		bIcon.Position = UDim2.new(0, 10, 0.5, -14)
		bIcon.Size = UDim2.new(0, 28, 0, 28)
		bIcon.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
		bIcon.Font = Enum.Font.GothamBold
		bIcon.Text = "🎵"
		bIcon.TextSize = 14
		bIcon.Parent = bCard

		local bicCorner = Instance.new("UICorner")
		bicCorner.CornerRadius = UDim.new(0, 6)
		bicCorner.Parent = bIcon

		local bTitle = Instance.new("TextLabel")
		bTitle.Name = "Title"
		bTitle.Position = UDim2.new(0, 46, 0, 8)
		bTitle.Size = UDim2.new(1, -120, 0, 18)
		bTitle.Font = Enum.Font.GothamBold
		bTitle.Text = track.title or "Unknown Track"
		bTitle.TextColor3 = Color3.fromRGB(240, 246, 255)
		bTitle.TextSize = 12.5
		bTitle.TextXAlignment = Enum.TextXAlignment.Left
		bTitle.TextTruncate = Enum.TextTruncate.AtEnd
		bTitle.BackgroundTransparency = 1
		bTitle.Parent = bCard

		local bSub = Instance.new("TextLabel")
		bSub.Name = "Sub"
		bSub.Position = UDim2.new(0, 46, 0, 27)
		bSub.Size = UDim2.new(1, -120, 0, 16)
		bSub.Font = Enum.Font.Gotham
		bSub.Text = (track.artist or "Artis") .. " • " .. (track.genre or "General") .. " (Oleh: " .. (track.addedBy or "Admin") .. ")"
		bSub.TextColor3 = Color3.fromRGB(115, 135, 165)
		bSub.TextSize = 11
		bSub.TextXAlignment = Enum.TextXAlignment.Left
		bSub.TextTruncate = Enum.TextTruncate.AtEnd
		bSub.BackgroundTransparency = 1
		bSub.Parent = bCard

		local bPlay = Instance.new("TextButton")
		bPlay.Name = "PlayBtn"
		bPlay.AnchorPoint = Vector2.new(1, 0.5)
		bPlay.Position = UDim2.new(1, -10, 0.5, 0)
		bPlay.Size = UDim2.new(0, 30, 0, 30)
		bPlay.BackgroundColor3 = Color3.fromRGB(28, 36, 52)
		bPlay.Text = "▶"
		bPlay.TextColor3 = Color3.fromRGB(0, 210, 255)
		bPlay.TextSize = 12
		bPlay.Font = Enum.Font.GothamBold
		bPlay.AutoButtonColor = false
		bPlay.Parent = bCard

		local bpCorner = Instance.new("UICorner")
		bpCorner.CornerRadius = UDim.new(0, 6)
		bpCorner.Parent = bPlay

		bPlay.MouseButton1Click:Connect(function()
			if musicRemote then
				musicRemote:FireServer({action = "play", index = i})
				switchTab("HOME")
			end
		end)
	end
end

-- Filter Pencarian di Tab Browse
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local query = string.lower(searchBox.Text)
	for _, child in ipairs(browseScroll:GetChildren()) do
		if child:IsA("Frame") and string.sub(child.Name, 1, 7) == "BTrack_" then
			local titleObj = child:FindFirstChild("Title") :: TextLabel?
			local subObj = child:FindFirstChild("Sub") :: TextLabel?
			local t = titleObj and string.lower(titleObj.Text) or ""
			local s = subObj and string.lower(subObj.Text) or ""

			if query == "" or string.find(t, query, 1, true) or string.find(s, query, 1, true) then
				child.Visible = true
			else
				child.Visible = false
			end
		end
	end
end)

--------------------------------------------------------------------------------
-- VOLUME SLIDER INTERACTION (DRAGGABLE / CLICKABLE)
--------------------------------------------------------------------------------
local isDraggingSlider = false

local function setVolumeFromRelativeX(relX: number)
	local clamped = math.clamp(relX, 0, 1)
	sliderFill.Size = UDim2.new(clamped, 0, 1, 0)
	localVolumePercent = math.round(clamped * 100)
	volumeText.Text = string.format("%d%%", localVolumePercent)

	-- Update SoundService volume locally
	if musicSoundGroup then
		musicSoundGroup.Volume = clamped
	end
	if venueSound then
		venueSound.Volume = clamped * 0.7
	end
end

sliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDraggingSlider = true
		local trackAbsX = sliderTrack.AbsolutePosition.X
		local trackWidth = sliderTrack.AbsoluteSize.X
		if trackWidth > 0 then
			setVolumeFromRelativeX((input.Position.X - trackAbsX) / trackWidth)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		isDraggingSlider = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if isDraggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local trackAbsX = sliderTrack.AbsolutePosition.X
		local trackWidth = sliderTrack.AbsoluteSize.X
		if trackWidth > 0 then
			setVolumeFromRelativeX((input.Position.X - trackAbsX) / trackWidth)
		end
	end
end)

--------------------------------------------------------------------------------
-- PLAYBACK CONTROLS
--------------------------------------------------------------------------------
playToggleBtn.MouseButton1Click:Connect(function()
	if musicRemote then
		musicRemote:FireServer({action = "togglePlay"})
	end
end)

-- Tombol Rewind / Previous Track
prevBtn.MouseEnter:Connect(function()
	TweenService:Create(prevBtn, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(32, 38, 54),
		TextColor3 = Color3.fromRGB(0, 210, 255)
	}):Play()
end)
prevBtn.MouseLeave:Connect(function()
	TweenService:Create(prevBtn, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(20, 24, 34),
		TextColor3 = Color3.fromRGB(180, 200, 230)
	}):Play()
end)

prevBtn.MouseButton1Click:Connect(function()
	-- Efek sentuh mikro
	TweenService:Create(prevBtn, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(45, 55, 80)}):Play()
	task.delay(0.1, function()
		TweenService:Create(prevBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(20, 24, 34)}):Play()
	end)

	if venueSound and venueSound.TimePosition > 3 then
		-- Jika lagu sudah berjalan > 3 detik, rewind kembali ke detik 0 (awal lagu)
		venueSound.TimePosition = 0
		if musicRemote then
			musicRemote:FireServer({action = "rewind", position = 0})
		end
	else
		-- Jika masih di awal lagu (<= 3 detik), loncat ke lagu sebelumnya
		if musicRemote then
			musicRemote:FireServer({action = "prev"})
		end
	end
end)

-- Tombol Next Track
nextBtn.MouseEnter:Connect(function()
	TweenService:Create(nextBtn, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(32, 38, 54),
		TextColor3 = Color3.fromRGB(0, 210, 255)
	}):Play()
end)
nextBtn.MouseLeave:Connect(function()
	TweenService:Create(nextBtn, TweenInfo.new(0.15), {
		BackgroundColor3 = Color3.fromRGB(20, 24, 34),
		TextColor3 = Color3.fromRGB(180, 200, 230)
	}):Play()
end)

nextBtn.MouseButton1Click:Connect(function()
	-- Efek sentuh mikro
	TweenService:Create(nextBtn, TweenInfo.new(0.08), {BackgroundColor3 = Color3.fromRGB(45, 55, 80)}):Play()
	task.delay(0.1, function()
		TweenService:Create(nextBtn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(20, 24, 34)}):Play()
	end)

	if musicRemote then
		musicRemote:FireServer({action = "next"})
	end
end)

refreshBtn.MouseButton1Click:Connect(function()
	if musicFunc then
		task.spawn(function()
			local ok, data = pcall(function() return musicFunc:InvokeServer() end)
			if ok and data then
				activePlaylist = data.playlist or {}
				isAdmin = data.isAdmin or false
				currentTrack = data.nowPlaying or currentTrack
				isPlaying = data.isPlaying or false

				trackTitle.Text = currentTrack.title or "Musik Venue"
				trackSub.Text = (currentTrack.genre or "EDM") .. " • by " .. (currentTrack.artist or "Auralis")
				playToggleBtn.Text = isPlaying and "⏸" or "▶"
				renderQueues()
			end
		end)
	end
end)

--------------------------------------------------------------------------------
-- ANIMASI RADIAL SPECTRUM VISUALIZER & ROTATING VINYL
--------------------------------------------------------------------------------
local vinylRot = 0

RunService.RenderStepped:Connect(function(dt: number)
	if not modal.Visible then return end

	local clock = os.clock()

	-- 1. Putar vinyl saat audio sedang diputar
	if isPlaying then
		vinylRot = (vinylRot + dt * 50) % 360
		vinylDisc.Rotation = vinylRot
	end

	-- 2. Animasi pulsating radial bars
	for _, barData in ipairs(radialBars) do
		local bar = barData.frame
		local phase = barData.phase

		if isPlaying then
			-- Frekuensi dinamis gelombang DJ
			local wave1 = math.sin(clock * 5.5 + phase * 2.0)
			local wave2 = math.cos(clock * 3.8 - phase * 3.0)
			local energy = math.abs(wave1 * 0.65 + wave2 * 0.35)
			local extraH = energy * 16
			bar.Size = UDim2.fromOffset(2.2, barBaseHeight + extraH)
			bar.BackgroundColor3 = Color3.fromRGB(
				math.floor(140 + energy * 60),
				math.floor(190 + energy * 65),
				255
			)
		else
			-- Posisi diam saat pause
			bar.Size = UDim2.fromOffset(2.2, barBaseHeight)
			bar.BackgroundColor3 = Color3.fromRGB(110, 130, 160)
		end
	end

	-- 3. Live Time Counter
	if venueSound and venueSound.IsPlaying then
		local pos = venueSound.TimePosition
		local len = venueSound.TimeLength
		if len <= 0 then len = currentTrack.duration or 180 end
		timeDisplay.Text = formatTime(pos) .. " / " .. formatTime(len)
	else
		timeDisplay.Text = "0:00 / " .. formatTime(currentTrack.duration or 180)
	end
end)

--------------------------------------------------------------------------------
-- MODAL OPEN / CLOSE LOGIC
--------------------------------------------------------------------------------
local isModalOpen = false

local function openMusicModal()
	if isModalOpen then return end
	isModalOpen = true

	modalScale.Scale = 0.82
	modal.Position = UDim2.new(0.5, 0, 0.52, 0)
	modal.BackgroundTransparency = 1
	modalStroke.Transparency = 1
	backdrop.BackgroundTransparency = 1
	backdrop.Visible = true
	modal.Visible = true

	-- Animasi fluid & bouncy pop-in
	TweenService:Create(backdrop, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0.5}):Play()
	TweenService:Create(modalScale, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	TweenService:Create(modal, TweenInfo.new(0.36, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = 0
	}):Play()
	TweenService:Create(modalStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 0.3}):Play()

	-- Request data terbaru dari server
	if musicFunc then
		task.spawn(function()
			local ok, data = pcall(function() return musicFunc:InvokeServer() end)
			if ok and data then
				activePlaylist = data.playlist or {}
				isAdmin = data.isAdmin or false
				currentTrack = data.nowPlaying or currentTrack
				isPlaying = data.isPlaying or false

				trackTitle.Text = currentTrack.title or "Musik Venue"
				trackSub.Text = (currentTrack.genre or "EDM") .. " • by " .. (currentTrack.artist or "Auralis")
				playToggleBtn.Text = isPlaying and "⏸" or "▶"

				renderQueues()
				switchTab(currentTab)
			end
		end)
	end
end

local function closeMusicModal()
	if not isModalOpen then return end
	isModalOpen = false

	-- Animasi fluid shrink-fade out
	TweenService:Create(backdrop, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
	TweenService:Create(modalScale, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.84}):Play()
	TweenService:Create(modal, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, 0, 0.52, 0),
		BackgroundTransparency = 1
	}):Play()
	TweenService:Create(modalStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Transparency = 1}):Play()

	task.delay(0.25, function()
		if not isModalOpen then
			backdrop.Visible = false
			modal.Visible = false
			modalScale.Scale = 1
		end
	end)
end

closeBtn.MouseButton1Click:Connect(closeMusicModal)
backdrop.MouseButton1Click:Connect(closeMusicModal)

-- Listen ke BindableEvent ToggleMusicGui (Saat diklik dari Dropdown Menu)
toggleMusicBindable.Event:Connect(function()
	if isModalOpen then
		closeMusicModal()
	else
		openMusicModal()
	end
end)

--------------------------------------------------------------------------------
-- SERVER SYNC LISTENER
--------------------------------------------------------------------------------
if musicRemote then
	musicRemote.OnClientEvent:Connect(function(data)
		if type(data) ~= "table" then return end

		if data.action == "syncState" then
			currentTrack = data.track or currentTrack
			isPlaying = data.isPlaying or false

			trackTitle.Text = currentTrack.title or "Musik Venue"
			trackSub.Text = (currentTrack.genre or "EDM") .. " • by " .. (currentTrack.artist or "Auralis")
			playToggleBtn.Text = isPlaying and "⏸" or "▶"

		elseif data.action == "updatePlaylist" then
			activePlaylist = data.playlist or activePlaylist
			renderQueues()
		end
	end)
end

-- Inisialisasi awal saat client join
task.spawn(function()
	if musicFunc then
		local ok, data = pcall(function() return musicFunc:InvokeServer() end)
		if ok and data then
			activePlaylist = data.playlist or {}
			isAdmin = data.isAdmin or false
			currentTrack = data.nowPlaying or currentTrack
			isPlaying = data.isPlaying or false

			trackTitle.Text = currentTrack.title or "Musik Venue"
			trackSub.Text = (currentTrack.genre or "EDM") .. " • by " .. (currentTrack.artist or "Auralis")
			playToggleBtn.Text = isPlaying and "⏸" or "▶"
			renderQueues()
		end
	end
end)

print("🎵 [MusicSystemClient] UI AURALIS Music Player (NEKODJ-Style) Berhasil Dimuat!")
