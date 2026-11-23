-- AntiAFKServer: Proteksi AFK 24/7 Tanpa Batas Waktu
-- Mencegah player terputus / disconnect dari server akibat aturan 20 menit idle Roblox

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local refreshRemote = ReplicatedStorage:FindFirstChild("AntiAFKRefreshRemote")
if not refreshRemote then
	refreshRemote = Instance.new("RemoteEvent")
	refreshRemote.Name = "AntiAFKRefreshRemote"
	refreshRemote.Parent = ReplicatedStorage
end

local isRefreshing = {}

local function refreshSession(player)
	if not player or not player.Parent then return end
	if isRefreshing[player] then return end
	isRefreshing[player] = true

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local pos = hrp and hrp.Position or Vector3.new(0, 5, 0)
	local isAFK = player:GetAttribute("IsAFK") or false

	local teleportData = {
		isAutoReconnect = true,
		posX = pos.X,
		posY = pos.Y,
		posZ = pos.Z,
		wasAFK = isAFK,
		timestamp = os.time()
	}

	print(string.format("🔄 [AntiAFK] Me-refresh sesi pemain %s (Posisi: %.1f, %.1f, %.1f) untuk mereset timer 20 menit Roblox.",
		player.Name, pos.X, pos.Y, pos.Z))

	if RunService:IsStudio() then
		print("ℹ️ [AntiAFK] Studio Mode: Simulasi refresh berhasil dicatat (TeleportService tidak dipanggil di Studio).")
		task.wait(1)
		isRefreshing[player] = nil
		return
	end

	local teleportOptions = Instance.new("TeleportOptions")
	teleportOptions:SetTeleportData(teleportData)
	if game.JobId and game.JobId ~= "" then
		teleportOptions.ServerInstanceId = game.JobId
	end

	local success, err = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, {player}, teleportOptions)
	end)

	if not success then
		warn("⚠️ [AntiAFK] Rejoin server instance gagal, mencoba fallback teleport umum:", err)
		pcall(function()
			TeleportService:Teleport(game.PlaceId, player, teleportData)
		end)
	end

	task.wait(5)
	isRefreshing[player] = nil
end

refreshRemote.OnServerEvent:Connect(function(player)
	refreshSession(player)
end)

Players.PlayerRemoving:Connect(function(player)
	isRefreshing[player] = nil
end)

print("🛡️ [AntiAFKServer] Sistem Anti-AFK Server aktif & siap melindungi pemain 24/7.")
