-- BasketballSystem (ServerScriptService)
-- Mengelola sistem bola basket inventory untuk setiap player:
-- 1. Setiap player memiliki tool "Bola Basket" di inventory / Backpack.
-- 2. Ketika dilempar, bola fisik muncul di workspace dengan fisika memantul realistis.
-- 3. Bola otomatis MENGHILANG dan KEMBALI KE INVENTORY jika ditinggal lebih dari 12 detik!
-- 4. Player dapat mengambil bola kembali sebelum 12 detik dengan mendekat (Touch) atau ProximityPrompt ("Ambil Bola").
-- 5. Bola yang masuk ke ring basket menghasilkan +2 Points bagi pemiliknya & memicu efek skor "+2 GOAL!".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

-- RemoteEvents untuk komunikasi client-server
local throwRemote = ReplicatedStorage:FindFirstChild("BB_Throw")
if not throwRemote then
	throwRemote = Instance.new("RemoteEvent")
	throwRemote.Name = "BB_Throw"
	throwRemote.Parent = ReplicatedStorage
end

local returnRemote = ReplicatedStorage:FindFirstChild("BB_ReturnNotice")
if not returnRemote then
	returnRemote = Instance.new("RemoteEvent")
	returnRemote.Name = "BB_ReturnNotice"
	returnRemote.Parent = ReplicatedStorage
end

local court = workspace:FindFirstChild("BasketballCourt")

-- Tabel aktif bola di lapangan
local activeBalls = {} -- [ball] = { player = player, throwTime = os.clock(), lastScore = 0 }

-- Leaderstats points helper
local function awardPoints(player, amount)
	if not player then return end
	local ls = player:FindFirstChild("leaderstats")
	if not ls then return end
	local pts = ls:FindFirstChild("Points")
	if not pts then
		pts = Instance.new("IntValue")
		pts.Name = "Points"
		pts.Parent = ls
	end
	pts.Value += amount
end

-- Efek visual angka skor melayang di atas ring
local function showScoreEffect(pos, amount)
	local p = Instance.new("Part")
	p.Name = "ScoreFX"
	p.Size = Vector3.new(0.5, 0.5, 0.5)
	p.Anchored = true
	p.CanCollide = false
	p.Transparency = 1
	p.Position = pos + Vector3.new(0, 1.2, 0)
	p.Parent = workspace

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 140, 0, 48)
	bb.AlwaysOnTop = true
	bb.Adornee = p
	bb.Parent = p

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = string.format("+%d GOAL! 🏀", amount)
	label.TextColor3 = Color3.fromRGB(0, 255, 170)
	label.TextStrokeColor3 = Color3.fromRGB(15, 25, 20)
	label.TextStrokeTransparency = 0.2
	label.TextSize = 22
	label.Font = Enum.Font.GothamBlack
	label.Parent = bb

	local t1 = TweenService:Create(p, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = p.Position + Vector3.new(0, 4.5, 0)
	})
	local t2 = TweenService:Create(label, TweenInfo.new(1.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		TextTransparency = 1,
		TextStrokeTransparency = 1
	})
	t1:Play()
	t2:Play()
	t1.Completed:Connect(function()
		p:Destroy()
	end)
end

-- Fungsi Mengembalikan Bola Basket ke Inventory Player
local function returnBallToPlayer(player, ball, withAnimation)
	if not ball or not ball.Parent or ball:GetAttribute("IsReturning") then return end
	ball:SetAttribute("IsReturning", true)
	activeBalls[ball] = nil

	local function giveTool()
		if player and player.Parent then
			local hasTool = (player.Character and player.Character:FindFirstChild("Bola Basket"))
				or (player:FindFirstChild("Backpack") and player.Backpack:FindFirstChild("Bola Basket"))

			if not hasTool then
				local template = ServerStorage:FindFirstChild("BasketballToolTemplate")
				if template then
					local newTool = template:Clone()
					newTool.Name = "Bola Basket"
					newTool.Parent = player:WaitForChild("Backpack")
					if returnRemote then
						returnRemote:FireClient(player)
					end
				end
			end
		end
	end

	if withAnimation then
		local prompt = ball:FindFirstChildOfClass("ProximityPrompt")
		if prompt then prompt.Enabled = false end

		task.spawn(function()
			local tw = TweenService:Create(ball, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Transparency = 1
			})
			tw:Play()
			tw.Completed:Wait()
			if ball and ball.Parent then
				ball:Destroy()
			end
			giveTool()
		end)
	else
		ball:Destroy()
		giveTool()
	end
end

-- Setup Sensor Ring Basket
local function setupHoopSensor(hoopModel)
	local hoop = hoopModel:FindFirstChild("Basketball Hoop", true)
	if not hoop then return end
	local rimModel = hoop:FindFirstChild("Hoop")
	rimModel = rimModel and rimModel:FindFirstChild("MainRim")
	if not rimModel then return end

	local existingSensor = hoopModel:FindFirstChild("ScoreSensor")
	if existingSensor then existingSensor:Destroy() end

	local cf, size = rimModel:GetBoundingBox()
	local sensor = Instance.new("Part")
	sensor.Name = "ScoreSensor"
	sensor.Anchored = true
	sensor.CanCollide = false
	sensor.CanQuery = false
	sensor.CanTouch = true
	sensor.Transparency = 1
	sensor.Size = Vector3.new(size.X * 0.75, 0.4, size.Z * 0.75)
	sensor.CFrame = cf * CFrame.new(0, -size.Y * 0.5 - 0.25, 0)
	sensor.Parent = hoopModel

	sensor.Touched:Connect(function(otherPart)
		if not otherPart:GetAttribute("IsBasketball") then return end
		local ball = otherPart
		local data = activeBalls[ball]
		if not data then return end

		-- Bola harus turun dari atas melewati ring
		if ball.AssemblyLinearVelocity.Y >= 0 then return end
		if os.clock() - (data.lastScore or 0) < 1.5 then return end

		data.lastScore = os.clock()
		-- Reset timer 12 detik saat masuk ring agar player punya waktu mengambil bola
		data.throwTime = os.clock()
		ball:SetAttribute("ThrowTime", os.clock())

		awardPoints(data.player, 2)
		showScoreEffect(sensor.Position, 2)
	end)
end

-- Inisialisasi Ring Basket jika lapangan ada
local function initCourt()
	court = workspace:FindFirstChild("BasketballCourt")
	if court then
		for _, hoop in ipairs(court:GetChildren()) do
			if hoop:IsA("Model") and hoop.Name:find("BasketballHoop") then
				setupHoopSensor(hoop)
			end
		end
	end
end
initCourt()
workspace.ChildAdded:Connect(function(child)
	if child.Name == "BasketballCourt" then
		initCourt()
	end
end)

-- Handler Lempar Bola dari Client
throwRemote.OnServerEvent:Connect(function(player, power, aimDir)
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	-- Cari tool Bola Basket di Character atau Backpack
	local tool = char:FindFirstChild("Bola Basket") or (player:FindFirstChild("Backpack") and player.Backpack:FindFirstChild("Bola Basket"))
	if not tool then return end

	-- Hapus tool dari inventory saat dilempar ke dunia
	tool:Destroy()

	-- Bersihkan bola aktif milik player ini jika sebelumnya masih ada
	for b, d in pairs(activeBalls) do
		if d.player == player then
			returnBallToPlayer(player, b, false)
		end
	end

	power = math.clamp(tonumber(power) or 0.15, 0.15, 1.0)

	-- Buat MeshPart bola fisik
	local meshTemplate = ServerStorage:FindFirstChild("BasketballMeshTemplate")
	local ball
	if meshTemplate then
		ball = meshTemplate:Clone()
	else
		ball = Instance.new("Part")
		ball.Size = Vector3.new(1.2, 1.2, 1.2)
		ball.Shape = Enum.PartType.Ball
		ball.Color = Color3.fromRGB(220, 100, 30)
		ball.Material = Enum.Material.Plastic
	end

	ball.Name = "Basketball_InPlay"
	ball.CanCollide = true
	ball.Anchored = false
	ball.Massless = false
	ball.Transparency = 0
	ball:SetAttribute("IsBasketball", true)
	ball:SetAttribute("OwnerUserId", player.UserId)
	ball:SetAttribute("ThrowTime", os.clock())
	ball:SetAttribute("IsReturning", false)

	-- Posisi lempar di depan karakter
	local spawnPos = hrp.Position + (hrp.CFrame.LookVector * 1.6) + Vector3.new(0, 1.4, 0)
	ball.CFrame = CFrame.new(spawnPos)
	ball.Parent = workspace

	-- Hitung kecepatan & arah lemparan
	local look = hrp.CFrame.LookVector
	if typeof(aimDir) == "Vector3" and aimDir.Magnitude > 0.1 then
		local dot = look:Dot(Vector3.new(aimDir.X, 0, aimDir.Z).Unit)
		if dot > -0.2 then
			look = Vector3.new(aimDir.X, math.clamp(aimDir.Y, -0.2, 0.75), aimDir.Z).Unit
		end
	end

	local horizDir = Vector3.new(look.X, 0, look.Z).Unit
	if horizDir.Magnitude < 0.01 then horizDir = hrp.CFrame.LookVector end

	local speed = 36 + power * 48
	local upSpeed = 13 + power * 16
	ball.AssemblyLinearVelocity = horizDir * speed + Vector3.new(0, math.max(look.Y * speed * 0.5, 0) + upSpeed, 0)
	ball.AssemblyAngularVelocity = hrp.CFrame.RightVector * -18 -- rotasi backspin

	-- Simpan di activeBalls
	local ballData = {
		player = player,
		throwTime = os.clock(),
		lastScore = 0
	}
	activeBalls[ball] = ballData

	-- ProximityPrompt untuk mengambil bola
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PickupPrompt"
	prompt.ActionText = "Ambil Bola"
	prompt.ObjectText = "Bola Basket"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 7.5
	prompt.RequiresLineOfSight = false
	prompt.Parent = ball

	prompt.Triggered:Connect(function(triggerPlayer)
		if triggerPlayer == player then
			returnBallToPlayer(player, ball, false)
		end
	end)

	-- Sentuhan fisik (Touch) untuk mengambil bola secara otomatis setelah dilepas 0.6s
	local touchDebounce = os.clock() + 0.6
	ball.Touched:Connect(function(hit)
		if os.clock() < touchDebounce then return end
		local hitChar = hit.Parent
		local hitPlayer = Players:GetPlayerFromCharacter(hitChar)
		if hitPlayer == player then
			returnBallToPlayer(player, ball, false)
		end
	end)

	-- Watchdog 12 detik: Bola otomatis menghilang & kembali ke inventory jika ditinggal > 12 detik
	task.spawn(function()
		while ball and ball.Parent and not ball:GetAttribute("IsReturning") do
			task.wait(1)
			if not ball or not ball.Parent or ball:GetAttribute("IsReturning") then break end
			local curData = activeBalls[ball]
			if not curData then break end

			local elapsed = os.clock() - curData.throwTime
			if elapsed >= 12 then
				returnBallToPlayer(player, ball, true)
				break
			end
		end
	end)
end)

-- Pembersihan bola jatuh keluar map (Void Y < -50)
RunService.Heartbeat:Connect(function()
	for ball, data in pairs(activeBalls) do
		if ball and ball.Parent then
			if ball.Position.Y < -50 then
				returnBallToPlayer(data.player, ball, false)
			end
		else
			activeBalls[ball] = nil
		end
	end
end)

-- Pembersihan saat player keluar game
Players.PlayerRemoving:Connect(function(player)
	for ball, data in pairs(activeBalls) do
		if data.player == player then
			if ball and ball.Parent then ball:Destroy() end
			activeBalls[ball] = nil
		end
	end
end)

-- Ketika player respawn, bersihkan bola lama agar tidak dobel
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		for ball, data in pairs(activeBalls) do
			if data.player == player then
				if ball and ball.Parent then ball:Destroy() end
				activeBalls[ball] = nil
			end
		end
	end)
end)

print("🏀 [BasketballSystem] Sistem Bola Basket Inventory & Auto-Return 12 Detik Aktif!")
