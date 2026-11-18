-- LevelAndNametagSystem (ServerScript)
-- Sistem Level Berbasis Durasi Waktu Bermain (1 level / 10 menit, tanpa batasan level)
-- Menyimpan progres waktu secara permanen via Roblox DataStore (tidak reset saat keluar)
-- Menggunakan UpdateAsync & BindToClose yang aman dan tahan konflik.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local SECONDS_PER_LEVEL = 10 * 60 -- 10 menit = 600 detik per 1 level
local DATASTORE_NAME = "PlayerLevelPlaytime_v2"

local playtimeDataStore
local dataStoreAvailable = false

local success, dsOrErr = pcall(function()
    return DataStoreService:GetDataStore(DATASTORE_NAME)
end)
if success and dsOrErr then
    playtimeDataStore = dsOrErr
    dataStoreAvailable = true
else
    warn("[LevelSystem] Gagal menginisialisasi DataStore:", dsOrErr)
end

-- RemoteEvent untuk toggle AFK
local afkRemote = ReplicatedStorage:FindFirstChild("ToggleAFKRemote")
if not afkRemote then
    afkRemote = Instance.new("RemoteEvent")
    afkRemote.Name = "ToggleAFKRemote"
    afkRemote.Parent = ReplicatedStorage
end

-- Sesi player di server
local playerSession = {}

-- Fungsi menghitung level dari total detik
local function calculateLevel(totalSec)
    return 1 + math.floor(math.max(0, totalSec) / SECONDS_PER_LEVEL)
end

-- Format waktu bermain untuk leaderstats
local function formatPlaytime(totalSec)
    local hours = math.floor(totalSec / 3600)
    local mins = math.floor((totalSec % 3600) / 60)
    if hours > 0 then
        return string.format("%dh %dm", hours, mins)
    else
        return string.format("%dm", mins)
    end
end

-- Tentukan tag role
local function getRoleTag(player)
    if player.UserId == game.CreatorId or player.UserId == 12000872812 then
        return "VIP"
    end
    if player.MembershipType == Enum.MembershipType.Premium then
        return "VIP"
    end
    return "MEMBER"
end

-- Buat / Perbarui Overhead BillboardGui di atas kepala karakter
local function createOrUpdateNametag(player, character)
    local head = character:WaitForChild("Head", 10)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not head or not humanoid then return end

    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local session = playerSession[player]
    local totalSec = session and session.totalSeconds or 0
    local level = calculateLevel(totalSec)
    local role = session and session.roleTag or getRoleTag(player)
    local isAFK = session and session.isAFK or false

    local bgui = head:FindFirstChild("OverheadRankGui")
    if not bgui then
        bgui = Instance.new("BillboardGui")
        bgui.Name = "OverheadRankGui"
        bgui.Adornee = head
        bgui.Size = UDim2.new(0, 220, 0, 48)
        bgui.StudsOffset = Vector3.new(0, 2.5, 0)
        bgui.AlwaysOnTop = true
        bgui.LightInfluence = 0
        bgui.MaxDistance = 85
        bgui.ResetOnSpawn = false

        local listLayout = Instance.new("UIListLayout")
        listLayout.FillDirection = Enum.FillDirection.Vertical
        listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        listLayout.Padding = UDim.new(0, 2)
        listLayout.Parent = bgui

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "PlayerName"
        nameLabel.Size = UDim2.new(1, 0, 0, 20)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 17
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.TextStrokeTransparency = 0.35
        nameLabel.Text = player.DisplayName
        nameLabel.Parent = bgui

        local rankLabel = Instance.new("TextLabel")
        rankLabel.Name = "RankLevel"
        rankLabel.Size = UDim2.new(1, 0, 0, 16)
        rankLabel.BackgroundTransparency = 1
        rankLabel.Font = Enum.Font.GothamBold
        rankLabel.TextSize = 13
        rankLabel.TextColor3 = Color3.fromRGB(235, 235, 235)
        rankLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        rankLabel.TextStrokeTransparency = 0.4
        rankLabel.Parent = bgui

        bgui.Parent = head
    end

    local rankLabel = bgui:FindFirstChild("RankLevel")
    if rankLabel then
        if isAFK then
            rankLabel.Text = string.format("[AFK] %s | LVL %d", role, level)
            rankLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
        else
            rankLabel.Text = string.format("%s | LVL %d", role, level)
            rankLabel.TextColor3 = Color3.fromRGB(235, 235, 235)
        end
    end
end

-- Simpan data player ke DataStore dengan UpdateAsync & Retry
local function savePlayerData(player)
    local session = playerSession[player]
    if not session or not dataStoreAvailable then return end

    local now = os.time()
    local sessionDuration = now - session.joinTime
    local currentTotal = session.totalSeconds + sessionDuration
    local key = "Player_" .. tostring(player.UserId)

    local success = false
    local errorMsg = ""

    -- Coba simpan hingga 3 kali jika ada gangguan jaringan
    for attempt = 1, 3 do
        local ok, err = pcall(function()
            playtimeDataStore:UpdateAsync(key, function(oldData)
                oldData = oldData or {}
                local oldSeconds = tonumber(oldData.totalSeconds) or 0
                -- Pastikan total waktu tidak pernah berkurang
                local newTotal = math.max(oldSeconds, math.floor(currentTotal))
                return {
                    totalSeconds = newTotal,
                    level = calculateLevel(newTotal),
                    lastSaved = now
                }
            end)
        end)

        if ok then
            success = true
            session.totalSeconds = math.floor(currentTotal)
            session.joinTime = now
            print(string.format("✅ [LevelSystem] Berhasil menyimpan data %s: %d detik (Level %d)", player.Name, session.totalSeconds, calculateLevel(session.totalSeconds)))
            break
        else
            errorMsg = tostring(err)
            task.wait(1)
        end
    end

    if not success then
        if errorMsg:find("Studio access to APIs is not allowed") or errorMsg:find("Cannot write to DataStore from studio") then
            warn("⚠️ [LevelSystem] Gagal simpan ke DataStore karena 'Studio Access to API Services' belum diaktifkan di Game Settings Roblox Studio.")
        else
            warn("❌ [LevelSystem] Gagal menyimpan data " .. player.Name .. ": " .. errorMsg)
        end
    end
end

-- Muat data player saat bergabung
local function loadPlayerData(player)
    local role = getRoleTag(player)
    local savedSeconds = 0
    local key = "Player_" .. tostring(player.UserId)

    if dataStoreAvailable then
        local success, result = pcall(function()
            return playtimeDataStore:GetAsync(key)
        end)

        if success and type(result) == "table" and result.totalSeconds then
            savedSeconds = math.max(0, tonumber(result.totalSeconds) or 0)
            print(string.format("📥 [LevelSystem] Data termuat untuk %s: %d detik (Level %d)", player.Name, savedSeconds, calculateLevel(savedSeconds)))
        elseif not success then
            local err = tostring(result)
            if err:find("Studio access to APIs is not allowed") then
                warn("⚠️ [LevelSystem] DataStore diblokir di Studio! Aktifkan di Home > Game Settings > Security > Enable Studio Access to API Services agar data tersimpan saat playtest Studio.")
            else
                warn("⚠️ [LevelSystem] Info muat data " .. player.Name .. ": " .. err)
            end
        end
    end

    playerSession[player] = {
        totalSeconds = savedSeconds,
        joinTime = os.time(),
        isAFK = false,
        roleTag = role
    }

    local initialLevel = calculateLevel(savedSeconds)
    player:SetAttribute("PlayerLevel", initialLevel)
    player:SetAttribute("TotalPlaytimeSeconds", savedSeconds)
    player:SetAttribute("IsAFK", false)
    player:SetAttribute("RoleTag", role)

    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"

    local levelVal = Instance.new("IntValue")
    levelVal.Name = "Level"
    levelVal.Value = initialLevel
    levelVal.Parent = leaderstats

    local timeVal = Instance.new("StringValue")
    timeVal.Name = "Playtime"
    timeVal.Value = formatPlaytime(savedSeconds)
    timeVal.Parent = leaderstats

    leaderstats.Parent = player

    if player.Character then
        task.spawn(function()
            createOrUpdateNametag(player, player.Character)
        end)
    end

    player.CharacterAdded:Connect(function(char)
        -- Hilangkan efek cahaya lingkaran spawn (Forcefield)
        local ff = char:FindFirstChildOfClass("ForceField")
        if ff then ff:Destroy() end
        char.ChildAdded:Connect(function(c)
            if c:IsA("ForceField") then
                c:Destroy()
            end
        end)

        task.wait(0.2)
        createOrUpdateNametag(player, char)
    end)
end

Players.PlayerAdded:Connect(loadPlayerData)
for _, p in ipairs(Players:GetPlayers()) do
    task.spawn(function()
        loadPlayerData(p)
    end)
end

Players.PlayerRemoving:Connect(function(player)
    savePlayerData(player)
    playerSession[player] = nil
end)

-- BindToClose memastikan semua data tersimpan sebelum server ditutup
game:BindToClose(function()
    print("💾 [LevelSystem] Server closing, saving all player data...")
    local pending = 0
    for _, p in ipairs(Players:GetPlayers()) do
        pending = pending + 1
        task.spawn(function()
            savePlayerData(p)
            pending = pending - 1
        end)
    end
    local timeout = 0
    while pending > 0 and timeout < 10 do
        task.wait(0.2)
        timeout = timeout + 0.2
    end
    print("✅ [LevelSystem] All player data save process complete.")
end)

-- RemoteEvent AFK
afkRemote.OnServerEvent:Connect(function(player)
    local session = playerSession[player]
    if session then
        session.isAFK = not session.isAFK
        player:SetAttribute("IsAFK", session.isAFK)
        if player.Character then
            createOrUpdateNametag(player, player.Character)
        end
    end
end)

-- Loop timer 1 detik untuk menghitung waktu & memperbarui Level
task.spawn(function()
    local autoSaveTimer = 0
    while true do
        task.wait(1)
        autoSaveTimer = autoSaveTimer + 1

        local now = os.time()
        for player, session in pairs(playerSession) do
            if player.Parent then
                local currentTotal = session.totalSeconds + (now - session.joinTime)
                local currentLevel = calculateLevel(currentTotal)

                player:SetAttribute("TotalPlaytimeSeconds", math.floor(currentTotal))
                if player:GetAttribute("PlayerLevel") ~= currentLevel then
                    player:SetAttribute("PlayerLevel", currentLevel)
                end

                local ls = player:FindFirstChild("leaderstats")
                if ls then
                    local lvlVal = ls:FindFirstChild("Level")
                    if lvlVal and lvlVal.Value ~= currentLevel then
                        lvlVal.Value = currentLevel
                    end
                    local timeVal = ls:FindFirstChild("Playtime")
                    if timeVal then
                        timeVal.Value = formatPlaytime(currentTotal)
                    end
                end

                if player.Character then
                    local head = player.Character:FindFirstChild("Head")
                    local bgui = head and head:FindFirstChild("OverheadRankGui")
                    local rankLabel = bgui and bgui:FindFirstChild("RankLevel")
                    if rankLabel then
                        local role = session.roleTag
                        if session.isAFK then
                            rankLabel.Text = string.format("[AFK] %s | LVL %d", role, currentLevel)
                        else
                            rankLabel.Text = string.format("%s | LVL %d", role, currentLevel)
                        end
                    end
                end
            end
        end

        -- Autosave otomatis setiap 30 detik
        if autoSaveTimer >= 30 then
            autoSaveTimer = 0
            for player, _ in pairs(playerSession) do
                if player.Parent then
                    task.spawn(function()
                        savePlayerData(player)
                    end)
                end
            end
        end
    end
end)
