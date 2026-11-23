-- UserSettingsServer (ServerScript)
-- Sistem Penyimpanan Permanen Pengaturan Pemain (DataStoreService)
-- Menyimpan preferensi: Carry Permission, Bubble Chats, Community BG, Hide Name, POV Camera, Graphics Mode,
-- serta opsi Peringatan Performa Hujan ("Jangan tampilkan lagi") & status cuaca/waktu agar tidak reset saat keluar game.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DATASTORE_NAME = "PlayerUserSettings_v1"
local userSettingsStore = nil
local dataStoreReady = false

pcall(function()
	userSettingsStore = DataStoreService:GetDataStore(DATASTORE_NAME)
	dataStoreReady = true
end)

-- Inisialisasi Remotes di ReplicatedStorage
local getSettingsFunc = ReplicatedStorage:FindFirstChild("GetUserSettingsFunction")
if not getSettingsFunc then
	getSettingsFunc = Instance.new("RemoteFunction")
	getSettingsFunc.Name = "GetUserSettingsFunction"
	getSettingsFunc.Parent = ReplicatedStorage
end

local saveSettingsRemote = ReplicatedStorage:FindFirstChild("SaveUserSettingsRemote")
if not saveSettingsRemote then
	saveSettingsRemote = Instance.new("RemoteEvent")
	saveSettingsRemote.Name = "SaveUserSettingsRemote"
	saveSettingsRemote.Parent = ReplicatedStorage
end

-- Default preferensi pengguna
local DEFAULT_SETTINGS = {
	carryPermission = "EVERYONE", -- "EVERYONE", "FRIENDS", "NO ONE"
	bubbleChats = true,
	communityBg = true,
	hideName = false,
	povCamera = "Default",        -- "Default", "Head", "Torso"
	graphicsMode = "Med",         -- "Low", "Med", "High", "Ultra"
	doNotShowRainWarning = false,
	rainEnabled = false,
	isCustomTime = false,
	customHour = 22.0,
}

-- Cache sesi pengaturan pemain
local sessions = {}
local isDirty = {}

local function deepCopy(tbl)
	local c = {}
	for k, v in pairs(tbl) do
		if type(v) == "table" then
			c[k] = deepCopy(v)
		else
			c[k] = v
		end
	end
	return c
end

local function loadPlayerSettings(player)
	local userId = player.UserId
	if sessions[userId] then return sessions[userId] end

	local loaded = nil
	if dataStoreReady and userSettingsStore then
		local s, res = pcall(function()
			return userSettingsStore:GetAsync("UserPref_" .. userId)
		end)
		if s and type(res) == "table" then
			loaded = res
		end
	end

	local userPref = deepCopy(DEFAULT_SETTINGS)
	if loaded then
		for k, v in pairs(loaded) do
			if userPref[k] ~= nil then
				userPref[k] = v
			end
		end
	end

	sessions[userId] = userPref
	isDirty[userId] = false
	return userPref
end

local function savePlayerSettings(player)
	local userId = player.UserId
	local pref = sessions[userId]
	if not pref then return end
	if not isDirty[userId] then return end

	if dataStoreReady and userSettingsStore then
		pcall(function()
			userSettingsStore:SetAsync("UserPref_" .. userId, pref)
		end)
	end
	isDirty[userId] = false
end

-- RemoteFunction: Mengembalikan pengaturan pengguna saat diminta client
getSettingsFunc.OnServerInvoke = function(player)
	local pref = sessions[player.UserId]
	if not pref then
		pref = loadPlayerSettings(player)
	end
	return deepCopy(pref)
end

-- RemoteEvent: Menerima pembaruan sebagian atau seluruh pengaturan dari client
saveSettingsRemote.OnServerEvent:Connect(function(player, patch)
	if type(patch) ~= "table" then return end
	local userId = player.UserId
	local pref = sessions[userId]
	if not pref then
		pref = loadPlayerSettings(player)
	end

	for k, v in pairs(patch) do
		if DEFAULT_SETTINGS[k] ~= nil then
			pref[k] = v
			isDirty[userId] = true
		end
	end
end)

Players.PlayerAdded:Connect(function(player)
	loadPlayerSettings(player)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayerSettings(player)
	sessions[player.UserId] = nil
	isDirty[player.UserId] = nil
end)

game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do
		savePlayerSettings(player)
	end
end)

print("💾 [UserSettingsServer] Sistem Penyimpanan Permanen Pengaturan Pemain Aktif!")
