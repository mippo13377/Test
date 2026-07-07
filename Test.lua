-- ============================================
-- 🧠 STEAL A BRAINROT HUB — ПОЛНАЯ ВЕРСИЯ
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")
local Workspace = workspace
local HttpService = game:GetService("HttpService")

-- ============================================
-- НАСТРОЙКИ
-- ============================================
local Settings = {
    ESP = {
        Enabled = false,
        Player = false,
        Brainrot = false,
        Timer = false,
        XRay = false
    },
    Combat = {
        Aimbot = false,
        Range = 100,
        AllowFriend = false
    },
    Movement = {
        Fly = false,
        Speed = false,
        Unwalk = false,
        AntiRagdoll = false,
        InfinityJump = false,
        Noclip = false
    },
    Farm = {
        AutoGrab = false,
        InstantSteal = false
    },
    Booster = {
        Enabled = false
    },
    UI = {
        Fov = 70,
        FpsBoost = false,
        AntiLag = false
    },
    AP = {
        Spam = false
    },
    Server = {
        Panel = false
    }
}

-- ============================================
-- БЕЛЫЙ СПИСОК ДРУЗЕЙ
-- ============================================
local FriendList = {}

-- ============================================
-- ESP СИСТЕМА
-- ============================================
local ESPObjects = {}

local function CreateESP(player)
    if ESPObjects[player] then return end
    local char = player.Character
    if not char then return end
    
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.FillTransparency = 0.3
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = char
    highlight.Parent = char
    
    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.new(0, 200, 0, 50)
    gui.StudsOffset = Vector3.new(0, 3.5, 0)
    gui.AlwaysOnTop = true
    gui.Parent = char
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "0М"
    label.TextColor3 = Color3.fromRGB(255, 255, 0)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui
    
    ESPObjects[player] = {Highlight = highlight, Gui = gui, Label = label, Char = char}
end

local function UpdateESP()
    if not Settings.ESP.Enabled then
        for _, v in pairs(ESPObjects) do
            if v.Highlight then v.Highlight.Enabled = false end
            if v.Gui then v.Gui.Enabled = false end
        end
        return
    end
    
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        for _, v in pairs(ESPObjects) do
            if v.Highlight then v.Highlight.Enabled = false end
            if v.Gui then v.Gui.Enabled = false end
        end
        return
    end
    
    local myPos = myRoot.Position
    
    for player, data in pairs(ESPObjects) do
        if not player.Character or not player.Character.Parent then
            data.Highlight:Destroy()
            data.Gui:Destroy()
            ESPObjects[player] = nil
            continue
        end
        
        if data.Char ~= player.Character then
            data.Highlight.Adornee = player.Character
            data.Char = player.Character
        end
        
        local root = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Head")
        if not root then
            data.Highlight.Enabled = false
            data.Gui.Enabled = false
            continue
        end
        
        local dist = (myPos - root.Position).Magnitude
        local color = dist < 30 and Color3.fromRGB(255,0,0) or dist < 80 and Color3.fromRGB(255,165,0) or dist < 150 and Color3.fromRGB(255,255,0) or Color3.fromRGB(0,255,0)
        
        -- Проверка друзей
        local isEnemy = true
        if Settings.Combat.AllowFriend then
            for _, friend in pairs(FriendList) do
                if player.Name:lower() == friend then isEnemy = false break end
            end
        end
        data.Highlight.FillColor = isEnemy and color or Color3.fromRGB(0, 100, 255)
        data.Highlight.Enabled = true
        data.Label.Text = string.format("%.0fМ", dist)
        data.Label.TextColor3 = color
        data.Gui.Enabled = true
    end
end

-- ============================================
-- AIMBOT
-- ============================================
local function GetClosestPlayer()
    local closest = nil
    local closestDist = Settings.Combat.Range
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LP then continue end
        if not player.Character then continue end
        
        if Settings.Combat.AllowFriend then
            local isFriend = false
            for _, friend in pairs(FriendList) do
                if player.Name:lower() == friend then isFriend = true break end
            end
            if isFriend then continue end
        end
        
        local head = player.Character:FindFirstChild("Head")
        if not head then continue end
        
        local dist = (myRoot.Position - head.Position).Magnitude
        if dist < closestDist then
            closest = player
            closestDist = dist
        end
    end
    return closest
end

-- ============================================
-- FLY
-- ============================================
local FlyBV = nil

local function ToggleFly()
    Settings.Movement.Fly = not Settings.Movement.Fly
    if Settings.Movement.Fly then
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if root then
            FlyBV = Instance.new("BodyVelocity")
            FlyBV.MaxForce = Vector3.new(100000, 100000, 100000)
            FlyBV.Parent = root
        end
    else
        if FlyBV then FlyBV:Destroy() FlyBV = nil end
    end
end

-- ============================================
-- SPEED
-- ============================================
local function ToggleSpeed()
    Settings.Movement.Speed = not Settings.Movement.Speed
    local h = LP.Character and LP.Character:FindFirstChild("Humanoid")
    if h then
        h.WalkSpeed = Settings.Movement.Speed and 50 or 16
    end
end

-- ============================================
-- UNWALK
-- ============================================
local function ToggleUnwalk()
    Settings.Movement.Unwalk = not Settings.Movement.Unwalk
    local h = LP.Character and LP.Character:FindFirstChild("Humanoid")
    if h then
        h.WalkSpeed = Settings.Movement.Unwalk and 0 or 16
    end
end

-- ============================================
-- NOCLIP
-- ============================================
local function ToggleNoclip()
    Settings.Movement.Noclip = not Settings.Movement.Noclip
end

-- ============================================
-- INFINITY JUMP
-- ============================================
local function ToggleInfinityJump()
    Settings.Movement.InfinityJump = not Settings.Movement.InfinityJump
end

-- ============================================
-- ANTI RAGDOLL
-- ============================================
local function ToggleAntiRagdoll()
    Settings.Movement.AntiRagdoll = not Settings.Movement.AntiRagdoll
end

-- ============================================
-- AUTO GRAB / INSTANT STEAL
-- ============================================
local function ToggleAutoGrab()
    Settings.Farm.AutoGrab = not Settings.Farm.AutoGrab
end

local function ToggleInstantSteal()
    Settings.Farm.InstantSteal = not Settings.Farm.InstantSteal
end

-- ============================================
-- AP SPAM
-- ============================================
local function ToggleAPSpam()
    Settings.AP.Spam = not Settings.AP.Spam
end

-- ============================================
-- XRAY
-- ============================================
local function ToggleXRay()
    Settings.ESP.XRay = not Settings.ESP.XRay
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v:FindFirstChild("Humanoid") then
            v.Transparency = Settings.ESP.XRay and 0.5 or 1
        end
    end
end

-- ============================================
-- FPS BOOST / ANTI LAG
-- ============================================
local function ToggleFpsBoost()
    Settings.UI.FpsBoost = not Settings.UI.FpsBoost
    if Settings.UI.FpsBoost then
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("Part") then v.Material = Enum.Material.SmoothPlastic end
        end
        Workspace.GlobalWind = 0
        Workspace.Gravity = 150
    else
        Workspace.Gravity = 196.2
    end
end

local function ToggleAntiLag()
    Settings.UI.AntiLag = not Settings.UI.AntiLag
    if Settings.UI.AntiLag then
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
    end
end

-- ============================================
-- ГЛАВНОЕ МЕНЮ
-- ============================================
local menuOpen = false

local function CreateHub()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "StealBrainrotHub"
    screenGui.Parent = CoreGui
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 600, 0, 650)
    mainFrame.Position = UDim2.new(0.5, -300, 0.5, -325)
    mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
    mainFrame.BackgroundTransparency = 0.1
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.fromRGB(200, 0, 0)
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui
    
    -- Заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
    title.Text = "🧠 STEAL A BRAINROT HUB"
    title.TextColor3 = Color3.fromRGB(255, 50, 50)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 40, 0, 35)
    closeBtn.Position = UDim2.new(1, -45, 0, 8)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = mainFrame
    closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() menuOpen = false end)
    
    -- Вкладки
    local tabs = {"ESP", "Бой", "Движение", "Фарм", "Бустеры", "Настройки"}
    local tabPanel = Instance.new("Frame")
    tabPanel.Size = UDim2.new(1, 0, 0, 35)
    tabPanel.Position = UDim2.new(0, 0, 0, 50)
    tabPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    tabPanel.Parent = mainFrame
    
    local contentFrame = Instance.new("ScrollingFrame")
    contentFrame.Size = UDim2.new(1, -10, 1, -95)
    contentFrame.Position = UDim2.new(0, 5, 0, 90)
    contentFrame.BackgroundTransparency = 1
    contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    contentFrame.ScrollBarThickness = 6
    contentFrame.Parent = mainFrame
    
    local function AddToggle(text, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 35)
        btn.Position = UDim2.new(0, 10, 0, contentFrame.CanvasSize.Y.Offset + 5)
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
        btn.Text = text .. " (OFF)"
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextScaled = true
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Font = Enum.Font.GothamBold
        btn.Parent = contentFrame
        
        local state = false
        btn.MouseButton1Click:Connect(function()
            state = not state
            btn.Text = text .. " (" .. (state and "✅ ВКЛ" or "❌ ВЫКЛ") .. ")"
            callback(state)
        end)
        
        contentFrame.CanvasSize = UDim2.new(0, 0, 0, contentFrame.CanvasSize.Y.Offset + 45)
    end
    
    local function LoadTab(index)
        for _, child in pairs(contentFrame:GetChildren()) do child:Destroy() end
        contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        
        if index == 1 then
            AddToggle("👁️ Разрешить ESP", function(s) Settings.ESP.Enabled = s end)
            AddToggle("👤 ESP Игроков", function(s) Settings.ESP.Player = s end)
            AddToggle("🧠 ESP Brainrot", function(s) Settings.ESP.Brainrot = s end)
            AddToggle("⏱️ ESP Таймер", function(s) Settings.ESP.Timer = s end)
            AddToggle("🔦 X-Ray", function(s) ToggleXRay() end)
        elseif index == 2 then
            AddToggle("🎯 Aimbot", function(s) Settings.Combat.Aimbot = s end)
            AddToggle("👥 Разрешить друзей", function(s) Settings.Combat.AllowFriend = s end)
            AddToggle("🤖 AP Spam", function(s) ToggleAPSpam() end)
        elseif index == 3 then
            AddToggle("✈️ Fly", function(s) ToggleFly() end)
            AddToggle("⚡ Speed", function(s) ToggleSpeed() end)
            AddToggle("🚫 Unwalk", function(s) ToggleUnwalk() end)
            AddToggle("🛡️ Anti Ragdoll", function(s) ToggleAntiRagdoll() end)
            AddToggle("🦘 Infinity Jump", function(s) ToggleInfinityJump() end)
            AddToggle("🚪 Noclip", function(s) ToggleNoclip() end)
        elseif index == 4 then
            AddToggle("🤖 Auto Grab", function(s) ToggleAutoGrab() end)
            AddToggle("⚡ Instant Steal", function(s) ToggleInstantSteal() end)
        elseif index == 5 then
            AddToggle("🚀 Бустеры", function(s) Settings.Booster.Enabled = s end)
        elseif index == 6 then
            AddToggle("📈 Fps Boost", function(s) ToggleFpsBoost() end)
            AddToggle("🌀 Anti Lag", function(s) ToggleAntiLag() end)
        end
    end
    
    for i, name in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1 / #tabs, 0, 1, 0)
        btn.Position = UDim2.new((i - 1) / #tabs, 0, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        btn.Text = name
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.Parent = tabPanel
        
        btn.MouseButton1Click:Connect(function() LoadTab(i) end)
    end
    
    LoadTab(1)
    return screenGui
end

-- ============================================
-- УПРАВЛЕНИЕ
-- ============================================
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.F then
        if menuOpen then
            local gui = CoreGui:FindFirstChild("StealBrainrotHub")
            if gui then gui:Destroy() end
            menuOpen = false
        else
            menuOpen = true
            CreateHub()
        end
    end
end)

-- ============================================
-- ГЛАВНЫЙ ЦИКЛ
-- ============================================
RunService.RenderStepped:Connect(function()
    UpdateESP()
    
    -- Aimbot
    if Settings.Combat.Aimbot then
        local target = GetClosestPlayer()
        if target and target.Character then
            local head = target.Character:FindFirstChild("Head")
            if head then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
            end
        end
    end
    
    -- Infinity Jump
    if Settings.Movement.InfinityJump then
        local char = LP.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.JumpPower = 100
            end
        end
    end
    
    -- Anti Ragdoll
    if Settings.Movement.AntiRagdoll then
        local char = LP.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid then
                humanoid.AutoRotate = true
                humanoid.PlatformStand = false
            end
        end
    end
    
    -- Noclip
    if Settings.Movement.Noclip then
        local char = LP.Character
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end
    
    -- Fly
    if Settings.Movement.Fly and FlyBV then
        local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local move = Vector3.new(0, 0, 0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Vector3.new(0, 0, -1) end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move + Vector3.new(0, 0, 1) end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move + Vector3.new(-1, 0, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Vector3.new(1, 0, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move + Vector3.new(0, -1, 0) end
            
            local cf = Camera.CFrame
            FlyBV.Velocity = (cf.RightVector * move.X + cf.UpVector * move.Y + cf.LookVector * move.Z) * 50
        end
    end
    
    -- Auto Grab
    if Settings.Farm.AutoGrab then
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("Part") and v.Name:lower():find("brain") then
                local char = LP.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root then
                        root.CFrame = CFrame.new(v.Position + Vector3.new(0, 3, 0))
                    end
                end
            end
        end
    end
end)

-- ============================================
-- ЗАПУСК
-- ============================================
print("═══════════════════════════════════")
print("   🧠 STEAL A BRAINROT HUB v1.0")
print("   ═══════════════════════════════")
print("   📌 F - открыть меню")
print("   ⚡ Все функции в меню")
print("═══════════════════════════════════")
