-- InventoryUI LocalScript
-- UI Inventori / Action Dock modern & elegan persis seperti foto referensi Tanpanama
-- Konfigurasi Terbaru:
-- 1. Default saat masuk game: Inventori TER-HIDE (hanya icon tas di tengah bawah).
-- 2. Warna default tombol tas ter-hide SAMA DENGAN saat inventori dibuka (Charcoal gelap transparan).
-- 3. Ketika kursor diarahkan (hover) atau ditekan/disentuh (mobile touch), tombol tas berubah warna menjadi MERAH.
--    Ketika kursor keluar, warna kembali normal seperti tema dock.
-- 4. Klik/tap tombol tas untuk membuka inventori (expand animation).
-- 5. Hotkey 1, 2, 3, 4 TERKUNCI saat inventori tertutup, HANYA BISA ditekan ketika inventori DIBUKA.
-- 6. Klik icon mata (👁) untuk menutup/meringkas kembali ke tombol tas (collapse animation).

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local afkRemote = ReplicatedStorage:WaitForChild("ToggleAFKRemote", 10)

-- Nonaktifkan backpack default bawaan Roblox
pcall(function()
    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

-- Hapus GUI lama jika ada
local oldGui = playerGui:FindFirstChild("ModernInventoryGui")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ModernInventoryGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = false
screenGui.Parent = playerGui

-- Dimensi Dock Normal & Collapsed
local EXPANDED_WIDTH = 380
local DOCK_HEIGHT = 56
local COLLAPSED_SIZE = 52

-- Palet Warna Tema Dock Normal (Charcoal gelap transparan)
local COLOR_DOCK_BG      = Color3.fromRGB(22, 24, 30)
local COLOR_DOCK_STROKE  = Color3.fromRGB(75, 80, 95)
local COLOR_BTN_BG       = Color3.fromRGB(42, 45, 54)
local COLOR_BTN_STROKE   = Color3.fromRGB(70, 75, 88)

-- Palet Warna Merah (Saat Hover di PC / Ditekan di Mobile)
local COLOR_RED_DOCK_BG     = Color3.fromRGB(180, 30, 40)
local COLOR_RED_DOCK_STROKE = Color3.fromRGB(255, 80, 95)
local COLOR_RED_BTN         = Color3.fromRGB(225, 40, 52)
local COLOR_RED_STROKE      = Color3.fromRGB(255, 95, 110)

-- Kontainer Utama (Dock Frame) - Default: COLLAPSED & WARNA TEMA DOCK NORMAL
local dock = Instance.new("Frame")
dock.Name = "ActionDock"
dock.AnchorPoint = Vector2.new(0.5, 1)
dock.Position = UDim2.new(0.5, 0, 1, -16)
dock.Size = UDim2.new(0, COLLAPSED_SIZE, 0, COLLAPSED_SIZE)
dock.BackgroundColor3 = COLOR_DOCK_BG
dock.BackgroundTransparency = 0.35
dock.BorderSizePixel = 0
dock.ClipsDescendants = false
dock.Parent = screenGui

local dockCorner = Instance.new("UICorner")
dockCorner.CornerRadius = UDim.new(0, 16)
dockCorner.Parent = dock

local dockStroke = Instance.new("UIStroke")
dockStroke.Name = "DockStroke"
dockStroke.Color = COLOR_DOCK_STROKE
dockStroke.Thickness = 1.2
dockStroke.Transparency = 0.55
dockStroke.Parent = dock

-- Container untuk tombol-tombol saat Expanded - Default: Hidden
local buttonsContainer = Instance.new("Frame")
buttonsContainer.Name = "ButtonsContainer"
buttonsContainer.Size = UDim2.new(1, 0, 1, 0)
buttonsContainer.BackgroundTransparency = 1
buttonsContainer.ClipsDescendants = true
buttonsContainer.Visible = false
buttonsContainer.Parent = dock

local dockPadding = Instance.new("UIPadding")
dockPadding.PaddingTop = UDim.new(0, 6)
dockPadding.PaddingBottom = UDim.new(0, 6)
dockPadding.PaddingLeft = UDim.new(0, 8)
dockPadding.PaddingRight = UDim.new(0, 8)
dockPadding.Parent = buttonsContainer

local dockLayout = Instance.new("UIListLayout")
dockLayout.FillDirection = Enum.FillDirection.Horizontal
dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
dockLayout.Padding = UDim.new(0, 7)
dockLayout.SortOrder = Enum.SortOrder.LayoutOrder
dockLayout.Parent = buttonsContainer

-- Tombol Tas saat Ter-hide - Default: WARNA TEMA DOCK NORMAL (Charcoal)
local redBagBtn = Instance.new("TextButton")
redBagBtn.Name = "RedBagButton"
redBagBtn.AnchorPoint = Vector2.new(0.5, 0.5)
redBagBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
redBagBtn.Size = UDim2.new(0, 42, 0, 42)
redBagBtn.BackgroundColor3 = COLOR_BTN_BG
redBagBtn.BackgroundTransparency = 0.35
redBagBtn.BorderSizePixel = 0
redBagBtn.AutoButtonColor = false
redBagBtn.Text = ""
redBagBtn.Visible = true
redBagBtn.ZIndex = 5
redBagBtn.Parent = dock

local redBagCorner = Instance.new("UICorner")
redBagCorner.CornerRadius = UDim.new(0, 12)
redBagCorner.Parent = redBagBtn

local redBagStroke = Instance.new("UIStroke")
redBagStroke.Name = "RedStroke"
redBagStroke.Color = COLOR_BTN_STROKE
redBagStroke.Thickness = 1.2
redBagStroke.Transparency = 0.65
redBagStroke.Parent = redBagBtn

local redBagIcon = Instance.new("TextLabel")
redBagIcon.Name = "BagIcon"
redBagIcon.Size = UDim2.new(1, 0, 1, 0)
redBagIcon.BackgroundTransparency = 1
redBagIcon.Text = "🎒"
redBagIcon.TextSize = 22
redBagIcon.TextColor3 = Color3.fromRGB(240, 240, 245)
redBagIcon.Font = Enum.Font.GothamBold
redBagIcon.Parent = redBagBtn

-- Status Collapse
local isCollapsed = true
local isAnimating = false

-- Fungsi Transisi Warna Merah (Hover PC / Tekan Mobile)
local function setRedState(active)
    if not isCollapsed or isAnimating then return end

    if active then
        -- Berubah menjadi MERAH
        TweenService:Create(dock, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = COLOR_RED_DOCK_BG,
            BackgroundTransparency = 0.15
        }):Play()
        dockStroke.Color = COLOR_RED_DOCK_STROKE
        dockStroke.Transparency = 0.3

        TweenService:Create(redBagBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 46, 0, 46),
            BackgroundColor3 = COLOR_RED_BTN,
            BackgroundTransparency = 0.1
        }):Play()
        redBagStroke.Color = COLOR_RED_STROKE
        redBagStroke.Transparency = 0.2
        redBagIcon.TextColor3 = Color3.fromRGB(255, 245, 245)
    else
        -- Kembali ke WARNA NORMAL TEMA DOCK
        TweenService:Create(dock, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = COLOR_DOCK_BG,
            BackgroundTransparency = 0.35
        }):Play()
        dockStroke.Color = COLOR_DOCK_STROKE
        dockStroke.Transparency = 0.55

        TweenService:Create(redBagBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 42, 0, 42),
            BackgroundColor3 = COLOR_BTN_BG,
            BackgroundTransparency = 0.35
        }):Play()
        redBagStroke.Color = COLOR_BTN_STROKE
        redBagStroke.Transparency = 0.65
        redBagIcon.TextColor3 = Color3.fromRGB(240, 240, 245)
    end
end

-- Hover pada PC
redBagBtn.MouseEnter:Connect(function()
    setRedState(true)
end)
redBagBtn.MouseLeave:Connect(function()
    setRedState(false)
end)

-- Tekan / Sentuh pada Mobile (atau mouse down)
redBagBtn.MouseButton1Down:Connect(function()
    setRedState(true)
end)

redBagBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        setRedState(true)
    end
end)

redBagBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        -- Jika tidak diklik/lepas di luar
        if not isAnimating then
            setRedState(false)
        end
    end
end)

-- Helper untuk membuat tombol dock biasa
local allDockButtons = {}
local function createDockButton(name, layoutOrder, iconText, isTextLabel)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.LayoutOrder = layoutOrder
    btn.Size = UDim2.new(0, 0, 0, 0)
    btn.BackgroundColor3 = COLOR_BTN_BG
    btn.BackgroundTransparency = 0.35
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.Parent = buttonsContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Name = "BorderStroke"
    stroke.Color = COLOR_BTN_STROKE
    stroke.Thickness = 1
    stroke.Transparency = 0.65
    stroke.Parent = btn

    local icon = Instance.new("TextLabel")
    icon.Name = "Icon"
    icon.Size = UDim2.new(1, 0, 1, 0)
    icon.BackgroundTransparency = 1
    icon.Text = iconText
    icon.TextColor3 = Color3.fromRGB(240, 240, 245)
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = isTextLabel and 13 or 20
    icon.Parent = btn

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundTransparency = 0.15,
            BackgroundColor3 = Color3.fromRGB(55, 60, 72)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        if not btn:GetAttribute("IsActive") then
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundTransparency = 0.35,
                BackgroundColor3 = COLOR_BTN_BG
            }):Play()
        end
    end)

    table.insert(allDockButtons, btn)
    return btn, icon, stroke
end

-- 1. Tombol Backpack (🎒)
local backpackBtn, _, _ = createDockButton("BtnBackpack", 1, "🎒", false)
-- 2. Tombol Mata (👁) untuk Hide / Collapse ke tengah
local eyeBtn, _, _ = createDockButton("BtnEye", 2, "👁", false)
-- 3. Tombol AFK
local afkBtn, afkLabel, afkStroke = createDockButton("BtnAFK", 3, "AFK", true)

-- Separator tipis
local sep = Instance.new("Frame")
sep.Name = "Separator"
sep.LayoutOrder = 4
sep.Size = UDim2.new(0, 0, 0, 0)
sep.BackgroundColor3 = Color3.fromRGB(75, 80, 95)
sep.BackgroundTransparency = 0.65
sep.BorderSizePixel = 0
sep.Parent = buttonsContainer
table.insert(allDockButtons, sep)

-- Tool Slots (Bola Basket, Balon, Dual Glowstick, Papan Kayu)
local TOOL_CONFIGS = {
    { toolName = "Bola Basket", key = "1", icon = "🏀", order = 5, hotkeyCode = Enum.KeyCode.One, keypadCode = Enum.KeyCode.KeypadOne },
    { toolName = "Balon", key = "2", icon = "🎈", order = 6, hotkeyCode = Enum.KeyCode.Two, keypadCode = Enum.KeyCode.KeypadTwo },
    { toolName = "Dual Glowstick", key = "3", icon = "✨", order = 7, hotkeyCode = Enum.KeyCode.Three, keypadCode = Enum.KeyCode.KeypadThree },
    { toolName = "Papan Kayu Custom", key = "4", icon = "📋", order = 8, hotkeyCode = Enum.KeyCode.Four, keypadCode = Enum.KeyCode.KeypadFour },
}

local toolButtons = {}

for _, cfg in ipairs(TOOL_CONFIGS) do
    local btn, icon, stroke = createDockButton("Slot_" .. cfg.toolName, cfg.order, cfg.icon, false)

    local badge = Instance.new("TextLabel")
    badge.Name = "HotkeyBadge"
    badge.Size = UDim2.new(0, 14, 0, 14)
    badge.Position = UDim2.new(1, -15, 1, -15)
    badge.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    badge.BackgroundTransparency = 0.4
    badge.Text = cfg.key
    badge.TextColor3 = Color3.fromRGB(180, 185, 200)
    badge.Font = Enum.Font.GothamBold
    badge.TextSize = 10
    badge.Parent = btn

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 4)
    badgeCorner.Parent = badge

    toolButtons[cfg.toolName] = {
        button = btn,
        stroke = stroke,
        config = cfg
    }
end

-- ================= ANIMASI BERKUMPUL KE TENGAH (COLLAPSE & EXPAND) =================
local function collapseInventory()
    if isAnimating or isCollapsed then return end
    isAnimating = true
    isCollapsed = true

    local drawer = screenGui:FindFirstChild("BackpackDrawer")
    if drawer then drawer.Visible = false end

    -- 1. Animasi tombol-tombol berkumpul ke tengah & mengecil
    for _, btn in ipairs(allDockButtons) do
        TweenService:Create(btn, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 0)
        }):Play()
    end

    -- 2. Animasi kontainer dock mengecil kembali ke warna normal dock (Charcoal)
    local dockTween = TweenService:Create(dock, TweenInfo.new(0.28, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
        Size = UDim2.new(0, COLLAPSED_SIZE, 0, COLLAPSED_SIZE),
        BackgroundColor3 = COLOR_DOCK_BG,
        BackgroundTransparency = 0.35
    })
    dockStroke.Color = COLOR_DOCK_STROKE
    dockStroke.Transparency = 0.55
    dockTween:Play()

    dockTween.Completed:Wait()

    buttonsContainer.Visible = false

    -- 3. Munculkan tombol tas dalam warna normal tema dock
    redBagBtn.Size = UDim2.new(0, 0, 0, 0)
    redBagBtn.BackgroundColor3 = COLOR_BTN_BG
    redBagBtn.BackgroundTransparency = 0.35
    redBagStroke.Color = COLOR_BTN_STROKE
    redBagStroke.Transparency = 0.65
    redBagIcon.TextColor3 = Color3.fromRGB(240, 240, 245)
    redBagBtn.Visible = true

    TweenService:Create(redBagBtn, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 42, 0, 42)
    }):Play()

    task.wait(0.25)
    isAnimating = false
end

local function expandInventory()
    if isAnimating or not isCollapsed then return end
    isAnimating = true
    isCollapsed = false

    -- 1. Tombol tas mengecil
    local shrinkTween = TweenService:Create(redBagBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0)
    })
    shrinkTween:Play()
    shrinkTween.Completed:Wait()
    redBagBtn.Visible = false

    buttonsContainer.Visible = true

    -- 2. Dock mengembang kembali ke ukuran penuh dengan warna tema dock normal
    local dockExpand = TweenService:Create(dock, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, EXPANDED_WIDTH, 0, DOCK_HEIGHT),
        BackgroundColor3 = COLOR_DOCK_BG,
        BackgroundTransparency = 0.35
    })
    dockStroke.Color = COLOR_DOCK_STROKE
    dockStroke.Transparency = 0.55
    dockExpand:Play()

    -- 3. Tombol-tombol menyebar keluar dari tengah ke ukuran normal
    for _, btn in ipairs(allDockButtons) do
        if btn.Name == "Separator" then
            TweenService:Create(btn, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 1, 0, 28)
            }):Play()
        else
            TweenService:Create(btn, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 44, 0, 44)
            }):Play()
        end
    end

    dockExpand.Completed:Wait()
    isAnimating = false
end

-- BindableEvent untuk memicu Collapse/Expand
local toggleCollapseEvent = Instance.new("BindableEvent")
toggleCollapseEvent.Name = "ToggleCollapseEvent"
toggleCollapseEvent.Parent = screenGui

toggleCollapseEvent.Event:Connect(function(action)
    if action == "collapse" or (action == nil and not isCollapsed) then
        collapseInventory()
    elseif action == "expand" or (action == nil and isCollapsed) then
        expandInventory()
    end
end)

-- Hubungkan tombol Mata (👁) -> Collapse
eyeBtn.MouseButton1Click:Connect(function()
    toggleCollapseEvent:Fire("collapse")
end)

-- Hubungkan tombol Tas -> Berubah merah sejenak lalu Expand
redBagBtn.MouseButton1Click:Connect(function()
    setRedState(true)
    task.wait(0.08)
    toggleCollapseEvent:Fire("expand")
end)

-- ================= LOGIKA TOOL EQUIP & BACKPACK =================
local lastGlowstickClickTime = 0

local function toggleEquipTool(toolName, forceUnequip)
    if isCollapsed then return end

    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local equippedTool = char:FindFirstChild(toolName)
    if equippedTool then
        if toolName == "Dual Glowstick" and not forceUnequip then
            local now = tick()
            -- Double tap cepat (<0.3s) unequip, tap biasa / tekan berkala berganti warna
            if now - lastGlowstickClickTime < 0.3 then
                lastGlowstickClickTime = 0
                equippedTool.Parent = player:WaitForChild("Backpack")
                return
            end
            lastGlowstickClickTime = now
            local remote = equippedTool:FindFirstChild("ChangeColor")
            if remote then
                remote:FireServer()
                return
            end
        end
        equippedTool.Parent = player:WaitForChild("Backpack")
    else
        local bp = player:WaitForChild("Backpack")
        local t = bp:FindFirstChild(toolName)
        if t then
            hum:UnequipTools()
            t.Parent = char
        end
    end
end

local function updateToolActiveStates()
    local char = player.Character
    for toolName, data in pairs(toolButtons) do
        local isEquipped = char and char:FindFirstChild(toolName) ~= nil
        data.button:SetAttribute("IsActive", isEquipped)
        if isEquipped then
            TweenService:Create(data.button, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(48, 55, 75),
                BackgroundTransparency = 0.1
            }):Play()
            data.stroke.Color = Color3.fromRGB(0, 230, 255)
            data.stroke.Thickness = 1.8
            data.stroke.Transparency = 0.1
        else
            TweenService:Create(data.button, TweenInfo.new(0.2), {
                BackgroundColor3 = COLOR_BTN_BG,
                BackgroundTransparency = 0.35
            }):Play()
            data.stroke.Color = COLOR_BTN_STROKE
            data.stroke.Thickness = 1
            data.stroke.Transparency = 0.65
        end
    end
end

for toolName, data in pairs(toolButtons) do
    data.button.MouseButton1Click:Connect(function()
        toggleEquipTool(toolName)
    end)
end

-- Hubungkan tombol AFK
local isAFKActive = false
afkBtn.MouseButton1Click:Connect(function()
    if isCollapsed then return end
    isAFKActive = not isAFKActive
    afkBtn:SetAttribute("IsActive", isAFKActive)
    if isAFKActive then
        afkBtn.BackgroundColor3 = Color3.fromRGB(60, 48, 25)
        afkStroke.Color = Color3.fromRGB(255, 185, 30)
        afkStroke.Thickness = 1.8
        afkStroke.Transparency = 0.1
        afkLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
    else
        afkBtn.BackgroundColor3 = COLOR_BTN_BG
        afkStroke.Color = COLOR_BTN_STROKE
        afkStroke.Thickness = 1
        afkStroke.Transparency = 0.65
        afkLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
    end

    if afkRemote then
        afkRemote:FireServer()
    end
end)

-- Panel Drawer Backpack
local bpPanel = Instance.new("Frame")
bpPanel.Name = "BackpackDrawer"
bpPanel.AnchorPoint = Vector2.new(0.5, 1)
bpPanel.Position = UDim2.new(0.5, 0, 1, -74)
bpPanel.Size = UDim2.new(0, 320, 0, 160)
bpPanel.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
bpPanel.BackgroundTransparency = 0.25
bpPanel.Visible = false
bpPanel.Parent = screenGui

local bpCorner = Instance.new("UICorner")
bpCorner.CornerRadius = UDim.new(0, 14)
bpCorner.Parent = bpPanel

local bpStroke = Instance.new("UIStroke")
bpStroke.Color = Color3.fromRGB(70, 75, 90)
bpStroke.Thickness = 1.2
bpStroke.Transparency = 0.5
bpStroke.Parent = bpPanel

local bpTitle = Instance.new("TextLabel")
bpTitle.Size = UDim2.new(1, 0, 0, 30)
bpTitle.BackgroundTransparency = 1
bpTitle.Text = "🎒 INVENTORY ITEMS"
bpTitle.Font = Enum.Font.GothamBold
bpTitle.TextSize = 13
bpTitle.TextColor3 = Color3.fromRGB(220, 225, 240)
bpTitle.Parent = bpPanel

local bpScroll = Instance.new("ScrollingFrame")
bpScroll.Size = UDim2.new(1, -20, 1, -40)
bpScroll.Position = UDim2.new(0, 10, 0, 32)
bpScroll.BackgroundTransparency = 1
bpScroll.ScrollBarThickness = 4
bpScroll.Parent = bpPanel

local bpLayout = Instance.new("UIGridLayout")
bpLayout.CellSize = UDim2.new(0, 52, 0, 52)
bpLayout.CellPadding = UDim2.new(0, 8, 0, 8)
bpLayout.Parent = bpScroll

local function refreshBackpackDrawer()
    for _, c in ipairs(bpScroll:GetChildren()) do
        if c:IsA("GuiObject") then c:Destroy() end
    end

    local allTools = {}
    local bp = player:FindFirstChild("Backpack")
    local char = player.Character

    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then table.insert(allTools, { tool = t, equipped = false }) end
        end
    end
    if char then
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") then table.insert(allTools, { tool = t, equipped = true }) end
        end
    end

    for _, entry in ipairs(allTools) do
        local tBtn = Instance.new("TextButton")
        tBtn.Size = UDim2.new(0, 52, 0, 52)
        tBtn.BackgroundColor3 = entry.equipped and Color3.fromRGB(40, 60, 85) or Color3.fromRGB(35, 38, 48)
        tBtn.BackgroundTransparency = 0.3
        tBtn.Text = entry.tool.Name
        tBtn.TextSize = 9
        tBtn.TextColor3 = Color3.fromRGB(240, 240, 245)
        tBtn.Font = Enum.Font.GothamBold
        tBtn.TextWrapped = true
        tBtn.Parent = bpScroll

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 8)
        c.Parent = tBtn

        local s = Instance.new("UIStroke")
        s.Color = entry.equipped and Color3.fromRGB(0, 220, 255) or Color3.fromRGB(65, 70, 82)
        s.Thickness = 1
        s.Parent = tBtn

        tBtn.MouseButton1Click:Connect(function()
            toggleEquipTool(entry.tool.Name)
            task.wait(0.1)
            refreshBackpackDrawer()
        end)
    end
end

backpackBtn.MouseButton1Click:Connect(function()
    if isCollapsed then return end
    bpPanel.Visible = not bpPanel.Visible
    if bpPanel.Visible then
        refreshBackpackDrawer()
    end
end)

-- Hubungkan Hotkey Keyboard (1, 2, 3, 4 & Numpad 1, 2, 3, 4)
-- Hotkey TERKUNCI saat inventori tertutup (isCollapsed == true).
-- Hotkey HANYA BISA ditekan ketika inventori sudah DIBUKA (isCollapsed == false).
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if UserInputService:GetFocusedTextBox() then return end

    if isCollapsed then return end

    if input.KeyCode == Enum.KeyCode.Zero or input.KeyCode == Enum.KeyCode.KeypadZero or input.KeyCode == Enum.KeyCode.Backspace then
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:UnequipTools()
        end
        return
    end

    for _, cfg in ipairs(TOOL_CONFIGS) do
        if input.KeyCode == cfg.hotkeyCode or (cfg.keypadCode and input.KeyCode == cfg.keypadCode) then
            toggleEquipTool(cfg.toolName)
            break
        end
    end
end)

-- Sinkronisasi status equipped saat karakter berganti tool
local function hookCharacter(char)
    char.ChildAdded:Connect(function(c)
        if c:IsA("Tool") then
            updateToolActiveStates()
        end
    end)
    char.ChildRemoved:Connect(function(c)
        if c:IsA("Tool") then
            updateToolActiveStates()
        end
    end)
    updateToolActiveStates()
end

if player.Character then
    hookCharacter(player.Character)
end
player.CharacterAdded:Connect(hookCharacter)

local bp = player:WaitForChild("Backpack")
bp.ChildAdded:Connect(updateToolActiveStates)
bp.ChildRemoved:Connect(updateToolActiveStates)

updateToolActiveStates()
