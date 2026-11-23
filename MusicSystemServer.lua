-- MusicSystemServer: Server-side handler untuk sistem musik venue Auralis
-- Mendukung penambahan lagu secara manual oleh Developer / Admin & DataStore persistence
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

-- Remote komunikasi sistem musik
local musicRemote = ReplicatedStorage:FindFirstChild("MusicSystemRemote")
if not musicRemote then
	musicRemote = Instance.new("RemoteEvent")
	musicRemote.Name = "MusicSystemRemote"
	musicRemote.Parent = ReplicatedStorage
end

local musicFunc = ReplicatedStorage:FindFirstChild("MusicSystemFunc")
if not musicFunc then
	musicFunc = Instance.new("RemoteFunction")
	musicFunc.Name = "MusicSystemFunc"
	musicFunc.Parent = ReplicatedStorage
end

-- Remote notifikasi pemain
local notifyRemote = ReplicatedStorage:FindFirstChild("PlayerInteractionNotifyRemote")

-- Sound Group untuk Pengaturan Audio Rapi
local musicSoundGroup = SoundService:FindFirstChild("MusicSoundGroup")
if not musicSoundGroup then
	musicSoundGroup = Instance.new("SoundGroup")
	musicSoundGroup.Name = "MusicSoundGroup"
	musicSoundGroup.Volume = 1.0
	musicSoundGroup.Parent = SoundService
end

-- Sound Utama Venue (Diputar Global untuk Seluruh Pemain di Map)
local venueSound = SoundService:FindFirstChild("GlobalVenueMusic")
if not venueSound then
	venueSound = Instance.new("Sound")
	venueSound.Name = "GlobalVenueMusic"
	venueSound.SoundGroup = musicSoundGroup
	venueSound.Volume = 0.5
	venueSound.Looped = false -- Auto advance saat lagu selesai
	venueSound.Parent = SoundService
end

-- Daftar ID Developer & Admin Khusus (Bisa ditambahkan ID lain di sini)
local EXTRA_ADMIN_IDS = {
	12000872812, -- Creator Utama Auralis
}

local function isDeveloperOrAdmin(player)
	if not player then return false end
	if RunService:IsStudio() then return true end
	if player.UserId == game.CreatorId then return true end
	if table.find(EXTRA_ADMIN_IDS, player.UserId) then return true end
	return false
end

-- Playlist Bawaan Resmi (Official Default Tracks)
local DEFAULT_PLAYLIST = {
	{
		id = "rbxassetid://108919662663242",
		title = "digidi digidi hey stay in my rom dj remix",
		artist = "DistrokidOfficial",
		genre = "DJ Remix / Dugem",
		duration = 180,
		addedBy = "Official"
	},
	{
		id = "rbxassetid://95131770144654",
		title = "AURA = ∞ (Brazilian Phonk/Funk)",
		artist = "DistrokidOfficial",
		genre = "Brazilian Phonk / Funk",
		duration = 180,
		addedBy = "Official"
	},
	{
		id = "rbxassetid://90364987213606",
		title = "BATIDAO",
		artist = "DistrokidOfficial",
		genre = "Brazilian Phonk / Funk",
		duration = 180,
		addedBy = "Official"
	},
	{
		id = "rbxassetid://97106225495774",
		title = "GTA 6 Menu Concept Track",
		artist = "DistrokidOfficial",
		genre = "Synthwave / Trap",
		duration = 180,
		addedBy = "Official"
	},
	{
		id = "rbxassetid://138444813846419",
		title = "SPONGE BOB FUNK 2",
		artist = "DistrokidOfficial",
		genre = "Brazilian Funk / Meme",
		duration = 180,
		addedBy = "Official"
	},
	{
		id = "rbxassetid://74790805539988",
		title = "OIIA OIIA CAT (BUT IT'S DJ)",
		artist = "DistrokidOfficial",
		genre = "EDM / DJ Remix",
		duration = 180,
		addedBy = "Official"
	}
}

-- Playlist Aktif di Server
local activePlaylist = table.clone(DEFAULT_PLAYLIST)
local currentIndex = 1
local currentTrackInfo = {
	soundId = DEFAULT_PLAYLIST[1].id,
	title = DEFAULT_PLAYLIST[1].title,
	artist = DEFAULT_PLAYLIST[1].artist,
	genre = DEFAULT_PLAYLIST[1].genre,
	isPlaying = false,
	playedBy = "System"
}

-- DataStore untuk Menyimpan Lagu Kustom yang Ditambahkan Developer
local playlistDataStore = nil
pcall(function()
	playlistDataStore = DataStoreService:GetDataStore("AuralisCustomPlaylist_v2")
end)

local function loadSavedCustomSongs()
	if not playlistDataStore then return end
	local success, saved = pcall(function()
		return playlistDataStore:GetAsync("CustomSongsList")
	end)

	if success and saved and type(saved) == "table" then
		for _, item in ipairs(saved) do
			if item.id and item.title then
				table.insert(activePlaylist, item)
			end
		end
		print(string.format("🎵 [MusicSystemServer] Berhasil memuat %d lagu kustom dari DataStore!", #saved))
	end
end

local function saveCustomSongs()
	if not playlistDataStore then return end
	local toSave = {}
	for _, item in ipairs(activePlaylist) do
		if item.addedBy ~= "Official" then
			table.insert(toSave, {
				id = item.id,
				title = item.title,
				artist = item.artist,
				genre = item.genre,
				duration = item.duration or 180,
				addedBy = item.addedBy or "Developer"
			})
		end
	end

	pcall(function()
		playlistDataStore:SetAsync("CustomSongsList", toSave)
	end)
end

-- Broadcast Status Musik ke Seluruh Client
local function broadcastState()
	musicRemote:FireAllClients({
		action = "syncState",
		track = currentTrackInfo,
		isPlaying = venueSound.IsPlaying,
		timePosition = venueSound.TimePosition,
		volume = venueSound.Volume,
		currentIndex = currentIndex
	})
end

local function broadcastPlaylist()
	musicRemote:FireAllClients({
		action = "updatePlaylist",
		playlist = activePlaylist,
		currentIndex = currentIndex
	})
end

local function playSongByIndex(index, initiatorName)
	if index < 1 or index > #activePlaylist then index = 1 end
	currentIndex = index
	local track = activePlaylist[index]
	if not track then return end

	currentTrackInfo.soundId = track.id
	currentTrackInfo.title = track.title
	currentTrackInfo.artist = track.artist
	currentTrackInfo.genre = track.genre or "General"
	currentTrackInfo.playedBy = initiatorName or "AutoPlay"

	venueSound:Stop()
	venueSound.SoundId = track.id
	venueSound.TimePosition = 0
	venueSound:Play()
	currentTrackInfo.isPlaying = true

	broadcastState()
end

-- Auto-Advance ke Lagu Berikutnya Saat Lagu Selesai
venueSound.Ended:Connect(function()
	local nextIdx = (currentIndex % #activePlaylist) + 1
	playSongByIndex(nextIdx, "AutoPlay")
end)

-- RemoteFunction Handler (Mengirim data lengkap saat client pertama kali membuka menu)
musicFunc.OnServerInvoke = function(player)
	return {
		playlist = activePlaylist,
		currentIndex = currentIndex,
		nowPlaying = currentTrackInfo,
		isPlaying = venueSound.IsPlaying,
		timePosition = venueSound.TimePosition,
		volume = venueSound.Volume,
		isAdmin = isDeveloperOrAdmin(player)
	}
end

-- RemoteEvent Handler (Interaksi Pemutar & Admin)
musicRemote.OnServerEvent:Connect(function(player, data)
	if type(data) ~= "table" then return end
	local action = data.action

	if action == "play" then
		local idx = tonumber(data.index)
		if idx and activePlaylist[idx] then
			playSongByIndex(idx, player.DisplayName)
			if notifyRemote then
				notifyRemote:FireAllClients(string.format("🎵 %s memutar: %s - %s", player.DisplayName, activePlaylist[idx].title, activePlaylist[idx].artist))
			end
		end

	elseif action == "togglePlay" then
		if venueSound.IsPlaying then
			venueSound:Pause()
			currentTrackInfo.isPlaying = false
		else
			venueSound:Resume()
			currentTrackInfo.isPlaying = true
		end
		broadcastState()

	elseif action == "next" then
		local nextIdx = (currentIndex % #activePlaylist) + 1
		playSongByIndex(nextIdx, player.DisplayName)

	elseif action == "prev" then
		local prevIdx = currentIndex - 1
		if prevIdx < 1 then prevIdx = #activePlaylist end
		playSongByIndex(prevIdx, player.DisplayName)

	elseif action == "rewind" or action == "seek" then
		if venueSound then
			venueSound.TimePosition = tonumber(data.position) or 0
		end
		broadcastState()

	-- Penambahan / penghapusan lagu secara in-game dinonaktifkan permanen
	elseif action == "addSong" or action == "removeSong" then
		if notifyRemote then
			notifyRemote:FireClient(player, "🔒 Penambahan lagu in-game dinonaktifkan.")
		end
		return
	end
end)

-- Inisialisasi: Muat Lagu Kustom & Mulai Putar Lagu Pertama
task.spawn(function()
	loadSavedCustomSongs()
	task.wait(1.5)
	if not venueSound.IsPlaying then
		playSongByIndex(1, "System")
	end
end)

print("🎵 [MusicSystemServer] Sistem Musik Venue & Pengelolaan Lagu Manual Developer Aktif!")
