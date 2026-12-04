-- =======================================================
-- JERRY STORE ULTIMATE ESP v3 — FULL FIXED
-- Fix: Highlight/Box render, Holder anti-hilang, watchdog ringan
-- =======================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

-- ==========================================
-- BERSIHKAN SISA SCRIPT SEBELUMNYA
-- ==========================================
pcall(function()
    if CoreGui:FindFirstChild("JerryESP_Folder") then CoreGui.JerryESP_Folder:Destroy() end
    if CoreGui:FindFirstChild("JerryStoreUI") then CoreGui.JerryStoreUI:Destroy() end
end)
pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        if pg:FindFirstChild("JerryESP_Folder") then pg.JerryESP_Folder:Destroy() end
        if pg:FindFirstChild("JerryStoreUI") then pg.JerryStoreUI:Destroy() end
    end
end)

-- ==========================================
-- HOLDER — FIX: CoreGui + Fallback + Watchdog
-- ==========================================
local Holder = Instance.new("Folder")
Holder.Name = "JerryESP_Folder"

local function attachHolder()
    local ok = pcall(function()
        Holder.Parent = CoreGui
    end)
    if not ok then
        local pg = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
        if pg then Holder.Parent = pg end
    end
end
attachHolder()

-- ==========================================
-- STATE
-- ==========================================
local highlightEnabled = true
local bypassEnabled = true
local activePlayers = {}

-- ==========================================
-- 1. TEMPLATE NAME TAG (KECIL + RAINBOW)
-- ==========================================
local NameTagTemplate = Instance.new("BillboardGui")
NameTagTemplate.Name = "JerryNameTag"
NameTagTemplate.Size = UDim2.new(0, 120, 0, 30)
NameTagTemplate.AlwaysOnTop = true
NameTagTemplate.StudsOffset = Vector3.new(0, 2.2, 0)
NameTagTemplate.Adornee = nil

local Tag = Instance.new("TextLabel", NameTagTemplate)
Tag.Name = "Tag"
Tag.BackgroundTransparency = 1
Tag.Size = UDim2.new(1, 0, 1, 0)
Tag.TextSize = 9
Tag.TextColor3 = Color3.fromRGB(255, 255, 255)
Tag.TextStrokeTransparency = 0.5
Tag.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
Tag.Font = Enum.Font.GothamBold
Tag.Text = "Player"

local UIGradient = Instance.new("UIGradient")
UIGradient.Name = "RainbowGradient"
UIGradient.Parent = Tag
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 128, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 128, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(128, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
})

-- ==========================================
-- 2. TEMPLATE HIGHLIGHT + BOX (DUAL SYSTEM)
-- ==========================================
local HighlightTemplate = Instance.new("Highlight")
HighlightTemplate.Name = "JerryHighlight"
HighlightTemplate.FillColor = Color3.fromRGB(255, 255, 255)
HighlightTemplate.FillTransparency = 0.6
HighlightTemplate.OutlineColor = Color3.fromRGB(255, 255, 255)
HighlightTemplate.OutlineTransparency = 0.2
HighlightTemplate.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
HighlightTemplate.Adornee = nil

local BoxTemplate = Instance.new("SelectionBox")
BoxTemplate.Name = "JerryBox"
BoxTemplate.Color3 = Color3.fromRGB(255, 255, 255)
BoxTemplate.LineThickness = 0.05
BoxTemplate.SurfaceColor3 = Color3.fromRGB(255, 255, 255)
BoxTemplate.SurfaceTransparency = 0.6
BoxTemplate.Adornee = nil

-- ==========================================
-- 3. ANIMASI RAINBOW GLOBAL
-- ==========================================
task.spawn(function()
    while task.wait(0.06) do
        for _, child in ipairs(Holder:GetChildren()) do
            if child.Name:match("_NT$") then
                local tagLabel = child:FindFirstChild("Tag")
                if tagLabel then
                    local grad = tagLabel:FindFirstChild("RainbowGradient")
                    if grad and grad.Enabled then
                        grad.Rotation = (grad.Rotation + 6) % 360
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- 4. DETEKSI MURDERER
-- ==========================================
local function detectMurderer(char, player)
    local function hasKnife(container)
        if not container then return false end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), "knife") then
                return true
            end
        end
        return false
    end
    return hasKnife(char) or hasKnife(player:FindFirstChild("Backpack"))
end

-- ==========================================
-- 5. APPLY ESP (CORE FUNCTION) — FIX: parent ke Holder
-- ==========================================
local function applyESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end

    -- ===== NAMETAG — FIX: parent ke Holder =====
    local nameTag = Holder:FindFirstChild(player.Name .. "_NT")
    if not nameTag then
        nameTag = NameTagTemplate:Clone()
        nameTag.Name = player.Name .. "_NT"
        nameTag.Parent = Holder
    end
    if nameTag.Adornee ~= head then
        nameTag.Adornee = head
    end
    nameTag.Enabled = true

    -- ===== HIGHLIGHT + BOX — FIX: parent ke Holder =====
    if highlightEnabled then
        local hlName = player.Name .. "_HL"
        local hl = Holder:FindFirstChild(hlName)
        if not hl then
            hl = HighlightTemplate:Clone()
            hl.Name = hlName
            hl.Parent = Holder
        end
        if hl.Adornee ~= char then
            hl.Adornee = char
        end

        local boxName = player.Name .. "_BOX"
        local box = Holder:FindFirstChild(boxName)
        if not box then
            box = BoxTemplate:Clone()
            box.Name = boxName
            box.Parent = Holder
        end
        local rootPart = char:FindFirstChild("HumanoidRootPart")
        if rootPart and box.Adornee ~= rootPart then
            box.Adornee = rootPart
        end
    end

    -- ===== STATUS MURDERER =====
    local isMurderer = detectMurderer(char, player)
    local tagLabel = nameTag:FindFirstChild("Tag")

    if tagLabel then
        local grad = tagLabel:FindFirstChild("RainbowGradient")
        if isMurderer then
            tagLabel.Text = player.Name .. "\n[PEMBUNUH]"
            tagLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
            if grad then grad.Enabled = false end
        else
            tagLabel.Text = player.Name
            tagLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            if grad then grad.Enabled = true end
        end
    end

    local hl = Holder:FindFirstChild(player.Name .. "_HL")
    local box = Holder:FindFirstChild(player.Name .. "_BOX")
    if isMurderer then
        if hl then
            hl.FillColor = Color3.fromRGB(255, 50, 50)
            hl.OutlineColor = Color3.fromRGB(255, 0, 0)
        end
        if box then
            box.Color3 = Color3.fromRGB(255, 50, 50)
            box.SurfaceColor3 = Color3.fromRGB(255, 50, 50)
        end
    else
        if hl then
            hl.FillColor = Color3.fromRGB(255, 255, 255)
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        end
        if box then
            box.Color3 = Color3.fromRGB(255, 255, 255)
            box.SurfaceColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

-- ==========================================
-- 6. SETUP PLAYER (EVENT-DRIVEN)
-- ==========================================
local function setupPlayer(player)
    if player == LocalPlayer then return end
    activePlayers[player] = true

    if player.Character then
        applyESP(player)
    end

    player.CharacterAdded:Connect(function(char)
        local head = char:WaitForChild("Head", 5)
        if not head then return end
        task.wait(0.1)
        applyESP(player)
    end)

    local function watchTools()
        local bp = player:FindFirstChild("Backpack")
        if bp then
            bp.ChildAdded:Connect(function() task.wait(0.1); applyESP(player) end)
            bp.ChildRemoved:Connect(function() task.wait(0.1); applyESP(player) end)
        end
        if player.Character then
            player.Character.ChildAdded:Connect(function() task.wait(0.1); applyESP(player) end)
            player.Character.ChildRemoved:Connect(function() task.wait(0.1); applyESP(player) end)
        end
    end
    watchTools()
    player.ChildAdded:Connect(function(c)
        if c.Name == "Backpack" then watchTools() end
    end)
end

for _, p in pairs(Players:GetPlayers()) do
    setupPlayer(p)
end

Players.PlayerAdded:Connect(function(p) setupPlayer(p) end)

Players.PlayerRemoving:Connect(function(p)
    activePlayers[p] = nil
    -- Hapus semua ESP milik player ini
    for _, child in ipairs(Holder:GetChildren()) do
        local playerName = child.Name:match("^(.+)_[A-Z]+$")
        if playerName == p.Name then
            child:Destroy()
        end
    end
end)

-- ==========================================
-- 7. WATCHDOG (ANTI-HILANG + FORCE REFRESH) — FIX: 1 detik
-- ==========================================
task.spawn(function()
    while task.wait(1) do
        -- Cek Holder masih ada
        if not Holder.Parent then
            attachHolder()
        end

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local char = p.Character
                local head = char:FindFirstChild("Head")
                if not head then continue end

                local nt = Holder:FindFirstChild(p.Name .. "_NT")
                if nt then
                    if nt.Adornee ~= head then nt.Adornee = head end
                    if nt.Enabled == false then nt.Enabled = true end
                else
                    applyESP(p)
                end

                if highlightEnabled then
                    local hl = Holder:FindFirstChild(p.Name .. "_HL")
                    if hl then
                        if hl.Adornee ~= char then hl.Adornee = char end
                    else
                        applyESP(p)
                    end

                    local box = Holder:FindFirstChild(p.Name .. "_BOX")
                    local rootPart = char:FindFirstChild("HumanoidRootPart")
                    if box and rootPart and box.Adornee ~= rootPart then
                        box.Adornee = rootPart
                    end
                end
            end
        end

        -- Cleanup yatim
        for _, child in ipairs(Holder:GetChildren()) do
            local playerName = child.Name:match("^(.+)_[A-Z]+$")
            if playerName and not Players:FindFirstChild(playerName) then
                child:Destroy()
            end
        end
    end
end)

-- ==========================================
-- 8. UI MENU
-- ==========================================
local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JerryStoreUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local uiParented = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not uiParented then
    ScreenGui.Parent = PlayerGui
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 180, 0, 130)
MainFrame.Position = UDim2.new(0.5, -90, 0.1, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 6)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(100, 100, 100)
MainStroke.Thickness = 1

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 35)
Header.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Header.BorderSizePixel = 0
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 6)

local HeaderStroke = Instance.new("UIStroke", Header)
HeaderStroke.Color = Color3.fromRGB(255, 215, 0)
HeaderStroke.Thickness = 1
HeaderStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -30, 1, 0)
Title.Position = UDim2.new(0, 8, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "👑 Bye JRY 👑 | JERRY"
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 20, 0, 20)
CloseBtn.Position = UDim2.new(1, -25, 0, 7)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "-"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 4)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -35)
Content.Position = UDim2.new(0, 0, 0, 35)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

local EspToggle = Instance.new("TextButton")
EspToggle.Size = UDim2.new(0.9, 0, 0, 30)
EspToggle.Position = UDim2.new(0.05, 0, 0, 5)
EspToggle.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
EspToggle.Text = "ESP Highlight: ON"
EspToggle.TextColor3 = Color3.fromRGB(0, 255, 0)
EspToggle.Font = Enum.Font.GothamSemibold
EspToggle.TextSize = 10
EspToggle.Parent = Content
Instance.new("UICorner", EspToggle).CornerRadius = UDim.new(0, 4)
local EspStroke = Instance.new("UIStroke", EspToggle)
EspStroke.Color = Color3.fromRGB(0, 255, 0)
EspStroke.Thickness = 1

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0.9, 0, 0, 30)
ToggleBtn.Position = UDim2.new(0.05, 0, 0, 42)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ToggleBtn.Text = "Bypass Screen: ON"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
ToggleBtn.Font = Enum.Font.GothamSemibold
ToggleBtn.TextSize = 10
ToggleBtn.Parent = Content
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 4)
local BtnStroke = Instance.new("UIStroke", ToggleBtn)
BtnStroke.Color = Color3.fromRGB(0, 255, 0)
BtnStroke.Thickness = 1

-- ==========================================
-- 9. ANTI-BANDEL SCREEN
-- ==========================================
local BLACKLIST = {"ramalkan", "seseorang telah dibunuh", "prediksi dibuka"}

local function shouldHide(text)
    text = string.lower(text)
    for _, kw in ipairs(BLACKLIST) do
        if string.find(text, kw) then return true end
    end
    return false
end

local function hideContainer(desc, gui)
    local container = desc.Parent
    while container and container.Parent and container.Parent ~= gui do
        container = container.Parent
    end
    if container and container:IsA("GuiObject") then
        if container.Position.X.Scale > -1 then
            container.Visible = false
            container.Position = UDim2.new(-10, 0, -10, 0)
        end
    end
end

task.spawn(function()
    while task.wait(0.15) do
        if not bypassEnabled then continue end
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if not pg then continue end
        for _, gui in pairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "JerryStoreUI" then
                for _, desc in pairs(gui:GetDescendants()) do
                    if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                        if shouldHide(desc.Text) then
                            hideContainer(desc, gui)
                        end
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- 10. EVENT HANDLERS UI
-- ==========================================
EspToggle.MouseButton1Click:Connect(function()
    highlightEnabled = not highlightEnabled
    if highlightEnabled then
        EspToggle.Text = "ESP Highlight: ON"
        EspToggle.TextColor3 = Color3.fromRGB(0, 255, 0)
        EspStroke.Color = Color3.fromRGB(0, 255, 0)
        for _, p in pairs(Players:GetPlayers()) do applyESP(p) end
    else
        EspToggle.Text = "ESP Highlight: OFF"
        EspToggle.TextColor3 = Color3.fromRGB(255, 50, 50)
        EspStroke.Color = Color3.fromRGB(255, 50, 50)
        -- Hapus semua HL & BOX
        for _, child in ipairs(Holder:GetChildren()) do
            if child:IsA("Highlight") or child:IsA("SelectionBox") then
                child:Destroy()
            end
        end
    end
end)

ToggleBtn.MouseButton1Click:Connect(function()
    bypassEnabled = not bypassEnabled
    if bypassEnabled then
        ToggleBtn.Text = "Bypass Screen: ON"
        ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
        BtnStroke.Color = Color3.fromRGB(0, 255, 0)
    else
        ToggleBtn.Text = "Bypass Screen: OFF"
        ToggleBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
        BtnStroke.Color = Color3.fromRGB(255, 50, 50)
    end
end)

local isMinimized = false
local isAnimating = false
CloseBtn.MouseButton1Click:Connect(function()
    if isAnimating then return end
    isAnimating = true
    isMinimized = not isMinimized
    if isMinimized then
        Content.Visible = false
        MainFrame:TweenSize(UDim2.new(0, 180, 0, 35), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
        CloseBtn.Text = "+"
        CloseBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
    else
        MainFrame:TweenSize(UDim2.new(0, 180, 0, 130), Enum.EasingDirection.Out, Enum.EasingStyle.Quart, 0.2, true)
        Content.Visible = true
        CloseBtn.Text = "-"
        CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
    task.wait(0.25)
    isAnimating = false
end)

-- ==========================================
-- 11. CLEANUP TEMPLATE
-- ==========================================
NameTagTemplate.Parent = nil
HighlightTemplate.Parent = nil
BoxTemplate.Parent = nil

print("[Jerry Store v3] ESP Loaded ✅ | Kecil + Rainbow + Dual Highlight/Box")
print("[Jerry Store v3] FIX: Highlight render ✅ | Holder anti-hilang ✅ | Watchdog ringan ✅")
