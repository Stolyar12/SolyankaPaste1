-- ============================================================
-- SOLYANKAPASTE HUB - NATIVE UI (NO EXTERNAL LIBRARIES)
-- Работает на Delta, Arceus X, Fluxus, Hydrogen
-- Версия: 4.0
-- ============================================================

local gp = getgenv and getgenv() or _G
if not gp.newproxy then gp.newproxy = function(bool) return setmetatable({}, {__metatable = bool and false or nil}) end end

if getgenv().SolyankaPaste_Cleanup then pcall(getgenv().SolyankaPaste_Cleanup) end

getgenv().SolyankaPaste_Connections = {}
getgenv().SolyankaPaste_Active = true

getgenv().SolyankaPaste_Cleanup = function()
    getgenv().SolyankaPaste_Active = false
    for _, conn in ipairs(getgenv().SolyankaPaste_Connections or {}) do
        if conn then pcall(function() conn:Disconnect() end) end
    end
    getgenv().SolyankaPaste_Connections = {}
    pcall(function()
        local container = gethui and gethui() or game:GetService("CoreGui")
        for _, child in ipairs(container:GetChildren()) do
            if child.Name:find("Solyanka") then child:Destroy() end
        end
    end)
end

local function addConnection(conn) table.insert(getgenv().SolyankaPaste_Connections, conn) return conn end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local container = gethui and gethui() or game:GetService("CoreGui")

local currentLang = "ru"
local configFileName = "solyankapaste_settings.json"
local HttpService = game:GetService("HttpService")

-- ===================== ПЕРЕВОДЫ =====================
local L = {
    ru = {
        Main = "Главная", Visuals = "Визуалы", WallHack = "WallHack", Combat = "Бой", AutoFarm = "Автофарм", Mobile = "Кнопки",
        Language = "Язык", Unload = "Выгрузить", Info = "SolyankaPaste v4.0", Discord = "Дискорд", Copied = "Скопировано!",
        Enable = "Вкл", Disable = "Выкл", Color = "Цвет", Transparency = "Прозрачность", Rainbow = "Радуга",
        Radius = "Радиус", Height = "Высота", Lifetime = "Длительность", Style = "Стиль", ThroughWalls = "Сквозь стены",
        ChineseHat = "Китайская шляпа", Trail = "След", Gradient = "Градиент", ForceField = "Силовое поле",
        AuraTrailer = "Aura Trailer", ClassicAura = "Классическая аура", ParticleAura = "Партикл аура",
        SkinChanger = "Скинченджер", Username = "Ник", ApplySkin = "Применить", ScreenEffect = "Эффект экрана",
        AnimeImage = "Аниме", FPSPing = "FPS/Ping",
        RoleESP = "ESP по ролям", MurdererColor = "Убийца", SheriffColor = "Шериф", InnocentColor = "Невинный", HeroColor = "Герой",
        ESPBox = "3D Box", ESPSkeleton = "Скелет", ESPTracers = "Трассеры", ESPGun = "Пистолет", ESPTraps = "Ловушки",
        XRay = "X-Ray", NameESP = "Имена", ShowDistance = "Дистанция", EspBoxStyle = "Стиль боксов",
        Aimbot = "Аимбот", AimFOV = "FOV круг", FOVSize = "Размер FOV", AimSmoothness = "Плавность", AimPart = "Часть тела",
        AutoShoot = "Авто-выстрел", SilentAim = "Тихий аим", Wallbang = "Wallbang", ShootDelay = "Задержка",
        KillAura = "Kill Aura", KillAuraRange = "Радиус", KillAuraTargets = "Цели",
        AutoKillAll = "Авто-убийство всех", TeleportMode = "Режим ТП",
        Fling = "Флинг", FlingMurderer = "Флинг убийцы", FlingSheriff = "Флинг шерифа", FlingHero = "Флинг героя",
        FlingAll = "Флинг всех", FlingPower = "Сила", FlingSpinning = "Вращение",
        AutoDodge = "Уворот от ножа", DodgeDistance = "Дистанция",
        InfiniteJump = "Бесконечный прыжок", PlayerSpeed = "Скорость игрока",
        WalkSpeed = "Скорость бега", JumpPower = "Сила прыжка", Noclip = "Noclip", AntiFling = "Анти-флинг",
        Invisibility = "Невидимость",
        AutoCollectCoins = "Автосбор монет", FarmMode = "Режим фарма", FarmSpeed = "Скорость",
        AutoFarmKill = "Авто-убийство", KillDelay = "Задержка",
        EmoteSpam = "Спам эмоций", EmoteDelay = "Задержка эмоций",
        AutoKnifeThrow = "Авто-бросок ножа", TargetPriority = "Приоритет",
        AutoGrabGun = "Авто-подбор пистолета", GrabMode = "Режим",
        MobileButtons = "Моб. кнопки", LockButtons = "Заблокировать", ButtonScale = "Масштаб",
        ButtonFlingM = "Флинг М", ButtonFlingS = "Флинг Ш", ButtonFlingH = "Флинг Г", ButtonGrab = "Граб",
        ButtonSlide = "Слайд", ButtonNoclip = "Ноклип", ButtonKillAura = "Килаура", ButtonKillAll = "Геноцид",
        ButtonTP = "ТП", ButtonAimlock = "Аимлок", ButtonInvis = "Невидимка", ButtonShoot = "Выстрел",
        ButtonDodge = "Уворот", ButtonFarm = "Фарм", ButtonSpeed = "Спид",
        Save = "Сохранить", Load = "Загрузить", Reset = "Сбросить",
    },
    en = {
        Main = "Main", Visuals = "Visuals", WallHack = "WallHack", Combat = "Combat", AutoFarm = "AutoFarm", Mobile = "Mobile",
        Language = "Language", Unload = "Unload", Info = "SolyankaPaste v4.0", Discord = "Discord", Copied = "Copied!",
        Enable = "On", Disable = "Off", Color = "Color", Transparency = "Transparency", Rainbow = "Rainbow",
        Radius = "Radius", Height = "Height", Lifetime = "Lifetime", Style = "Style", ThroughWalls = "Through Walls",
        ChineseHat = "Chinese Hat", Trail = "Trail", Gradient = "Gradient", ForceField = "ForceField",
        AuraTrailer = "Aura Trailer", ClassicAura = "Classic Aura", ParticleAura = "Particle Aura",
        SkinChanger = "Skin Changer", Username = "Username", ApplySkin = "Apply", ScreenEffect = "Screen Effect",
        AnimeImage = "Anime", FPSPing = "FPS/Ping",
        RoleESP = "Role ESP", MurdererColor = "Murderer", SheriffColor = "Sheriff", InnocentColor = "Innocent", HeroColor = "Hero",
        ESPBox = "3D Box", ESPSkeleton = "Skeleton", ESPTracers = "Tracers", ESPGun = "Gun", ESPTraps = "Traps",
        XRay = "X-Ray", NameESP = "Name", ShowDistance = "Distance", EspBoxStyle = "Box Style",
        Aimbot = "Aimbot", AimFOV = "Aim FOV", FOVSize = "FOV Size", AimSmoothness = "Smoothness", AimPart = "Aim Part",
        AutoShoot = "Auto-Shoot", SilentAim = "Silent Aim", Wallbang = "Wallbang", ShootDelay = "Delay",
        KillAura = "Kill Aura", KillAuraRange = "Range", KillAuraTargets = "Targets",
        AutoKillAll = "Auto Kill All", TeleportMode = "TP Mode",
        Fling = "Fling", FlingMurderer = "Fling Murderer", FlingSheriff = "Fling Sheriff", FlingHero = "Fling Hero",
        FlingAll = "Fling All", FlingPower = "Power", FlingSpinning = "Spinning",
        AutoDodge = "Auto-Dodge", DodgeDistance = "Distance",
        InfiniteJump = "Infinite Jump", PlayerSpeed = "Player Speed",
        WalkSpeed = "Walk Speed", JumpPower = "Jump Power", Noclip = "Noclip", AntiFling = "Anti-Fling",
        Invisibility = "Invisibility",
        AutoCollectCoins = "Auto Collect Coins", FarmMode = "Farm Mode", FarmSpeed = "Speed",
        AutoFarmKill = "Auto Kill", KillDelay = "Delay",
        EmoteSpam = "Emote Spam", EmoteDelay = "Emote Delay",
        AutoKnifeThrow = "Auto Knife Throw", TargetPriority = "Priority",
        AutoGrabGun = "Auto Grab Gun", GrabMode = "Mode",
        MobileButtons = "Mobile Buttons", LockButtons = "Lock", ButtonScale = "Scale",
        ButtonFlingM = "Fling M", ButtonFlingS = "Fling S", ButtonFlingH = "Fling H", ButtonGrab = "Grab",
        ButtonSlide = "Slide", ButtonNoclip = "Noclip", ButtonKillAura = "KillAura", ButtonKillAll = "KillAll",
        ButtonTP = "TP", ButtonAimlock = "Aimlock", ButtonInvis = "Invis", ButtonShoot = "Shoot",
        ButtonDodge = "Dodge", ButtonFarm = "Farm", ButtonSpeed = "Speed",
        Save = "Save", Load = "Load", Reset = "Reset",
    }
}

local function T(key) return L[currentLang][key] or L["en"][key] or key end

-- ===================== НАТИВНЫЙ UI (БЕЗ БИБЛИОТЕК) =====================
local UI = {}
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SolyankaPasteUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = container

local function createWindow(title, size)
    local frame = Instance.new("Frame")
    frame.Size = size or UDim2.new(0, 600, 0, 450)
    frame.Position = UDim2.new(0.5, -300, 0.5, -225)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true
    frame.Parent = ScreenGui
    
    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0, 12)
    
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(100, 100, 150)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.5
    
    -- Заголовок
    local titleBar = Instance.new("Frame", frame)
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    titleBar.BorderSizePixel = 0
    Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 12)
    
    local titleLabel = Instance.new("TextLabel", titleBar)
    titleLabel.Size = UDim2.new(1, -40, 1, 0)
    titleLabel.Position = UDim2.new(0, 15, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
    titleLabel.TextSize = 16
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Кнопка закрытия
    local closeBtn = Instance.new("TextButton", titleBar)
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0.5, -15)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    closeBtn.TextSize = 18
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.MouseButton1Click:Connect(function()
        frame.Visible = not frame.Visible
    end)
    
    -- Контент
    local content = Instance.new("Frame", frame)
    content.Size = UDim2.new(1, 0, 1, -36)
    content.Position = UDim2.new(0, 0, 0, 36)
    content.BackgroundTransparency = 1
    content.ClipsDescendants = true
    
    -- Перетаскивание
    local dragStart, startPos, dragging = nil, nil, false
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    return frame, content, titleBar
end

local function createTab(parent, name)
    local tab = Instance.new("Frame", parent)
    tab.Size = UDim2.new(1, 0, 1, 0)
    tab.BackgroundTransparency = 1
    tab.Visible = false
    tab.ClipsDescendants = true
    return tab
end

local function createGroupbox(parent, title)
    local group = Instance.new("Frame", parent)
    group.Size = UDim2.new(0.5, -10, 1, 0)
    group.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
    group.BorderSizePixel = 0
    group.ClipsDescendants = true
    Instance.new("UICorner", group).CornerRadius = UDim.new(0, 8)
    
    local label = Instance.new("TextLabel", group)
    label.Size = UDim2.new(1, 0, 0, 28)
    label.BackgroundTransparency = 1
    label.Text = title
    label.TextColor3 = Color3.fromRGB(180, 180, 220)
    label.TextSize = 13
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Position = UDim2.new(0, 10, 0, 0)
    
    local list = Instance.new("UIListLayout", group)
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.PaddingTop = UDim.new(0, 32)
    
    return group, list
end

local function createToggle(parent, text, default, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 30)
    frame.Position = UDim2.new(0, 10, 0, 0)
    frame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.8, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 12
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(0, 40, 0, 20)
    btn.Position = UDim2.new(1, -45, 0.5, -10)
    btn.BackgroundColor3 = default and Color3.fromRGB(80, 180, 80) or Color3.fromRGB(60, 60, 80)
    btn.BorderSizePixel = 0
    btn.Text = default and "ON" or "OFF"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 10
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
    
    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(80, 180, 80) or Color3.fromRGB(60, 60, 80)
        btn.Text = state and "ON" or "OFF"
        if callback then callback(state) end
    end)
    
    return {Set = function(v) state = v; btn.BackgroundColor3 = v and Color3.fromRGB(80,180,80) or Color3.fromRGB(60,60,80); btn.Text = v and "ON" or "OFF" end}
end

local function createSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 40)
    frame.Position = UDim2.new(0, 10, 0, 0)
    frame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, 0, 0, 16)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(200, 200, 220)
    label.TextSize = 11
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local slider = Instance.new("Frame", frame)
    slider.Size = UDim2.new(1, 0, 0, 6)
    slider.Position = UDim2.new(0, 0, 0, 22)
    slider.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    slider.BorderSizePixel = 0
    Instance.new("UICorner", slider).CornerRadius = UDim.new(0, 3)
    
    local fill = Instance.new("Frame", slider)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 180, 255)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
    
    local value = default
    local dragging = false
    local function update(pos)
        local rel = math.clamp((pos.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
        value = min + rel * (max - min)
        value = math.round(value / 0.1) * 0.1
        value = math.clamp(value, min, max)
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        label.Text = text .. ": " .. tostring(value)
        if callback then callback(value) end
    end
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    return {Set = function(v) value = v; fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0); label.Text = text .. ": " .. tostring(v) end}
end

local function createButton(parent, text, callback)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -20, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function createColorPicker(parent, text, default, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -20, 0, 28)
    frame.Position = UDim2.new(0, 10, 0, 0)
    frame.BackgroundTransparency = 1
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 200, 220)
    label.TextSize = 11
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    
    local colorBtn = Instance.new("TextButton", frame)
    colorBtn.Size = UDim2.new(0, 40, 0, 20)
    colorBtn.Position = UDim2.new(1, -45, 0.5, -10)
    colorBtn.BackgroundColor3 = default
    colorBtn.BorderSizePixel = 1
    colorBtn.BorderColor3 = Color3.fromRGB(100, 100, 130)
    colorBtn.Text = ""
    Instance.new("UICorner", colorBtn).CornerRadius = UDim.new(0, 4)
    
    local currentColor = default
    colorBtn.MouseButton1Click:Connect(function()
        -- Простой выбор цвета через RGB (можно расширить)
        local r = math.random(0, 255) / 255
        local g = math.random(0, 255) / 255
        local b = math.random(0, 255) / 255
        currentColor = Color3.fromRGB(r*255, g*255, b*255)
        colorBtn.BackgroundColor3 = currentColor
        if callback then callback(currentColor) end
    end)
    
    return {Set = function(v) currentColor = v; colorBtn.BackgroundColor3 = v end}
end

-- ===================== СОЗДАНИЕ ИНТЕРФЕЙСА =====================
local mainFrame, content, titleBar = createWindow("SolyankaPaste v4.0", UDim2.new(0, 660, 0, 520))

-- Табы
local tabs = {}
local tabButtons = {}
local tabContainer = Instance.new("Frame", content)
tabContainer.Size = UDim2.new(0, 130, 1, 0)
tabContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 22)
tabContainer.BorderSizePixel = 0
Instance.new("UICorner", tabContainer).CornerRadius = UDim.new(0, 8)

local tabContent = Instance.new("Frame", content)
tabContent.Size = UDim2.new(1, -140, 1, 0)
tabContent.Position = UDim2.new(0, 135, 0, 0)
tabContent.BackgroundTransparency = 1

local tabList = Instance.new("UIListLayout", tabContainer)
tabList.Padding = UDim.new(0, 4)
tabList.PaddingTop = UDim.new(0, 8)

local function addTab(name)
    local btn = Instance.new("TextButton", tabContainer)
    btn.Size = UDim2.new(1, -10, 0, 34)
    btn.Position = UDim2.new(0, 5, 0, 0)
    btn.BackgroundTransparency = 1
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(150, 150, 180)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextPadding = UDim.new(0, 10)
    
    local tab = createTab(tabContent, name)
    table.insert(tabs, tab)
    table.insert(tabButtons, btn)
    
    if #tabs == 1 then
        tab.Visible = true
        btn.BackgroundTransparency = 0.9
        btn.BackgroundColor3 = Color3.fromRGB(80, 80, 140)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    end
    
    btn.MouseButton1Click:Connect(function()
        for i, t in ipairs(tabs) do
            t.Visible = (i == #tabs)
            tabButtons[i].BackgroundTransparency = (i == #tabs) and 0.9 or 1
            tabButtons[i].BackgroundColor3 = (i == #tabs) and Color3.fromRGB(80, 80, 140) or Color3.fromRGB(0, 0, 0)
            tabButtons[i].TextColor3 = (i == #tabs) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 180)
        end
    end)
    
    return tab
end

-- ===================== ВКЛАДКИ =====================
local MainTab = addTab(T("Main"))
local VisualsTab = addTab(T("Visuals"))
local WallHackTab = addTab(T("WallHack"))
local CombatTab = addTab(T("Combat"))
local AutoFarmTab = addTab(T("AutoFarm"))
local MobileTab = addTab(T("Mobile"))

-- ===================== MAIN TAB =====================
local MainGroup, MainList = createGroupbox(MainTab, T("Info"))
local langBtn = createToggle(MainGroup, T("Language"), currentLang == "ru", function(v)
    currentLang = v and "ru" or "en"
    Config.Language = currentLang
    saveConfig()
    getgenv().SolyankaPaste_Cleanup()
    task.wait(1)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Stolyar12/SolyankaPaste1/refs/heads/main/main.lua"))()
end)
createButton(MainGroup, T("Unload"), function()
    getgenv().SolyankaPaste_Cleanup()
    ScreenGui:Destroy()
end)
createButton(MainGroup, T("Discord"), function()
    if setclipboard then setclipboard("https://discord.gg/3KjWyZ6uBu")
    WindUI:Notify({Title=T("Discord"), Content=T("Copied"), Icon="check", Duration=2}) end
end)

-- ===================== VISUALS TAB =====================
local VisGroup1, VisList1 = createGroupbox(VisualsTab, T("ChineseHat"))
UI.HatEnabled = createToggle(VisGroup1, T("Enable"), false, function(v) Config.Visuals.HatEnabled = v; hat_toggle(v) end)
createToggle(VisGroup1, T("Rainbow"), false, function(v) Config.Visuals.HatRainbow = v end)
createSlider(VisGroup1, T("Transparency"), 0, 1, 0.3, function(v) Config.Visuals.HatTransparency = v end)
createSlider(VisGroup1, T("Radius"), 0.5, 10, 2.4, function(v) Config.Visuals.HatRadius = v end)
createSlider(VisGroup1, T("Height"), 0.5, 5, 1.6, function(v) Config.Visuals.HatHeight = v end)
createColorPicker(VisGroup1, T("Color"), Color3.fromRGB(200,180,255), function(v) Config.Visuals.HatColor = v end)
createToggle(VisGroup1, T("ThroughWalls"), false, function(v) Config.Visuals.HatThroughWalls = v end)

local VisGroup2, VisList2 = createGroupbox(VisualsTab, T("Trail"))
UI.TrailEnabled = createToggle(VisGroup2, T("Enable"), false, function(v) Config.Visuals.TrailEnabled = v; trail_toggle(v) end)
createToggle(VisGroup2, T("Rainbow"), false, function(v) Config.Visuals.TrailRainbow = v end)
createToggle(VisGroup2, T("Gradient"), false, function(v) Config.Visuals.TrailGradient = v end)
createSlider(VisGroup2, T("Lifetime"), 0.1, 3, 0.5, function(v) Config.Visuals.TrailLifetime = v end)
createColorPicker(VisGroup2, T("Color"), Color3.fromRGB(200,180,255), function(v) Config.Visuals.TrailColor = v end)

local VisGroup3, VisList3 = createGroupbox(VisualsTab, T("ForceField"))
UI.FFEnabled = createToggle(VisGroup3, T("Enable"), false, function(v) Config.Visuals.FFEnabled = v; ff_toggle(v) end)
createToggle(VisGroup3, T("Rainbow"), false, function(v) Config.Visuals.FFRainbow = v end)
createColorPicker(VisGroup3, T("Color"), Color3.fromRGB(150,150,180), function(v) Config.Visuals.FFColor = v end)

local VisGroup4, VisList4 = createGroupbox(VisualsTab, T("AuraTrailer"))
UI.AuraTrailerEnabled = createToggle(VisGroup4, T("Enable"), false, function(v) Config.Visuals.AuraTrailerEnabled = v; auraTrailer_toggle(v) end)
createColorPicker(VisGroup4, T("Color"), Color3.fromRGB(255,150,200), function(v) Config.Visuals.AuraTrailerColor = v end)
createSlider(VisGroup4, T("Lifetime"), 0.1, 3, 0.5, function(v) Config.Visuals.AuraTrailerLifetime = v end)

-- ===================== WALLHACK TAB =====================
local WHGroup1, WHList1 = createGroupbox(WallHackTab, T("RoleESP"))
UI.ESPEnabled = createToggle(WHGroup1, T("Enable"), false, function(v) Config.WallHack.ESPEnabled = v end)
createColorPicker(WHGroup1, T("MurdererColor"), Color3.fromRGB(255,0,0), function(v) Config.WallHack.MurdererColor = v end)
createColorPicker(WHGroup1, T("SheriffColor"), Color3.fromRGB(0,0,255), function(v) Config.WallHack.SheriffColor = v end)
createColorPicker(WHGroup1, T("InnocentColor"), Color3.fromRGB(0,255,0), function(v) Config.WallHack.InnocentColor = v end)
createColorPicker(WHGroup1, T("HeroColor"), Color3.fromRGB(255,215,0), function(v) Config.WallHack.HeroColor = v end)

local WHGroup2, WHList2 = createGroupbox(WallHackTab, T("ESPBox"))
UI.BoxEnabled = createToggle(WHGroup2, T("Enable"), false, function(v) Config.WallHack.BoxEnabled = v end)
createColorPicker(WHGroup2, T("Color"), Color3.fromRGB(255,255,255), function(v) Config.WallHack.BoxColor = v end)
createSlider(WHGroup2, T("Transparency"), 0, 1, 0.65, function(v) Config.WallHack.BoxTransparency = v end)

local WHGroup3, WHList3 = createGroupbox(WallHackTab, T("XRay"))
UI.XRayEnabled = createToggle(WHGroup3, T("Enable"), false, function(v) Config.WallHack.XRayEnabled = v; xray_toggle(v) end)
createSlider(WHGroup3, T("Transparency"), 0, 1, 0.5, function(v) Config.WallHack.XRayTransparency = v end)

-- ===================== COMBAT TAB =====================
local CmbGroup1, CmbList1 = createGroupbox(CombatTab, T("Aimbot"))
UI.AimbotEnabled = createToggle(CmbGroup1, T("Enable"), false, function(v) Config.Combat.AimbotEnabled = v end)
createToggle(CmbGroup1, T("AimFOV"), false, function(v) Config.Combat.AimFOVEnabled = v end)
createSlider(CmbGroup1, T("FOVSize"), 20, 300, 100, function(v) Config.Combat.FOVSize = v end)
createSlider(CmbGroup1, T("AimSmoothness"), 0, 1, 0.5, function(v) Config.Combat.AimSmoothness = v end)

local CmbGroup2, CmbList2 = createGroupbox(CombatTab, T("AutoShoot"))
UI.AutoShootEnabled = createToggle(CmbGroup2, T("Enable"), false, function(v) Config.Combat.AutoShootEnabled = v end)
createToggle(CmbGroup2, T("SilentAim"), false, function(v) Config.Combat.SilentAimEnabled = v end)
createToggle(CmbGroup2, T("Wallbang"), false, function(v) Config.Combat.WallbangEnabled = v end)
createSlider(CmbGroup2, T("ShootDelay"), 0.01, 1, 0.1, function(v) Config.Combat.ShootDelay = v end)

local CmbGroup3, CmbList3 = createGroupbox(CombatTab, T("KillAura"))
UI.KillAuraEnabled = createToggle(CmbGroup3, T("Enable"), false, function(v) Config.Combat.KillAuraEnabled = v end)
createSlider(CmbGroup3, T("KillAuraRange"), 5, 50, 25, function(v) Config.Combat.KillAuraRange = v end)

local CmbGroup4, CmbList4 = createGroupbox(CombatTab, T("Fling"))
createButton(CmbGroup4, T("FlingMurderer"), function() local m = getMurderer(); if m then flingPlayer(m) end end)
createButton(CmbGroup4, T("FlingSheriff"), function() local s = getSheriff(); if s then flingPlayer(s) end end)
createButton(CmbGroup4, T("FlingHero"), function() local h = getHero(); if h then flingPlayer(h) end end)
createSlider(CmbGroup4, T("FlingPower"), 0.5, 3, 1, function(v) Config.Combat.FlingPower = v end)
createToggle(CmbGroup4, T("FlingSpinning"), true, function(v) Config.Combat.FlingSpinning = v end)

local CmbGroup5, CmbList5 = createGroupbox(CombatTab, "Misc")
UI.AutoDodgeEnabled = createToggle(CmbGroup5, T("AutoDodge"), false, function(v) Config.Combat.AutoDodgeEnabled = v end)
createSlider(CmbGroup5, T("DodgeDistance"), 5, 25, 14, function(v) Config.Combat.DodgeDistance = v end)
UI.InfiniteJumpEnabled = createToggle(CmbGroup5, T("InfiniteJump"), false, function(v) Config.Combat.InfiniteJumpEnabled = v; infiniteJump_toggle(v) end)
UI.PlayerSpeedEnabled = createToggle(CmbGroup5, T("PlayerSpeed"), false, function(v) Config.Combat.PlayerSpeedEnabled = v end)
createSlider(CmbGroup5, T("WalkSpeed"), 16, 100, 16, function(v) Config.Combat.WalkSpeed = v end)
createSlider(CmbGroup5, T("JumpPower"), 40, 200, 50, function(v) Config.Combat.JumpPower = v end)
UI.NoclipEnabled = createToggle(CmbGroup5, T("Noclip"), false, function(v) Config.Combat.NoclipEnabled = v end)
UI.AntiFlingEnabled = createToggle(CmbGroup5, T("AntiFling"), false, function(v) Config.Combat.AntiFlingEnabled = v end)
UI.InvisEnabled = createToggle(CmbGroup5, T("Invisibility"), false, function(v) Config.Combat.InvisEnabled = v; invis_toggle(v) end)

-- ===================== AUTOFARM TAB =====================
local AFGroup1, AFList1 = createGroupbox(AutoFarmTab, T("AutoCollectCoins"))
UI.CoinsEnabled = createToggle(AFGroup1, T("Enable"), false, function(v) Config.AutoFarm.CoinsEnabled = v end)
createSlider(AFGroup1, T("FarmSpeed"), 10, 60, 35, function(v) Config.AutoFarm.FarmSpeed = v end)

local AFGroup2, AFList2 = createGroupbox(AutoFarmTab, T("AutoFarmKill"))
UI.AutoKillEnabled = createToggle(AFGroup2, T("Enable"), false, function(v) Config.AutoFarm.AutoKillEnabled = v end)
createSlider(AFGroup2, T("KillDelay"), 0.1, 2, 0.5, function(v) Config.AutoFarm.KillDelay = v end)

local AFGroup3, AFList3 = createGroupbox(AutoFarmTab, T("EmoteSpam"))
UI.EmoteSpamEnabled = createToggle(AFGroup3, T("Enable"), false, function(v) Config.AutoFarm.EmoteSpamEnabled = v end)
createSlider(AFGroup3, T("EmoteDelay"), 0.05, 1, 0.2, function(v) Config.AutoFarm.EmoteDelay = v end)

local AFGroup4, AFList4 = createGroupbox(AutoFarmTab, T("AutoKnifeThrow"))
UI.AutoThrowEnabled = createToggle(AFGroup4, T("Enable"), false, function(v) Config.AutoFarm.AutoThrowEnabled = v end)

-- ===================== MOBILE TAB =====================
local MobGroup1, MobList1 = createGroupbox(MobileTab, T("MobileButtons"))
UI.MobileLock = createToggle(MobGroup1, T("LockButtons"), false, function(v) Config.MobileButtons.Lock = v end)
createSlider(MobGroup1, T("ButtonScale"), 0.5, 2, 1, function(v) Config.MobileButtons.Scale = v end)

createButton(MobGroup1, T("ButtonFlingM"), function() local m = getMurderer(); if m then flingPlayer(m) end end)
createButton(MobGroup1, T("ButtonFlingS"), function() local s = getSheriff(); if s then flingPlayer(s) end end)
createButton(MobGroup1, T("ButtonFlingH"), function() local h = getHero(); if h then flingPlayer(h) end end)
createButton(MobGroup1, T("ButtonGrab"), function() Config.AutoFarm.AutoGrabEnabled = not Config.AutoFarm.AutoGrabEnabled; setToggle(UI.AutoGrabEnabled, Config.AutoFarm.AutoGrabEnabled) end)
createButton(MobGroup1, T("ButtonNoclip"), function() Config.Combat.NoclipEnabled = not Config.Combat.NoclipEnabled; setToggle(UI.NoclipEnabled, Config.Combat.NoclipEnabled) end)
createButton(MobGroup1, T("ButtonKillAura"), function() Config.Combat.KillAuraEnabled = not Config.Combat.KillAuraEnabled; setToggle(UI.KillAuraEnabled, Config.Combat.KillAuraEnabled) end)
createButton(MobGroup1, T("ButtonTP"), function() local char = LocalPlayer.Character; if char and char:FindFirstChild("HumanoidRootPart") then local lobby = workspace:FindFirstChild("Lobby"); if lobby then safeTeleport(lobby:GetPivot() * CFrame.new(0,3,0)) end end end)
createButton(MobGroup1, T("ButtonAimlock"), function() Config.Combat.AimbotEnabled = not Config.Combat.AimbotEnabled; setToggle(UI.AimbotEnabled, Config.Combat.AimbotEnabled) end)
createButton(MobGroup1, T("ButtonInvis"), function() Config.Combat.InvisEnabled = not Config.Combat.InvisEnabled; setToggle(UI.InvisEnabled, Config.Combat.InvisEnabled); invis_toggle(Config.Combat.InvisEnabled) end)
createButton(MobGroup1, T("ButtonShoot"), shootMurderer)
createButton(MobGroup1, T("ButtonDodge"), function() Config.Combat.AutoDodgeEnabled = not Config.Combat.AutoDodgeEnabled; setToggle(UI.AutoDodgeEnabled, Config.Combat.AutoDodgeEnabled) end)

-- ===================== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ =====================
local Murder, Sheriff, Hero = nil, nil, nil
local function getMurderer()
    if Murder then return Players:FindFirstChild(Murder) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local bp = p:FindFirstChild("Backpack")
            if (bp and bp:FindFirstChild("Knife")) or p.Character:FindFirstChild("Knife") then return p end
        end
    end
    return nil
end
local function getSheriff()
    if Sheriff then return Players:FindFirstChild(Sheriff) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local bp = p:FindFirstChild("Backpack")
            if (bp and (bp:FindFirstChild("Gun") or bp:FindFirstChild("Revolver"))) or p.Character:FindFirstChild("Gun") or p.Character:FindFirstChild("Revolver") then return p end
        end
    end
    return nil
end
local function getHero()
    if Hero then return Players:FindFirstChild(Hero) end
    local m, s = getMurderer(), getSheriff()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p ~= m and p ~= s and p.Character then
            local bp = p:FindFirstChild("Backpack")
            if (bp and (bp:FindFirstChild("Gun") or bp:FindFirstChild("Revolver"))) or p.Character:FindFirstChild("Gun") or p.Character:FindFirstChild("Revolver") then return p end
        end
    end
    return nil
end

local function IsAlive(p) local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid") return hum and hum.Health > 0 end

local function safeTeleport(cf)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hrp and hum then
        local wasAnchored = hrp.Anchored
        hrp.Velocity, hrp.RotVelocity = Vector3.new(), Vector3.new()
        hrp.Anchored, hum.PlatformStand = true, true
        hrp.CFrame = cf
        char:PivotTo(cf)
        task.wait(0.15)
        hrp.Velocity, hrp.RotVelocity = Vector3.new(), Vector3.new()
        hrp.Anchored, hum.PlatformStand = wasAnchored, false
    end
end

-- ===================== VISUAL FUNCTIONS =====================
local hatParts = {}
local function hat_remove() if hatParts[LocalPlayer.Character] then hatParts[LocalPlayer.Character]:Destroy() hatParts[LocalPlayer.Character] = nil end end
local function hat_add(char)
    task.wait(0.1)
    local head = char:FindFirstChild("Head")
    if not head then return end
    hat_remove()
    local hat = Instance.new("Part")
    hat.Name = "SolyankaHat"
    hat.Transparency = Config.Visuals.HatTransparency or 0.3
    hat.Color = Config.Visuals.HatColor or Color3.fromRGB(200,180,255)
    hat.Material = Enum.Material.Neon
    hat.CanCollide = false
    if Config.Visuals.HatThroughWalls then hat.LocalTransparencyModifier = 0 else hat.LocalTransparencyModifier = 1 end
    local mesh = Instance.new("SpecialMesh", hat)
    mesh.MeshId = "rbxassetid://1033714"
    mesh.Scale = Vector3.new(Config.Visuals.HatRadius or 2.4, Config.Visuals.HatHeight or 1.6, Config.Visuals.HatRadius or 2.4)
    local weld = Instance.new("WeldConstraint", hat)
    weld.Part0, weld.Part1 = head, hat
    hat.CFrame = head.CFrame * CFrame.new(0, 1.1, 0)
    hat.Parent = char
    hatParts[char] = hat
end
local function hat_update()
    for char, hat in pairs(hatParts) do
        if hat and hat.Parent and char == LocalPlayer.Character then
            hat.Transparency = Config.Visuals.HatTransparency or 0.3
            if Config.Visuals.HatRainbow then hat.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1) else hat.Color = Config.Visuals.HatColor or Color3.fromRGB(200,180,255) end
            if Config.Visuals.HatThroughWalls then hat.LocalTransparencyModifier = 0 else hat.LocalTransparencyModifier = 1 end
            local mesh = hat:FindFirstChildOfClass("SpecialMesh")
            if mesh then mesh.Scale = Vector3.new(Config.Visuals.HatRadius or 2.4, Config.Visuals.HatHeight or 1.6, Config.Visuals.HatRadius or 2.4) end
        end
    end
end
local function hat_toggle(v) Config.Visuals.HatEnabled = v if v then if LocalPlayer.Character then hat_add(LocalPlayer.Character) end else hat_remove() end end

local trailParts = {}
local function trail_remove(char)
    if trailParts[char] then trailParts[char]:Destroy() trailParts[char] = nil end
    local torso = char and char:FindFirstChild("HumanoidRootPart")
    if torso then
        if torso:FindFirstChild("TrailAttach0") then torso.TrailAttach0:Destroy() end
        if torso:FindFirstChild("TrailAttach1") then torso.TrailAttach1:Destroy() end
    end
end
local function trail_add(char)
    local torso = char:FindFirstChild("HumanoidRootPart")
    if not torso then return end
    trail_remove(char)
    local a0 = Instance.new("Attachment", torso); a0.Name = "TrailAttach0"; a0.Position = Vector3.new(0,2,0)
    local a1 = Instance.new("Attachment", torso); a1.Name = "TrailAttach1"; a1.Position = Vector3.new(0,-2,0)
    local trail = Instance.new("Trail")
    trail.Attachment0, trail.Attachment1 = a0, a1
    trail.Lifetime = Config.Visuals.TrailLifetime or 0.5
    trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, Config.Visuals.TrailTransparency or 0), NumberSequenceKeypoint.new(1, 1)})
    if Config.Visuals.TrailGradient then trail.Color = ColorSequence.new(Config.Visuals.TrailGradient1 or Color3.fromRGB(0,86,255), Config.Visuals.TrailGradient2 or Color3.fromRGB(255,0,0))
    elseif Config.Visuals.TrailRainbow then trail.Color = ColorSequence.new(Color3.fromHSV(tick()%5/5,1,1))
    else trail.Color = ColorSequence.new(Config.Visuals.TrailColor or Color3.fromRGB(200,180,255)) end
    trail.LightEmission, trail.Enabled = 0.2, true
    trail.Parent = char
    trailParts[char] = trail
end
local function trail_update()
    for char, trail in pairs(trailParts) do
        if trail and trail.Parent and char == LocalPlayer.Character then
            trail.Lifetime = Config.Visuals.TrailLifetime or 0.5
            trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, Config.Visuals.TrailTransparency or 0), NumberSequenceKeypoint.new(1, 1)})
            if Config.Visuals.TrailGradient then trail.Color = ColorSequence.new(Config.Visuals.TrailGradient1 or Color3.fromRGB(0,86,255), Config.Visuals.TrailGradient2 or Color3.fromRGB(255,0,0))
            elseif Config.Visuals.TrailRainbow then trail.Color = ColorSequence.new(Color3.fromHSV(tick()%5/5,1,1))
            else trail.Color = ColorSequence.new(Config.Visuals.TrailColor or Color3.fromRGB(200,180,255)) end
        end
    end
end
local function trail_toggle(v) Config.Visuals.TrailEnabled = v if v then if LocalPlayer.Character then trail_add(LocalPlayer.Character) end else if LocalPlayer.Character then trail_remove(LocalPlayer.Character) end end end

local ffOriginal = {}
local function ff_apply(char)
    ffOriginal[char] = {}
    for _, part in pairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "SolyankaHat" then
            ffOriginal[char][part] = {Color = part.Color, Material = part.Material}
            part.Color, part.Material = Config.Visuals.FFColor or Color3.fromRGB(150,150,180), Enum.Material.ForceField
        end
    end
end
local function ff_remove(char)
    if ffOriginal[char] then
        for part, data in pairs(ffOriginal[char]) do
            if part and part.Parent then part.Color, part.Material = data.Color, data.Material end
        end
        ffOriginal[char] = {}
    end
end
local function ff_update()
    if LocalPlayer.Character and Config.Visuals.FFEnabled then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "SolyankaHat" and part.Material == Enum.Material.ForceField then
                if Config.Visuals.FFRainbow then part.Color = Color3.fromHSV(tick()%5/5,1,1) else part.Color = Config.Visuals.FFColor or Color3.fromRGB(150,150,180) end
            end
        end
    end
end
local function ff_toggle(v) Config.Visuals.FFEnabled = v if v then if LocalPlayer.Character then ff_apply(LocalPlayer.Character) end else if LocalPlayer.Character then ff_remove(LocalPlayer.Character) end end end

local function auraTrailer_toggle(v)
    Config.Visuals.AuraTrailerEnabled = v
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hrp then return end
    for _, part in pairs(char:GetChildren()) do
        if part:IsA("BasePart") and part ~= hrp then
            if v then
                if not part:FindFirstChild("AuraTrailer") then
                    local trail = Instance.new("Trail", part); trail.Name = "AuraTrailer"; trail.Texture = "rbxassetid://1390780157"
                    local p1 = Instance.new("Attachment", part); p1.Name = "AuraPointer1"
                    local p2 = Instance.new("Attachment", hrp); p2.Name = "AuraPointer2"
                    trail.Attachment0, trail.Attachment1 = p1, p2
                    trail.Color = ColorSequence.new(Config.Visuals.AuraTrailerColor or Color3.fromRGB(255,150,200))
                    trail.Lifetime = Config.Visuals.AuraTrailerLifetime or 0.5
                end
            else
                if part:FindFirstChild("AuraTrailer") then part.AuraTrailer:Destroy() end
                if part:FindFirstChild("AuraPointer1") then part.AuraPointer1:Destroy() end
            end
        end
    end
    if not v then
        for _, obj in pairs(hrp:GetChildren()) do if obj.Name == "AuraPointer2" then obj:Destroy() end end
    end
end

local function updateESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local char = p.Character
            local m, s, h = getMurderer(), getSheriff(), getHero()
            local color
            if p == m then color = Config.WallHack.MurdererColor or Color3.fromRGB(255,0,0)
            elseif p == s then color = Config.WallHack.SheriffColor or Color3.fromRGB(0,0,255)
            elseif p == h then color = Config.WallHack.HeroColor or Color3.fromRGB(255,215,0)
            else color = Config.WallHack.InnocentColor or Color3.fromRGB(0,255,0) end
            
            if Config.WallHack.ESPEnabled then
                local hl = char:FindFirstChild("SolyankaESP")
                if not hl then hl = Instance.new("Highlight", char); hl.Name = "SolyankaESP"; hl.FillTransparency = 0.5; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end
                hl.FillColor, hl.OutlineColor = color, color
                
                if Config.WallHack.BoxEnabled then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local box = hrp:FindFirstChild("SolyankaBoxESP")
                        if not box then box = Instance.new("BoxHandleAdornment", hrp); box.Name = "SolyankaBoxESP"; box.Size = Vector3.new(4,5.5,2.5); box.AlwaysOnTop = true; box.ZIndex = 5; box.Transparency = Config.WallHack.BoxTransparency or 0.65 end
                        box.Color3 = Config.WallHack.BoxColor or Color3.fromRGB(255,255,255)
                    end
                end
            else
                local hl = char:FindFirstChild("SolyankaESP")
                if hl then hl:Destroy() end
                local box = char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart:FindFirstChild("SolyankaBoxESP")
                if box then box:Destroy() end
            end
        end
    end
end

local xrayState = {}
local function xray_toggle(v)
    Config.WallHack.XRayEnabled = v
    if v then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(LocalPlayer.Character) then
                if not xrayState[obj] then xrayState[obj] = obj.Transparency end
                obj.Transparency = Config.WallHack.XRayTransparency or 0.5
            end
        end
    else
        for obj, trans in pairs(xrayState) do
            if obj and obj.Parent then obj.Transparency = trans end
        end
        xrayState = {}
    end
end

-- ===================== COMBAT FUNCTIONS =====================
local fovCircle = nil
local function updateAimbot()
    if not Config.Combat.AimbotEnabled then return end
    local m = getMurderer()
    if not m or not m.Character then return end
    local target = m.Character:FindFirstChild("HumanoidRootPart")
    if target then
        local cam = Camera
        if Config.Combat.AimFOVEnabled then
            if not fovCircle and Drawing then
                fovCircle = Drawing.new("Circle")
                fovCircle.Thickness = 1.5; fovCircle.NumSides = 32; fovCircle.Filled = false
                fovCircle.Color = Color3.fromRGB(0,255,0)
            end
            if fovCircle then
                fovCircle.Position = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
                fovCircle.Radius = Config.Combat.FOVSize or 100
                fovCircle.Visible = true
            end
            local vp = cam:WorldToViewportPoint(target.Position)
            if vp and (Vector2.new(vp.X - cam.ViewportSize.X/2, vp.Y - cam.ViewportSize.Y/2)).Magnitude < (Config.Combat.FOVSize or 100) then
                cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, target.Position), Config.Combat.AimSmoothness or 0.5)
            end
        else
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, target.Position), Config.Combat.AimSmoothness or 0.5)
        end
    end
end

local lastShoot = 0
local function shootMurderer()
    local m = getMurderer()
    if not m or not m.Character then return end
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local gun = char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver")) or (bp and (bp:FindFirstChild("Gun") or bp:FindFirstChild("Revolver")))
    if not gun then return end
    if gun.Parent == bp then char.Humanoid:EquipTool(gun); task.wait(0.05) end
    local target = m.Character:FindFirstChild("HumanoidRootPart")
    if target then
        local shoot = gun:FindFirstChild("Shoot") or gun:FindFirstChild("Fire")
        if shoot and shoot:IsA("RemoteEvent") then
            local origin = char.HumanoidRootPart and char.HumanoidRootPart.CFrame or char:GetPivot()
            shoot:FireServer(origin, CFrame.new(target.Position))
        else
            VirtualInputManager:SendMouseButtonEvent(0,0,0,true,game,1)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(0,0,0,false,game,1)
        end
        lastShoot = tick()
    end
end

local function killAura()
    if not Config.Combat.KillAuraEnabled then return end
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local knife = char and char:FindFirstChild("Knife") or (bp and bp:FindFirstChild("Knife"))
    if not knife or not char or not char:FindFirstChild("HumanoidRootPart") then return end
    if knife.Parent == bp then char.Humanoid:EquipTool(knife) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (char.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                if dist <= (Config.Combat.KillAuraRange or 25) then
                    local m, s, h = getMurderer(), getSheriff(), getHero()
                    if p == m or p == s or p == h then
                        knife:Activate()
                        local targetPart = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso")
                        if targetPart then pcall(function() firetouchinterest(targetPart, knife.Handle, 0); firetouchinterest(targetPart, knife.Handle, 1) end) end
                    end
                end
            end
        end
    end
end

local lastDodge = 0
local function autoDodge()
    if not Config.Combat.AutoDodgeEnabled then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "ThrownKnife" and obj:IsA("BasePart") then
            local dist = (hrp.Position - obj.Position).Magnitude
            if dist < 22 and tick() - lastDodge > 0.6 then
                lastDodge = tick()
                local target = hrp.CFrame + hrp.CFrame.RightVector * (Config.Combat.DodgeDistance or 14)
                local wasAnchored = hrp.Anchored
                hrp.Anchored = true
                hrp.CFrame = target
                char:PivotTo(target)
                task.wait(0.04)
                hrp.Anchored = wasAnchored
                break
            end
        end
    end
end

local flingActive = false
local function flingPlayer(target)
    if flingActive then return end
    flingActive = true
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local tChar = target.Character
    local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
    if not hrp or not tHrp or not hum then flingActive = false return end
    local original = hrp.CFrame
    local power = Config.Combat.FlingPower or 1
    for i = 1, 40 do
        hrp.CFrame = tHrp.CFrame * CFrame.new(0, 1.5 + i * 0.5, 0)
        hrp.Velocity = Vector3.new(9e6 * power, 9e6 * 10 * power, 9e6 * power)
        if Config.Combat.FlingSpinning then hrp.RotVelocity = Vector3.new(9e7, 9e7, 9e7) end
        task.wait()
    end
    hrp.CFrame = original
    flingActive = false
end

local jumpConn = nil
local function infiniteJump_toggle(v)
    Config.Combat.InfiniteJumpEnabled = v
    if jumpConn then jumpConn:Disconnect(); jumpConn = nil end
    if v then
        jumpConn = addConnection(UserInputService.JumpRequest:Connect(function()
            if Config.Combat.InfiniteJumpEnabled then
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum:ChangeState("Jumping") end
            end
        end))
    end
end

local function updatePlayerSpeed()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        if Config.Combat.PlayerSpeedEnabled then hum.WalkSpeed = Config.Combat.WalkSpeed or 16 else hum.WalkSpeed = 16 end
        hum.JumpPower = Config.Combat.JumpPower or 50
    end
end

local function noclip_update()
    if Config.Combat.NoclipEnabled then
        local char = LocalPlayer.Character
        if char then for _, part in pairs(char:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end
    end
end

local function invis_toggle(v)
    Config.Combat.InvisEnabled = v
    local char = LocalPlayer.Character
    if not char then return end
    if v then for _, part in pairs(char:GetDescendants()) do if part:IsA("BasePart") then part.LocalTransparencyModifier = 1 end end
    else for _, part in pairs(char:GetDescendants()) do if part:IsA("BasePart") then part.LocalTransparencyModifier = 0 end end end
end

-- ===================== AUTOFARM =====================
local function autoFarmCoins()
    if not Config.AutoFarm.CoinsEnabled then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local coins = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name == "Coin_Highlight" or obj.Name == "CoinContainer" or obj.Name == "Coin") then
            table.insert(coins, obj)
        end
    end
    if #coins == 0 then return end
    local nearest, minDist = nil, math.huge
    for _, coin in ipairs(coins) do
        local dist = (coin.Position - hrp.Position).Magnitude
        if dist < minDist then minDist = dist; nearest = coin end
    end
    if nearest then
        if Config.AutoFarm.FarmMode == "Tween" then
            local tween = TweenService:Create(hrp, TweenInfo.new(minDist / (Config.AutoFarm.FarmSpeed or 35)), {CFrame = nearest.CFrame * CFrame.new(0, 0, 0)})
            tween:Play()
            task.wait(minDist / (Config.AutoFarm.FarmSpeed or 35) + 0.1)
        else
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = Config.AutoFarm.FarmSpeed or 35; hum:MoveTo(nearest.Position) end
            task.wait(1)
        end
    end
end

local function autoKillAll()
    if not Config.AutoFarm.AutoKillEnabled then return end
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local knife = char and char:FindFirstChild("Knife") or (bp and bp:FindFirstChild("Knife"))
    if not knife then return end
    if knife.Parent == bp then char.Humanoid:EquipTool(knife) end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                safeTeleport(p.Character.HumanoidRootPart.CFrame * CFrame.new(0,0,1.5))
                task.wait(Config.AutoFarm.KillDelay or 0.5)
                knife:Activate()
                local target = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso")
                if target then pcall(function() firetouchinterest(target, knife.Handle, 0); firetouchinterest(target, knife.Handle, 1) end) end
                task.wait(0.1)
            end
        end
    end
end

local function emoteSpam()
    if not Config.AutoFarm.EmoteSpamEnabled then return end
    local playEmote = ReplicatedStorage:FindFirstChild("PlayEmote")
    if playEmote and playEmote:IsA("RemoteEvent") then
        playEmote:FireServer("zen")
        task.wait(Config.AutoFarm.EmoteDelay or 0.2)
        playEmote:FireServer("sit")
    end
end

local function autoKnifeThrow()
    if not Config.AutoFarm.AutoThrowEnabled then return end
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local knife = char and char:FindFirstChild("Knife") or (bp and bp:FindFirstChild("Knife"))
    if not knife then return end
    local target = getMurderer() or getSheriff()
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        local throw = knife:FindFirstChild("Throw") or knife:FindFirstChild("KnifeThrown")
        if throw and throw:IsA("RemoteEvent") then
            throw:FireServer(CFrame.new(char.HumanoidRootPart.Position, target.Character.HumanoidRootPart.Position), CFrame.new(target.Character.HumanoidRootPart.Position))
        end
    end
end

local grabbing = false
local function autoGrabGun()
    if not Config.AutoFarm.AutoGrabEnabled or grabbing then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if (char and (char:FindFirstChild("Gun") or char:FindFirstChild("Revolver"))) or (bp and (bp:FindFirstChild("Gun") or bp:FindFirstChild("Revolver"))) then return end
    local gunDrop = workspace:FindFirstChild("GunDrop", true) or workspace:FindFirstChild("DroppedGun", true)
    if not gunDrop then return end
    grabbing = true
    local original = hrp.CFrame
    if Config.AutoFarm.GrabMode == "Teleport" then
        hrp.CFrame = gunDrop.CFrame * CFrame.new(0,-1,0)
        if firetouchinterest then pcall(function() firetouchinterest(hrp, gunDrop, 0); firetouchinterest(hrp, gunDrop, 1) end) end
        task.wait(0.15)
        hrp.CFrame = original
    else
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:MoveTo(gunDrop.Position) end
        task.wait(1)
    end
    grabbing = false
end

-- ===================== БЭКГРАУНД ЦИКЛЫ =====================
addConnection(RunService.Heartbeat:Connect(function()
    pcall(function()
        if Config.Visuals.HatEnabled then hat_update() end
        if Config.Visuals.TrailEnabled then trail_update() end
        if Config.Visuals.FFEnabled then ff_update() end
        if Config.Combat.PlayerSpeedEnabled or Config.Combat.JumpPower then updatePlayerSpeed() end
        if Config.Combat.NoclipEnabled then noclip_update() end
        if Config.Combat.KillAuraEnabled then killAura() end
        if Config.Combat.AutoDodgeEnabled then autoDodge() end
        if Config.Combat.AutoShootEnabled and tick() - lastShoot > (Config.Combat.ShootDelay or 0.1) then shootMurderer() end
        if Config.AutoFarm.CoinsEnabled then autoFarmCoins() end
        if Config.AutoFarm.EmoteSpamEnabled then emoteSpam() end
        if Config.AutoFarm.AutoThrowEnabled then autoKnifeThrow() end
        if Config.AutoFarm.AutoGrabEnabled then autoGrabGun() end
        updateESP()
    end)
end))

addConnection(RunService.RenderStepped:Connect(function()
    if Config.Combat.AimbotEnabled then updateAimbot() end
end))

-- ===================== СОБЫТИЯ ПЕРСОНАЖА =====================
addConnection(LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if Config.Visuals.HatEnabled then hat_add(char) end
    if Config.Visuals.TrailEnabled then trail_add(char) end
    if Config.Visuals.FFEnabled then ff_apply(char) end
    if Config.Visuals.AuraTrailerEnabled then auraTrailer_toggle(true) end
    if Config.Combat.InvisEnabled then invis_toggle(true) end
end))

-- ===================== ЗАГРУЗКА =====================
print("✅ SolyankaPaste v4.0 loaded!")
WindUI:Notify({Title = "SolyankaPaste", Content = "Loaded successfully!", Icon = "sparkles", Duration = 3})
