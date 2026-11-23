-- PlayerInteractionServer: Server-side handler untuk interaksi antar pemain (Bawa, Dance Sync, Like Profile, dsb)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- RemoteEvent untuk membawa (carry/gendong)
local carryRemote = ReplicatedStorage:FindFirstChild("CarryPlayerRemote")
if not carryRemote then
	carryRemote = Instance.new("RemoteEvent")
	carryRemote.Name = "CarryPlayerRemote"
	carryRemote.Parent = ReplicatedStorage
end

-- RemoteEvent untuk kirim Suka (Like Profile)
local likeRemote = ReplicatedStorage:FindFirstChild("LikePlayerRemote")
if not likeRemote then
	likeRemote = Instance.new("RemoteEvent")
	likeRemote.Name = "LikePlayerRemote"
	likeRemote.Parent = ReplicatedStorage
end

-- RemoteEvent untuk notifikasi ke client
local notifyRemote = ReplicatedStorage:FindFirstChild("PlayerInteractionNotifyRemote")
if not notifyRemote then
	notifyRemote = Instance.new("RemoteEvent")
	notifyRemote.Name = "PlayerInteractionNotifyRemote"
	notifyRemote.Parent = ReplicatedStorage
end

-- RemoteEvent untuk Reload Avatar (/re)
local reloadRemote = ReplicatedStorage:FindFirstChild("ReloadCharacterRemote")
if not reloadRemote then
	reloadRemote = Instance.new("RemoteEvent")
	reloadRemote.Name = "ReloadCharacterRemote"
	reloadRemote.Parent = ReplicatedStorage
end

local activeCarries = {} -- [carrierPlayer] = { targetPlayer = target, weld = weld, connDied = ..., connJump = ... }
local likedPlayers = {} -- [likerUserId .. "_" .. targetUserId] = timestamp
local reloadCooldown = {}

local function releasePlayer(carrier)
	local data = activeCarries[carrier]
	if not data then return end
	activeCarries[carrier] = nil

	if data.connDied then data.connDied:Disconnect() end
	if data.connJump then data.connJump:Disconnect() end

	if data.weld and data.weld.Parent then
		data.weld:Destroy()
	end

	if data.targetPlayer and data.targetPlayer.Character then
		local tHum = data.targetPlayer.Character:FindFirstChildOfClass("Humanoid")
		if tHum then
			tHum.PlatformStand = false
		end
	end
end

-- 1. Handler Bawa (Carry)
carryRemote.OnServerEvent:Connect(function(player, targetPlayer)
	if not targetPlayer or targetPlayer == player then
		releasePlayer(player)
		return
	end

	-- Jika sedang membawa seseorang, lepas
	if activeCarries[player] then
		local prevTarget = activeCarries[player].targetPlayer
		releasePlayer(player)
		notifyRemote:FireClient(player, "Melepas " .. (prevTarget and prevTarget.DisplayName or "pemain") .. ".")
		return
	end

	local char = player.Character
	local targetChar = targetPlayer.Character
	if not char or not targetChar then return end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	local tHrp = targetChar:FindFirstChild("HumanoidRootPart")
	local tHum = targetChar:FindFirstChildOfClass("Humanoid")
	if not hrp or not tHrp or not tHum then return end

	-- Cek Izin Membawa Target (Carry Permission)
	local perm = targetPlayer:GetAttribute("CarryPermission") or "EVERYONE"
	if perm == "NO ONE" then
		notifyRemote:FireClient(player, targetPlayer.DisplayName .. " menolak izin membawa (Carry Permission: NO ONE).")
		return
	elseif perm == "FRIENDS" then
		local isFriend = false
		pcall(function()
			isFriend = player:IsFriendsWith(targetPlayer.UserId)
		end)
		if not isFriend then
			notifyRemote:FireClient(player, targetPlayer.DisplayName .. " hanya mengizinkan teman untuk membawa.")
			return
		end
	end

	-- Cek jarak (maks 14 stud)
	local dist = (hrp.Position - tHrp.Position).Magnitude
	if dist > 14 then
		notifyRemote:FireClient(player, "Dekati pemain untuk membawa! (Maks 14 stud)")
		return
	end

	-- Posisikan target di depan / gendong
	tHum.PlatformStand = true
	tHrp.CFrame = hrp.CFrame * CFrame.new(0, 1.1, -1.2) * CFrame.Angles(0, math.pi, 0)

	local weld = Instance.new("WeldConstraint")
	weld.Name = "CarryWeld"
	weld.Part0 = hrp
	weld.Part1 = tHrp
	weld.Parent = hrp

	local connDied = tHum.Died:Connect(function()
		releasePlayer(player)
	end)
	local connJump = tHum.Jumping:Connect(function(active)
		if active then
			releasePlayer(player)
		end
	end)

	activeCarries[player] = {
		targetPlayer = targetPlayer,
		weld = weld,
		connDied = connDied,
		connJump = connJump
	}

	notifyRemote:FireClient(player, "Membawa " .. targetPlayer.DisplayName .. "! (Lompat atau klik Bawa lagi untuk melepas)")
end)

-- 2. Handler Kirim Suka (Like Profile ❤️)
likeRemote.OnServerEvent:Connect(function(player, targetPlayer)
	if not targetPlayer or targetPlayer == player then
		notifyRemote:FireClient(player, "Tidak bisa menyukai profil sendiri.")
		return
	end

	local key = tostring(player.UserId) .. "_" .. tostring(targetPlayer.UserId)
	local lastLikeTime = likedPlayers[key] or 0
	if os.time() - lastLikeTime < 300 then
		notifyRemote:FireClient(player, "Kamu sudah menyukai profil " .. targetPlayer.DisplayName .. " baru-baru ini!")
		return
	end

	likedPlayers[key] = os.time()
	local currentLikes = targetPlayer:GetAttribute("ProfileLikes") or 0
	local newLikes = currentLikes + 1
	targetPlayer:SetAttribute("ProfileLikes", newLikes)

	notifyRemote:FireClient(player, "Kamu menyukai profil " .. targetPlayer.DisplayName .. "! ❤️")
end)

Players.PlayerRemoving:Connect(function(p)
	releasePlayer(p)
	for carrier, data in pairs(activeCarries) do
		if data.targetPlayer == p then
			releasePlayer(carrier)
		end
	end
end)

-- 3. Handler Reload Avatar (/re)
reloadRemote.OnServerEvent:Connect(function(player)
	local last = reloadCooldown[player] or 0
	if os.time() - last < 3 then
		notifyRemote:FireClient(player, "Tunggu sebentar sebelum me-reload avatar kembali.")
		return
	end
	reloadCooldown[player] = os.time()

	local char = player.Character
	local prevCFrame = char and char:GetPivot()

	-- Lepaskan carry jika sedang membawa seseorang
	releasePlayer(player)

	player:LoadCharacter()
	if prevCFrame and player.Character then
		local hrp = player.Character:WaitForChild("HumanoidRootPart", 5)
		if hrp then
			player.Character:PivotTo(prevCFrame)
		end
	end
	notifyRemote:FireClient(player, "🔄 Avatar berhasil dimuat ulang!")
end)

print("🤝 [PlayerInteractionServer] Server handler interaksi pemain (Bawa, Like, & Reload Avatar) aktif!")
