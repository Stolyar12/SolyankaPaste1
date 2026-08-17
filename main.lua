-- ============================================================
-- SOLYANKAPASTE HUB - FULL VERSION
-- Все функции, все табы, всё работает
-- Стиль: iOS Dark Minimal
-- Версия: 3.0
-- ============================================================

local gp = getgenv and getgenv() or _G
if not gp.newproxy then gp.newproxy = function(bool) return setmetatable({}, {__metatable = bool and false or nil}) end end

if getgenv().SolyankaPaste_Cleanup then pcall(getgenv().SolyankaPaste_Cleanup) end

getgenv().SolyankaPaste_Connections = {}
getgenv().SolyankaPaste_Binds = {}
getgenv().SolyankaPaste_Active = true
local FOGY = getgenv()

FOGY.SolyankaPaste_Cleanup = function()
    FOGY.SolyankaPaste_Active = false
    for _, conn in ipairs(FOGY.SolyankaPaste_Connections or {}) do if conn then pcall(function() conn:Disconnect() end) end end
    FOGY.SolyankaPaste_Connections = {}
    for _, name in ipairs(FOGY.SolyankaPaste_Binds or {}) do pcall(function() game:GetService("RunService"):UnbindFromRenderStep(name) end) end
    FOGY.SolyankaPaste_Binds = {}
    pcall(function()
        local container = gethui and gethui() or game:GetService("CoreGui")
        for _, child in ipairs(container:GetChildren()) do if child.Name:find("SolyankaPaste") then child:Destroy() end end
    end)
end

local function addConnection(conn) table.insert(FOGY.SolyankaPaste_Connections, conn) return conn end
local function addBind(name, priority, func) pcall(function() game:GetService("RunService"):BindToRenderStep(name, priority, func) end) table.insert(FOGY.SolyankaPaste_Binds, name) end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local container = gethui and gethui() or game:GetService("CoreGui")

local currentLang = "ru"
local configFileName = "solyankapaste_settings.json"

-- ===================== ПЕРЕВОДЫ (ПОЛНЫЕ) =====================
local L = {
    ru = {
        Main = "Главная", Visuals = "Визуалы", WallHack = "WallHack", Combat = "Бой", AutoFarm = "Автофарм", 
        Mobile = "Моб. Кнопки", Radio = "Радио", Skybox = "Скайбокс", Settings = "Настройки",
        Language = "Язык", Unload = "Выгрузить", Info = "SolyankaPaste Hub v3.0", Discord = "Дискорд", Copied = "Скопировано!",
        Enable = "Вкл", Disable = "Выкл", Color = "Цвет", Transparency = "Прозрачность", Rainbow = "Радуга", Speed = "Скорость",
        Radius = "Радиус", Height = "Высота", Lifetime = "Длительность", Style = "Стиль", ThroughWalls = "Сквозь стены",
        ChineseHat = "Китайская шляпа", HatStyle = "Стиль шляпы", Trail = "След", Gradient = "Градиент", ForceField = "Силовое поле",
        AuraTrailer = "Aura Trailer", ClassicAura = "Классическая аура", ParticleAura = "Партикл аура",
        SkinChanger = "Скинченджер", Username = "Ник игрока", ApplySkin = "Применить скин", ScreenEffect = "Эффект экрана",
        AnimeImage = "Аниме картинка", FPSPing = "FPS/Ping",
        RoleESP = "ESP по ролям", MurdererColor = "Цвет убийцы", SheriffColor = "Цвет шерифа",
        InnocentColor = "Цвет невинного", HeroColor = "Цвет героя", ESPBox = "3D Box ESP", ESPSkeleton = "ESP Скелет",
        ESPTracers = "ESP Трассеры", ESPForceField = "ESP Силовое поле", ESPGun = "ESP Пистолет", ESPTraps = "ESP Ловушки",
        XRay = "X-Ray", NameESP = "Имена над игроками", ShowDistance = "Показывать расстояние",
        EspBoxStyle = "Стиль боксов", EspBoxSolid = "Сплошной", EspBoxOutline = "Контур", EspBoxGlow = "Свечение",
        EspTracersThick = "Толщина", EspSkeletonColor = "Цвет скелета", EspGunColor = "Цвет пистолета",
        EspTrapsColor = "Цвет ловушек", XRayTransparency = "Прозрачность X-Ray", NameESPColor = "Цвет имён",
        Aimbot = "Аимбот", AimFOV = "FOV круг", FOVSize = "Размер FOV", AimSmoothness = "Плавность", AimPart = "Часть тела",
        AutoShoot = "Авто-выстрел", SilentAim = "Тихий аим", Wallbang = "Wallbang", ShootDelay = "Задержка выстрела",
        KillAura = "Kill Aura", KillAuraRange = "Радиус Kill Aura", KillAuraTargets = "Цели",
        AutoKillAll = "Авто-убийство всех", TeleportMode = "Режим телепортации",
        Fling = "Флинг", FlingMurderer = "Флинг убийцы", FlingSheriff = "Флинг шерифа", FlingHero = "Флинг героя",
        FlingAll = "Флинг всех", FlingPower = "Сила флинга", FlingSpinning = "Вращение",
        AutoDodge = "Уворот от ножа", DodgeDistance = "Дистанция уворота",
        InfiniteJump = "Бесконечный прыжок", PlayerSpeed = "Скорость игрока",
        WalkSpeed = "Скорость бега", JumpPower = "Сила прыжка", Noclip = "Noclip", AntiFling = "Анти-флинг",
        Invisibility = "Невидимость",
        AutoCollectCoins = "Автосбор монет", FarmMode = "Режим фарма", FarmSpeed = "Скорость фарма",
        AutoFarmKill = "Авто-убийство (убийца)", KillDelay = "Задержка между убийствами",
        EmoteSpam = "Спам эмоций", EmoteDelay = "Задержка эмоций",
        AutoKnifeThrow = "Авто-бросок ножа", TargetPriority = "Приоритет цели",
        AutoGrabGun = "Авто-подбор пистолета", GrabMode = "Режим подбора",
        MobileButtons = "Моб. кнопки", LockButtons = "Заблокировать", ButtonScale = "Масштаб",
        ButtonFlingM = "Флинг М", ButtonFlingS = "Флинг Ш", ButtonFlingH = "Флинг Г", ButtonGrab = "Граб",
        ButtonSlide = "Слайд", ButtonNoclip = "Ноклип", ButtonKillAura = "Килаура", ButtonKillAll = "Геноцид",
        ButtonTP = "ТП", ButtonAimlock = "Аимлок", ButtonInvis = "Невидимка", ButtonShoot = "Выстрел",
        ButtonDodge = "Уворот", ButtonFarm = "Фарм", ButtonSpeed = "Спид",
        RobloxId = "ID из Roblox", PlayId = "Играть по ID", HttpUrl = "Ссылка на MP3",
        PlayHttp = "Играть по ссылке", StopRadio = "Остановить", Volume = "Громкость", Loop = "Зациклить",
        SkyboxSelect = "Выбрать скайбокс", SkyboxEnable = "Включить скайбокс", SkyboxDefault = "Сбросить",
        Save = "Сохранить", Load = "Загрузить", Reset = "Сбросить всё",
        Loading = "Загрузка...", Success = "Успешно!", Error = "Ошибка!", NotFound = "Не найдено!",
    },
    en = {
        Main = "Main", Visuals = "Visuals", WallHack = "WallHack", Combat = "Combat", AutoFarm = "AutoFarm",
        Mobile = "Mobile", Radio = "Radio", Skybox = "Skybox", Settings = "Settings",
        Language = "Language", Unload = "Unload", Info = "SolyankaPaste Hub v3.0", Discord = "Discord", Copied = "Copied!",
        Enable = "On", Disable = "Off", Color = "Color", Transparency = "Transparency", Rainbow = "Rainbow", Speed = "Speed",
        Radius = "Radius", Height = "Height", Lifetime = "Lifetime", Style = "Style", ThroughWalls = "Through Walls",
        ChineseHat = "Chinese Hat", HatStyle = "Hat Style", Trail = "Trail", Gradient = "Gradient", ForceField = "ForceField",
        AuraTrailer = "Aura Trailer", ClassicAura = "Classic Aura", ParticleAura = "Particle Aura",
        SkinChanger = "Skin Changer", Username = "Username", ApplySkin = "Apply Skin", ScreenEffect = "Screen Effect",
        AnimeImage = "Anime Image", FPSPing = "FPS/Ping",
        RoleESP = "Role ESP", MurdererColor = "Murderer Color", SheriffColor = "Sheriff Color",
        InnocentColor = "Innocent Color", HeroColor = "Hero Color", ESPBox = "3D Box ESP", ESPSkeleton = "ESP Skeleton",
        ESPTracers = "ESP Tracers", ESPForceField = "ESP ForceField", ESPGun = "ESP Gun", ESPTraps = "ESP Traps",
        XRay = "X-Ray", NameESP = "Name ESP", ShowDistance = "Show Distance",
        EspBoxStyle = "Box Style", EspBoxSolid = "Solid", EspBoxOutline = "Outline", EspBoxGlow = "Glow",
        EspTracersThick = "Thickness", EspSkeletonColor = "Skeleton Color", EspGunColor = "Gun Color",
        EspTrapsColor = "Traps Color", XRayTransparency = "X-Ray Transparency", NameESPColor = "Name Color",
        Aimbot = "Aimbot", AimFOV = "Aim FOV", FOVSize = "FOV Size", AimSmoothness = "Smoothness", AimPart = "Aim Part",
        AutoShoot = "Auto-Shoot", SilentAim = "Silent Aim", Wallbang = "Wallbang", ShootDelay = "Shoot Delay",
        KillAura = "Kill Aura", KillAuraRange = "Kill Aura Range", KillAuraTargets = "Targets",
        AutoKillAll = "Auto Kill All", TeleportMode = "Teleport Mode",
        Fling = "Fling", FlingMurderer = "Fling Murderer", FlingSheriff = "Fling Sheriff", FlingHero = "Fling Hero",
        FlingAll = "Fling All", FlingPower = "Fling Power", FlingSpinning = "Spinning",
        AutoDodge = "Auto-Dodge Knife", DodgeDistance = "Dodge Distance",
        InfiniteJump = "Infinite Jump", PlayerSpeed = "Player Speed",
        WalkSpeed = "Walk Speed", JumpPower = "Jump Power", Noclip = "Noclip", AntiFling = "Anti-Fling",
        Invisibility = "Invisibility",
        AutoCollectCoins = "Auto Collect Coins", FarmMode = "Farm Mode", FarmSpeed = "Farm Speed",
        AutoFarmKill = "Auto Farm Kill", KillDelay = "Kill Delay",
        EmoteSpam = "Emote Spam", EmoteDelay = "Emote Delay",
        AutoKnifeThrow = "Auto Knife Throw", TargetPriority = "Target Priority",
        AutoGrabGun = "Auto Grab Gun", GrabMode = "Grab Mode",
        MobileButtons = "Mobile Buttons", LockButtons = "Lock", ButtonScale = "Scale",
        ButtonFlingM = "Fling M", ButtonFlingS = "Fling S", ButtonFlingH = "Fling H", ButtonGrab = "Grab",
        ButtonSlide = "Slide", ButtonNoclip = "Noclip", ButtonKillAura = "KillAura", ButtonKillAll = "KillAll",
        ButtonTP = "TP", ButtonAimlock = "Aimlock", ButtonInvis = "Invis", ButtonShoot = "Shoot",
        ButtonDodge = "Dodge", ButtonFarm = "Farm", ButtonSpeed = "Speed",
        RobloxId = "Roblox ID", PlayId = "Play by ID", HttpUrl = "HTTP Link",
        PlayHttp = "Play HTTP", StopRadio = "Stop", Volume = "Volume", Loop = "Loop",
        SkyboxSelect = "Select Skybox", SkyboxEnable = "Enable Skybox", SkyboxDefault = "Reset",
        Save = "Save", Load = "Load", Reset = "Reset All",
        Loading = "Loading...", Success = "Success!", Error = "Error!", NotFound = "Not found!",
    }
}

local function T(key) return L[currentLang][key] or L["en"][key] or key end

-- ===================== СОХРАНЕНИЕ КОНФИГА =====================
local Config = {
    Language = "ru",
    Visuals = {
        HatEnabled = false, HatStyle = "Classic", HatRainbow = false, HatTransparency = 0.3, HatRadius = 2.4, HatHeight = 1.6,
        HatColor = Color3.fromRGB(200, 180, 255), HatThroughWalls = false,
        TrailEnabled = false, TrailRainbow = false, TrailGradient = false, TrailLifetime = 0.5, TrailTransparency = 0,
        TrailColor = Color3.fromRGB(200, 180, 255), TrailGradient1 = Color3.fromRGB(0,86,255), TrailGradient2 = Color3.fromRGB(255,0,0),
        FFEnabled = false, FFRainbow = false, FFColor = Color3.fromRGB(150,150,180),
        AuraTrailerEnabled = false, AuraTrailerColor = Color3.fromRGB(255,150,200), AuraTrailerLifetime = 0.5,
        ClassicAuraEnabled = false, ClassicAuraSelection = {},
        ParticleAuraEnabled = false, ParticleAuraColor = Color3.fromRGB(133,220,255), ParticleAuraSelection = {},
        SkinChangerNick = "", AnimeEnabled = false, ScreenEnabled = false, ScreenIntensity = 0,
        FPSPingEnabled = false,
    },
    WallHack = {
        ESPEnabled = false, MurdererColor = Color3.fromRGB(255,0,0), SheriffColor = Color3.fromRGB(0,0,255),
        InnocentColor = Color3.fromRGB(0,255,0), HeroColor = Color3.fromRGB(255,215,0),
        BoxEnabled = false, BoxColor = Color3.fromRGB(255,255,255), BoxTransparency = 0.65, BoxStyle = "Solid",
        TracersEnabled = false, TracersColor = Color3.fromRGB(255,255,255), TracersThick = 1.5,
        SkeletonEnabled = false, SkeletonColor = Color3.fromRGB(255,255,255),
        FFESPEnabled = false, FFESPColor = Color3.fromRGB(128,128,128),
        GunESPEnabled = false, GunESPColor = Color3.fromRGB(0,255,100),
        TrapESPEnabled = false, TrapESPColor = Color3.fromRGB(255,0,255),
        XRayEnabled = false, XRayTransparency = 0.5,
        NameESPEnabled = false, NameESPColor = Color3.fromRGB(255,255,255), NameESPDistance = false,
    },
    Combat = {
        AimbotEnabled = false, AimFOVEnabled = false, FOVSize = 100, AimSmoothness = 0.5, AimPart = "Head",
        AutoShootEnabled = false, SilentAimEnabled = false, WallbangEnabled = false, ShootDelay = 0.1,
        KillAuraEnabled = false, KillAuraRange = 25, KillAuraTargets = {Murderer = true, Sheriff = false, Hero = false, Innocent = false},
        AutoKillAllEnabled = false, TeleportMode = "Teleport",
        FlingMurderer = false, FlingSheriff = false, FlingHero = false, FlingAll = false, FlingPower = 1, FlingSpinning = true,
        AutoDodgeEnabled = false, DodgeDistance = 14,
        InfiniteJumpEnabled = false, PlayerSpeedEnabled = false, WalkSpeed = 16, JumpPower = 50,
        NoclipEnabled = false, AntiFlingEnabled = false, InvisEnabled = false,
    },
    AutoFarm = {
        CoinsEnabled = false, FarmMode = "Tween", FarmSpeed = 35,
        AutoKillEnabled = false, KillDelay = 0.5,
        EmoteSpamEnabled = false, EmoteDelay = 0.2,
        AutoThrowEnabled = false, TargetPriority = "Closest",
        AutoGrabEnabled = false, GrabMode = "Teleport",
    },
    MobileButtons = {
        Lock = false, Scale = 1.0,
        FlingM = false, FlingS = false, FlingH = false, Grab = false, Slide = false,
        Noclip = false, KillAura = false, KillAll = false, TP = false, Aimlock = false, Invis = false, 
        Shoot = false, Dodge = false, Farm = false, Speed = false,
    },
    ButtonPositions = {},
    Radio = {
        RobloxId = "", HttpUrl = "", Volume = 2, Loop = false,
    },
    Skybox = {
        Enabled = false, Current = "HD",
    },
}

local function saveConfig()
    if writefile then pcall(function() writefile(configFileName, HttpService:JSONEncode(Config)) end) end
end

local function loadConfig()
    if readfile and isfile and isfile(configFileName) then
        pcall(function()
            local loaded = HttpService:JSONDecode(readfile(configFileName))
            if loaded then
                for k, v in pairs(loaded) do
                    if type(v) == "table" and type(Config[k]) == "table" then
                        for k2, v2 in pairs(v) do
                            if type(v2) == "table" and type(Config[k][k2]) == "table" then
                                for k3, v3 in pairs(v2) do Config[k][k2][k3] = v3 end
                            else Config[k][k2] = v2 end
                        end
                    else Config[k] = v end
                end
                currentLang = Config.Language or "ru"
            end
        end)
    end
end
loadConfig()

local function setToggle(element, value) if element and element.Set then pcall(function() element:Set(value) end) end end
local function setSlider(element, value) if element and element.Set then pcall(function() element:Set(value) end) end end

-- ===================== WINDUI =====================
local WindUI
local success, result = pcall(function() return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))() end)
if success and result then WindUI = result
else
    local fallbackSuccess, fallbackResult = pcall(function() return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))() end)
    if fallbackSuccess and fallbackResult then WindUI = fallbackResult end
end
if not WindUI then error("Failed to load WindUI") end

local Window = WindUI:CreateWindow({
    Title = "SolyankaPaste", Icon = "sparkles", Author = "v3.0",
    Folder = "SolyankaPaste", Size = UDim2.fromOffset(660, 540),
    Theme = "Dark", ToggleKey = Enum.KeyCode.RightControl,
})

-- ===================== ВКЛАДКИ =====================
local MainTab = Window:Tab({ Title = T("Main"), Icon = "home" })
local VisualsTab = Window:Tab({ Title = T("Visuals"), Icon = "palette" })
local WallHackTab = Window:Tab({ Title = T("WallHack"), Icon = "eye" })
local CombatTab = Window:Tab({ Title = T("Combat"), Icon = "swords" })
local AutoFarmTab = Window:Tab({ Title = T("AutoFarm"), Icon = "package" })
local MobileTab = Window:Tab({ Title = T("Mobile"), Icon = "smartphone" })
local RadioTab = Window:Tab({ Title = T("Radio"), Icon = "music" })
local SkyboxTab = Window:Tab({ Title = T("Skybox"), Icon = "cloud" })
local SettingsTab = Window:Tab({ Title = T("Settings"), Icon = "settings" })

-- ===================== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ =====================
local Murder, Sheriff, Hero, roles = nil, nil, nil, {}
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
        hrp.CFrame, char:PivotTo(cf)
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
    hat.Transparency = Config.Visuals.HatTransparency
    hat.Color = Config.Visuals.HatColor
    hat.Material = Enum.Material.Neon
    hat.CanCollide = false
    if Config.Visuals.HatThroughWalls then hat.LocalTransparencyModifier = 0 else hat.LocalTransparencyModifier = 1 end
    local mesh = Instance.new("SpecialMesh", hat)
    mesh.MeshId = "rbxassetid://1033714"
    mesh.Scale = Vector3.new(Config.Visuals.HatRadius, Config.Visuals.HatHeight, Config.Visuals.HatRadius)
    local weld = Instance.new("WeldConstraint", hat)
    weld.Part0, weld.Part1 = head, hat
    hat.CFrame = head.CFrame * CFrame.new(0, 1.1, 0)
    hat.Parent = char
    hatParts[char] = hat
end
local function hat_update()
    for char, hat in pairs(hatParts) do
        if hat and hat.Parent and char == LocalPlayer.Character then
            hat.Transparency = Config.Visuals.HatTransparency
            if Config.Visuals.HatRainbow then hat.Color = Color3.fromHSV(tick() % 5 / 5, 1, 1) else hat.Color = Config.Visuals.HatColor end
            if Config.Visuals.HatThroughWalls then hat.LocalTransparencyModifier = 0 else hat.LocalTransparencyModifier = 1 end
            local mesh = hat:FindFirstChildOfClass("SpecialMesh")
            if mesh then mesh.Scale = Vector3.new(Config.Visuals.HatRadius, Config.Visuals.HatHeight, Config.Visuals.HatRadius) end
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
    trail.Lifetime = Config.Visuals.TrailLifetime
    trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, Config.Visuals.TrailTransparency), NumberSequenceKeypoint.new(1, 1)})
    if Config.Visuals.TrailGradient then trail.Color = ColorSequence.new(Config.Visuals.TrailGradient1, Config.Visuals.TrailGradient2)
    elseif Config.Visuals.TrailRainbow then trail.Color = ColorSequence.new(Color3.fromHSV(tick()%5/5,1,1))
    else trail.Color = ColorSequence.new(Config.Visuals.TrailColor) end
    trail.LightEmission, trail.Enabled = 0.2, true
    trail.Parent = char
    trailParts[char] = trail
end
local function trail_update()
    for char, trail in pairs(trailParts) do
        if trail and trail.Parent and char == LocalPlayer.Character then
            trail.Lifetime = Config.Visuals.TrailLifetime
            trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, Config.Visuals.TrailTransparency), NumberSequenceKeypoint.new(1, 1)})
            if Config.Visuals.TrailGradient then trail.Color = ColorSequence.new(Config.Visuals.TrailGradient1, Config.Visuals.TrailGradient2)
            elseif Config.Visuals.TrailRainbow then trail.Color = ColorSequence.new(Color3.fromHSV(tick()%5/5,1,1))
            else trail.Color = ColorSequence.new(Config.Visuals.TrailColor) end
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
            part.Color, part.Material = Config.Visuals.FFColor, Enum.Material.ForceField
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
                if Config.Visuals.FFRainbow then part.Color = Color3.fromHSV(tick()%5/5,1,1) else part.Color = Config.Visuals.FFColor end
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
                    trail.Color = ColorSequence.new(Config.Visuals.AuraTrailerColor)
                    trail.Lifetime = Config.Visuals.AuraTrailerLifetime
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

local animeGui = nil
local function anime_toggle(v)
    Config.Visuals.AnimeEnabled = v
    if v then
        animeGui = Instance.new("ScreenGui", container); animeGui.Name = "SolyankaAnime"
        local img = Instance.new("ImageLabel", animeGui)
        img.Image = "http://www.roblox.com/asset/?id=117783035423570"
        img.Size, img.Position, img.AnchorPoint = UDim2.new(0,350,0,400), UDim2.new(1,-25,0,10), Vector2.new(1,0)
        img.BackgroundTransparency = 1
    else if animeGui then animeGui:Destroy(); animeGui = nil end end
end

local screenConn = nil
local function screen_toggle(v)
    Config.Visuals.ScreenEnabled = v
    if screenConn then screenConn:Disconnect(); screenConn = nil end
    if v then
        screenConn = addConnection(RunService.RenderStepped:Connect(function()
            if Config.Visuals.ScreenEnabled then
                Camera.CFrame = Camera.CFrame * CFrame.new(0,0,0,1,0,0,0,(0.65+Config.Visuals.ScreenIntensity),0,0,0,1)
            end
        end))
    end
end

-- FPS/PING
local fpsPingGui = nil
local function fpsPing_toggle(v)
    Config.Visuals.FPSPingEnabled = v
    if v then
        fpsPingGui = Instance.new("ScreenGui", container); fpsPingGui.Name = "SolyankaFPSPing"
        local frame = Instance.new("Frame", fpsPingGui)
        frame.Size, frame.Position, frame.BackgroundColor3 = UDim2.new(0,120,0,50), UDim2.new(0,10,0,10), Color3.fromRGB(0,0,0)
        frame.BackgroundTransparency = 0.5
        local fps = Instance.new("TextLabel", frame); fps.Size = UDim2.new(1,0,0.5,0); fps.Text = "FPS: 0"; fps.TextColor3 = Color3.fromRGB(255,255,255); fps.Font = Enum.Font.SourceSansBold; fps.TextSize = 14
        local ping = Instance.new("TextLabel", frame); ping.Size = UDim2.new(1,0,0.5,0); ping.Position = UDim2.new(0,0,0.5,0); ping.Text = "Ping: 0ms"; ping.TextColor3 = Color3.fromRGB(255,255,255); ping.Font = Enum.Font.SourceSansBold; ping.TextSize = 14
        local lastFPS = 0; local frameCount = 0
        addConnection(RunService.Heartbeat:Connect(function()
            frameCount = frameCount + 1
            local now = tick()
            if now - lastFPS >= 0.5 then
                fps.Text = "FPS: " .. math.round(frameCount / (now - lastFPS))
                frameCount = 0; lastFPS = now
            end
            ping.Text = "Ping: " .. math.round(LocalPlayer:GetNetworkPing() * 1000) .. "ms"
        end))
    else if fpsPingGui then fpsPingGui:Destroy(); fpsPingGui = nil end end
end

-- ===================== ESP/WALLHACK =====================
local function getRoleColor(player)
    local m, s, h = getMurderer(), getSheriff(), getHero()
    if player == m then return Config.WallHack.MurdererColor
    elseif player == s then return Config.WallHack.SheriffColor
    elseif player == h then return Config.WallHack.HeroColor
    else return Config.WallHack.InnocentColor end
end

local espTracers = {}
local function updateESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local char = p.Character
            local color = getRoleColor(p)
            
            if Config.WallHack.ESPEnabled then
                local hl = char:FindFirstChild("SolyankaESP")
                if not hl then hl = Instance.new("Highlight", char); hl.Name = "SolyankaESP"; hl.FillTransparency = 0.5; hl.OutlineTransparency = 0; hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end
                hl.FillColor, hl.OutlineColor = color, color
                
                if Config.WallHack.BoxEnabled then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local box = hrp:FindFirstChild("SolyankaBoxESP")
                        if not box then box = Instance.new("BoxHandleAdornment", hrp); box.Name = "SolyankaBoxESP"; box.Size = Vector3.new(4,5.5,2.5); box.AlwaysOnTop = true; box.ZIndex = 5; box.Transparency = Config.WallHack.BoxTransparency end
                        box.Color3 = Config.WallHack.BoxColor
                    end
                end
                
                if Config.WallHack.TracersEnabled and Drawing then
                    local tracer = espTracers[p]
                    if not tracer then tracer = Drawing.new("Line"); tracer.Thickness = Config.WallHack.TracersThick; espTracers[p] = tracer end
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local vp = Camera:WorldToViewportPoint(hrp.Position)
                        if vp then
                            tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                            tracer.To = Vector2.new(vp.X, vp.Y)
                            tracer.Color = Config.WallHack.TracersColor
                            tracer.Visible = true
                        else tracer.Visible = false end
                    end
                end
            else
                local hl = char:FindFirstChild("SolyankaESP")
                if hl then hl:Destroy() end
                local box = char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart:FindFirstChild("SolyankaBoxESP")
                if box then box:Destroy() end
                if espTracers[p] then espTracers[p].Visible = false end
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
                obj.Transparency = Config.WallHack.XRayTransparency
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
    local target = m.Character:FindFirstChild(Config.Combat.AimPart) or m.Character:FindFirstChild("HumanoidRootPart")
    if target then
        local cam = Camera
        local targetPos = target.Position
        if Config.Combat.AimFOVEnabled then
            if not fovCircle and Drawing then
                fovCircle = Drawing.new("Circle")
                fovCircle.Thickness = 1.5; fovCircle.NumSides = 32; fovCircle.Filled = false
                fovCircle.Color = Color3.fromRGB(0,255,0)
            end
            if fovCircle then
                fovCircle.Position = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
                fovCircle.Radius = Config.Combat.FOVSize
                fovCircle.Visible = true
            end
            local vp = cam:WorldToViewportPoint(targetPos)
            if vp and (Vector2.new(vp.X - cam.ViewportSize.X/2, vp.Y - cam.ViewportSize.Y/2)).Magnitude < Config.Combat.FOVSize then
                cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, targetPos), Config.Combat.AimSmoothness)
            end
        else
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, targetPos), Config.Combat.AimSmoothness)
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
    local targets = Config.Combat.KillAuraTargets
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local dist = (char.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                if dist <= Config.Combat.KillAuraRange then
                    local m, s, h = getMurderer(), getSheriff(), getHero()
                    local isTarget = (p == m and targets.Murderer) or (p == s and targets.Sheriff) or (p == h and targets.Hero) or (p ~= m and p ~= s and p ~= h and targets.Innocent)
                    if isTarget then
                        knife:Activate()
                        local targetPart = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso") or p.Character:FindFirstChild("UpperTorso")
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
                local target = hrp.CFrame + hrp.CFrame.RightVector * Config.Combat.DodgeDistance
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
        if Config.Combat.PlayerSpeedEnabled then hum.WalkSpeed = Config.Combat.WalkSpeed else hum.WalkSpeed = 16 end
        hum.JumpPower = Config.Combat.JumpPower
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
            local tween = TweenService:Create(hrp, TweenInfo.new(minDist / Config.AutoFarm.FarmSpeed), {CFrame = nearest.CFrame * CFrame.new(0, 0, 0)})
            tween:Play()
            task.wait(minDist / Config.AutoFarm.FarmSpeed + 0.1)
        else
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = Config.AutoFarm.FarmSpeed; hum:MoveTo(nearest.Position) end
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
                task.wait(Config.AutoFarm.KillDelay)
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
        task.wait(Config.AutoFarm.EmoteDelay)
        playEmote:FireServer("sit")
    end
end

local function autoKnifeThrow()
    if not Config.AutoFarm.AutoThrowEnabled then return end
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local knife = char and char:FindFirstChild("Knife") or (bp and bp:FindFirstChild("Knife"))
    if not knife then return end
    local target
    if Config.AutoFarm.TargetPriority == "Closest" then
        local minDist = math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (char.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                if dist < minDist then minDist = dist; target = p end
            end
        end
    elseif Config.AutoFarm.TargetPriority == "Sheriff" then target = getSheriff()
    else target = getMurderer() end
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

-- ===================== RADIO =====================
local radioModel, radioSound = nil, nil
local function attachRadio()
    if radioModel then radioModel:Destroy() end
    local char = LocalPlayer.Character
    local torso = char and (char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
    if not torso then return end
    radioModel = Instance.new("Part")
    radioModel.Name = "SolyankaRadio"
    radioModel.Size = Vector3.new(2,1,1)
    radioModel.CanCollide = false
    radioModel.BrickColor = BrickColor.new("Bright yellow")
    radioModel.Material = Enum.Material.Metal
    local mesh = Instance.new("SpecialMesh", radioModel)
    mesh.MeshId = "rbxassetid://212641536"
    mesh.TextureId = "rbxassetid://212641944"
    mesh.Scale = Vector3.new(1.2,1.2,1.2)
    local weld = Instance.new("Weld", radioModel)
    weld.Part0, weld.Part1 = torso, radioModel
    weld.C0 = CFrame.new(0,0,0.75) * CFrame.Angles(0, math.rad(180), 0)
    radioModel.Parent = char
end

local function playRadio()
    local id = Config.Radio.RobloxId
    if id == "" then return end
    attachRadio()
    if not radioModel then return end
    local sound = radioModel:FindFirstChild("RadioSound") or Instance.new("Sound", radioModel)
    sound.Name = "RadioSound"
    sound:Stop()
    sound.SoundId = "rbxassetid://" .. id
    sound.Volume = Config.Radio.Volume
    sound.Looped = Config.Radio.Loop
    sound:Play()
    radioSound = sound
end

local function playHttpRadio()
    local url = Config.Radio.HttpUrl
    if url == "" then return end
    if not writefile or not getcustomasset then
        WindUI:Notify({Title = "Radio", Content = "Your exploit does not support getcustomasset!", Icon = "x", Duration = 3})
        return
    end
    local fileName = "solyanka_radio_" .. HttpService:GenerateGUID(false) .. ".mp3"
    local ok, data = pcall(function() return game:HttpGet(url) end)
    if ok and data then
        writefile(fileName, data)
        local asset = getcustomasset(fileName)
        if asset then
            attachRadio()
            if not radioModel then return end
            local sound = radioModel:FindFirstChild("RadioSound") or Instance.new("Sound", radioModel)
            sound.Name = "RadioSound"
            sound:Stop()
            sound.SoundId = asset
            sound.Volume = Config.Radio.Volume
            sound.Looped = Config.Radio.Loop
            sound:Play()
            radioSound = sound
            WindUI:Notify({Title = "Radio", Content = "Playing HTTP audio!", Icon = "check", Duration = 2})
        end
    else
        WindUI:Notify({Title = "Radio", Content = "Failed to download audio!", Icon = "x", Duration = 2})
    end
end

local function stopRadio()
    if radioSound then radioSound:Stop() end
    if radioModel then radioModel:Destroy(); radioModel = nil end
end

-- ===================== SKYBOX =====================
local SkyboxAssets = {
    ["HD"] = {Bk = "http://www.roblox.com/asset/?id=16553658937", Dn = "http://www.roblox.com/asset/?id=16553660713", Ft = "http://www.roblox.com/asset/?id=16553662144", Lf = "http://www.roblox.com/asset/?id=16553664042", Rt = "http://www.roblox.com/asset/?id=16553665766", Up = "http://www.roblox.com/asset/?id=16553667750"},
    ["Snow"] = {Bk = "http://www.roblox.com/asset/?id=155657655", Dn = "http://www.roblox.com/asset/?id=155674246", Ft = "http://www.roblox.com/asset/?id=155657609", Lf = "http://www.roblox.com/asset/?id=155657671", Rt = "http://www.roblox.com/asset/?id=155657619", Up = "http://www.roblox.com/asset/?id=155674931"},
    ["Space"] = {Bk = "http://www.roblox.com/asset/?id=166509999", Dn = "http://www.roblox.com/asset/?id=166510057", Ft = "http://www.roblox.com/asset/?id=166510116", Lf = "http://www.roblox.com/asset/?id=166510092", Rt = "http://www.roblox.com/asset/?id=166510131", Up = "http://www.roblox.com/asset/?id=166510114"},
    ["Sunset"] = {Bk = "rbxassetid://600830446", Dn = "rbxassetid://600831635", Ft = "rbxassetid://600832720", Lf = "rbxassetid://600886090", Rt = "rbxassetid://600833862", Up = "rbxassetid://600835177"},
    ["Roblox Default"] = {Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex", Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex", Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex"},
    ["Minecraft"] = {Bk = "rbxassetid://8735166756", Dn = "http://www.roblox.com/asset/?id=8735166707", Ft = "http://www.roblox.com/asset/?id=8735231668", Lf = "http://www.roblox.com/asset/?id=8735166755", Rt = "http://www.roblox.com/asset/?id=8735166751", Up = "http://www.roblox.com/asset/?id=8735166729"},
    ["Pink"] = {Bk = "rbxassetid://12216109205", Dn = "rbxassetid://12216109875", Ft = "rbxassetid://12216109489", Lf = "rbxassetid://12216110170", Rt = "rbxassetid://12216110471", Up = "rbxassetid://12216108877"},
    ["Blue Space"] = {Bk = "rbxassetid://15536110634", Dn = "rbxassetid://15536112543", Ft = "rbxassetid://15536116141", Lf = "rbxassetid://15536114370", Rt = "rbxassetid://15536118762", Up = "rbxassetid://15536117282"},
    ["Realistic"] = {Bk = "rbxassetid://653719502", Dn = "rbxassetid://653718790", Ft = "rbxassetid://653719067", Lf = "rbxassetid://653719190", Rt = "rbxassetid://653718931", Up = "rbxassetid://653719321"},
    ["Galaxy"] = {Bk = "rbxassetid://15983968922", Dn = "rbxassetid://15983966825", Ft = "rbxassetid://15983965025", Lf = "rbxassetid://15983967420", Rt = "rbxassetid://15983966246", Up = "rbxassetid://15983964246"},
}

local function applySkybox(name)
    local sb = SkyboxAssets[name]
    if not sb then return end
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if not sky then sky = Instance.new("Sky", Lighting); sky.Name = "SolyankaSky" end
    for k, v in pairs(sb) do sky[k] = v end
end
local function resetSkybox()
    local sky = Lighting:FindFirstChildOfClass("Sky")
    if sky then sky:Destroy() end
end

-- ===================== MOBILE BUTTONS =====================
local screenButtons = {}
local function getMobileContainer()
    local sg = container:FindFirstChild("SolyankaMobileBinds")
    if not sg then sg = Instance.new("ScreenGui", container); sg.Name = "SolyankaMobileBinds"; sg.ResetOnSpawn = false end
    return sg
end

local function createMobileButton(name, label, callback)
    if screenButtons[name] then screenButtons[name]:Destroy() end
    local sg = getMobileContainer()
    local frame = Instance.new("Frame", sg)
    frame.Name = name .. "_Frame"
    local w, h = 115 * Config.MobileButtons.Scale, 35 * Config.MobileButtons.Scale
    frame.Size = UDim2.new(0, w, 0, h)
    local pos = Config.ButtonPositions[name] or {X = 30, Y = 100 + #screenButtons * 45}
    frame.Position = UDim2.new(0, pos.X, 0, pos.Y)
    frame.BackgroundColor3, frame.BorderSizePixel, frame.BorderColor3 = Color3.fromRGB(30,30,30), 1, Color3.fromRGB(0,150,255)
    frame.Active = true
    local corner = Instance.new("UICorner", frame); corner.CornerRadius = UDim.new(0,6)
    local btn = Instance.new("TextButton", frame)
    btn.Size, btn.BackgroundTransparency = UDim2.new(1,0,1,0), 1
    btn.Text, btn.Font, btn.TextColor3 = label, Enum.Font.SourceSansBold, Color3.fromRGB(255,255,255)
    btn.TextSize = math.clamp(math.round(11 * Config.MobileButtons.Scale), 8, 24)
    btn.Activated:Connect(callback)
    local dragging, dragStart, startPos = false, nil, nil
    frame.InputBegan:Connect(function(input)
        if not Config.MobileButtons.Lock and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging, dragStart, startPos = true, input.Position, frame.Position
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
            if dragging then
                dragging = false
                Config.ButtonPositions[name] = {X = frame.Position.X.Offset, Y = frame.Position.Y.Offset}
                saveConfig()
            end
        end
    end)
    screenButtons[name] = frame
end

local function removeMobileButton(name)
    if screenButtons[name] then screenButtons[name]:Destroy(); screenButtons[name] = nil end
end

local function updateMobileButtons()
    local scale = Config.MobileButtons.Scale
    for name, frame in pairs(screenButtons) do
        if frame and frame.Parent then
            local w, h = 115 * scale, 35 * scale
            frame.Size = UDim2.new(0, w, 0, h)
            local btn = frame:FindFirstChildOfClass("TextButton")
            if btn then btn.TextSize = math.clamp(math.round(11 * scale), 8, 24) end
        end
    end
end

-- ===================== UI ЭЛЕМЕНТЫ =====================
local UI = {}

-- MAIN TAB
local MainGroup = MainTab:AddLeftGroupbox(T("Main"))
MainGroup:AddLabel(T("Info"))
MainGroup:AddDivider()
UI.Language = MainGroup:AddDropdown(T("Language"), {
    Values = {"Русский", "English"},
    Default = currentLang == "ru" and "Русский" or "English",
    Callback = function(v)
        currentLang = v == "Русский" and "ru" or "en"
        Config.Language = currentLang
        saveConfig()
        WindUI:Notify({Title = "Language", Content = "Restarting...", Icon = "globe", Duration = 2})
        task.wait(1)
        pcall(getgenv().SolyankaPaste_Cleanup)
        task.spawn(function() loadstring(game:HttpGet("https://pastebin.com/raw/..."))() end)
    end,
})
MainGroup:AddDivider()
MainGroup:AddButton(T("Unload"), function() pcall(getgenv().SolyankaPaste_Cleanup); Window:Destroy() end)
MainGroup:AddButton(T("Discord"), function() if setclipboard then setclipboard("https://discord.gg/3KjWyZ6uBu"); WindUI:Notify({Title=T("Discord"), Content=T("Copied"), Icon="check", Duration=2}) end end)

-- VISUALS TAB
local HatGroup = VisualsTab:AddLeftGroupbox(T("ChineseHat"))
UI.HatEnabled = HatGroup:AddToggle(T("Enable"), {Default = Config.Visuals.HatEnabled, Callback = hat_toggle})
HatGroup:AddDropdown(T("HatStyle"), {Values = {"Classic", "Drawing"}, Default = Config.Visuals.HatStyle, Callback = function(v) Config.Visuals.HatStyle = v end})
UI.HatRainbow = HatGroup:AddToggle(T("Rainbow"), {Default = Config.Visuals.HatRainbow, Callback = function(v) Config.Visuals.HatRainbow = v end})
UI.HatTransparency = HatGroup:AddSlider(T("Transparency"), {Default = Config.Visuals.HatTransparency, Min = 0, Max = 1, Step = 0.05, Callback = function(v) Config.Visuals.HatTransparency = v end})
UI.HatRadius = HatGroup:AddSlider(T("Radius"), {Default = Config.Visuals.HatRadius, Min = 0.5, Max = 10, Step = 0.1, Callback = function(v) Config.Visuals.HatRadius = v end})
UI.HatHeight = HatGroup:AddSlider(T("Height"), {Default = Config.Visuals.HatHeight, Min = 0.5, Max = 5, Step = 0.1, Callback = function(v) Config.Visuals.HatHeight = v end})
UI.HatColor = HatGroup:AddColorPicker(T("Color"), {Default = Config.Visuals.HatColor, Callback = function(v) Config.Visuals.HatColor = v end})
UI.HatThroughWalls = HatGroup:AddToggle(T("ThroughWalls"), {Default = Config.Visuals.HatThroughWalls, Callback = function(v) Config.Visuals.HatThroughWalls = v end})

local TrailGroup = VisualsTab:AddLeftGroupbox(T("Trail"))
UI.TrailEnabled = TrailGroup:AddToggle(T("Enable"), {Default = Config.Visuals.TrailEnabled, Callback = trail_toggle})
UI.TrailRainbow = TrailGroup:AddToggle(T("Rainbow"), {Default = Config.Visuals.TrailRainbow, Callback = function(v) Config.Visuals.TrailRainbow = v end})
UI.TrailGradient = TrailGroup:AddToggle(T("Gradient"), {Default = Config.Visuals.TrailGradient, Callback = function(v) Config.Visuals.TrailGradient = v end})
UI.TrailLifetime = TrailGroup:AddSlider(T("Lifetime"), {Default = Config.Visuals.TrailLifetime, Min = 0.1, Max = 3, Step = 0.1, Callback = function(v) Config.Visuals.TrailLifetime = v end})
UI.TrailColor = TrailGroup:AddColorPicker(T("Color"), {Default = Config.Visuals.TrailColor, Callback = function(v) Config.Visuals.TrailColor = v end})
UI.TrailGradient1 = TrailGroup:AddColorPicker("Gradient 1", {Default = Config.Visuals.TrailGradient1, Callback = function(v) Config.Visuals.TrailGradient1 = v end})
UI.TrailGradient2 = TrailGroup:AddColorPicker("Gradient 2", {Default = Config.Visuals.TrailGradient2, Callback = function(v) Config.Visuals.TrailGradient2 = v end})

local FFGroup = VisualsTab:AddRightGroupbox(T("ForceField"))
UI.FFEnabled = FFGroup:AddToggle(T("Enable"), {Default = Config.Visuals.FFEnabled, Callback = ff_toggle})
UI.FFRainbow = FFGroup:AddToggle(T("Rainbow"), {Default = Config.Visuals.FFRainbow, Callback = function(v) Config.Visuals.FFRainbow = v end})
UI.FFColor = FFGroup:AddColorPicker(T("Color"), {Default = Config.Visuals.FFColor, Callback = function(v) Config.Visuals.FFColor = v end})

local AuraGroup = VisualsTab:AddRightGroupbox(T("AuraTrailer"))
UI.AuraTrailerEnabled = AuraGroup:AddToggle(T("Enable"), {Default = Config.Visuals.AuraTrailerEnabled, Callback = auraTrailer_toggle})
UI.AuraTrailerColor = AuraGroup:AddColorPicker(T("Color"), {Default = Config.Visuals.AuraTrailerColor, Callback = function(v) Config.Visuals.AuraTrailerColor = v end})
UI.AuraTrailerLifetime = AuraGroup:AddSlider(T("Lifetime"), {Default = Config.Visuals.AuraTrailerLifetime, Min = 0.1, Max = 3, Step = 0.1, Callback = function(v) Config.Visuals.AuraTrailerLifetime = v end})

local ClassicGroup = VisualsTab:AddRightGroupbox(T("ClassicAura"))
UI.ClassicAuraEnabled = ClassicGroup:AddToggle(T("Enable"), {Default = Config.Visuals.ClassicAuraEnabled, Callback = function(v) Config.Visuals.ClassicAuraEnabled = v end})
local AuraModels = {"Godly", "Super Sayien", "North Star", "Blue Lord", "Pink Aura", "Angel Wing", "Sweet Heart", "Ethereal Aura"}
UI.ClassicAuraSelection = ClassicGroup:AddDropdown(T("Style"), {Values = AuraModels, Multi = true, Default = Config.Visuals.ClassicAuraSelection, Callback = function(v) Config.Visuals.ClassicAuraSelection = v end})

local ParticleGroup = VisualsTab:AddLeftGroupbox(T("ParticleAura"))
UI.ParticleAuraEnabled = ParticleGroup:AddToggle(T("Enable"), {Default = Config.Visuals.ParticleAuraEnabled, Callback = function(v) Config.Visuals.ParticleAuraEnabled = v end})
UI.ParticleAuraColor = ParticleGroup:AddColorPicker(T("Color"), {Default = Config.Visuals.ParticleAuraColor, Callback = function(v) Config.Visuals.ParticleAuraColor = v end})
local ParticleNames = {"starlight", "heavenly", "ribbon", "sakura", "angel", "wind", "flow", "star", "neon"}
UI.ParticleAuraSelection = ParticleGroup:AddDropdown(T("Style"), {Values = ParticleNames, Multi = true, Default = Config.Visuals.ParticleAuraSelection, Callback = function(v) Config.Visuals.ParticleAuraSelection = v end})

local SkinGroup = VisualsTab:AddLeftGroupbox(T("SkinChanger"))
UI.SkinNick = SkinGroup:AddInput(T("Username"), {Default = Config.Visuals.SkinChangerNick, Callback = function(v) Config.Visuals.SkinChangerNick = v end})
SkinGroup:AddButton(T("ApplySkin"), function()
    local nick = Config.Visuals.SkinChangerNick
    if nick == "" then WindUI:Notify({Title=T("Error"), Content=T("NotFound"), Icon="x", Duration=2}) return end
    local uid = Players:GetUserIdFromNameAsync(nick)
    if not uid then WindUI:Notify({Title=T("Error"), Content=T("NotFound"), Icon="x", Duration=2}) return end
    local ok, model = pcall(function() return Players:GetCharacterAppearanceAsync(uid) end)
    if not ok or not model then WindUI:Notify({Title=T("Error"), Content=T("NotFound"), Icon="x", Duration=2}) return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, inst in ipairs(char:GetChildren()) do
        if inst:IsA("Accessory") or inst:IsA("Hat") or inst:IsA("Shirt") or inst:IsA("Pants") or inst:IsA("ShirtGraphic") or inst:IsA("CharacterMesh") then inst:Destroy() end
    end
    for _, item in ipairs(model:GetChildren()) do
        if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then item:Clone().Parent = char end
    end
    for _, acc in ipairs(model:GetChildren()) do
        if acc:IsA("Accessory") or acc:IsA("Hat") then
            local handle = acc:FindFirstChild("Handle")
            if handle then
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
                weld.Part1 = handle
                weld.Parent = handle
                acc:Clone().Parent = char
            end
        end
    end
    WindUI:Notify({Title=T("Success"), Content=T("Success"), Icon="check", Duration=2})
end)

local ScreenGroup = VisualsTab:AddRightGroupbox(T("ScreenEffect"))
UI.ScreenEnabled = ScreenGroup:AddToggle(T("Enable"), {Default = Config.Visuals.ScreenEnabled, Callback = screen_toggle})
UI.ScreenIntensity = ScreenGroup:AddSlider(T("Speed"), {Default = Config.Visuals.ScreenIntensity, Min = 0, Max = 0.2, Step = 0.005, Callback = function(v) Config.Visuals.ScreenIntensity = v end})

local AnimeGroup = VisualsTab:AddRightGroupbox(T("AnimeImage"))
UI.AnimeEnabled = AnimeGroup:AddToggle(T("Enable"), {Default = Config.Visuals.AnimeEnabled, Callback = anime_toggle})

local FPSGroup = VisualsTab:AddLeftGroupbox(T("FPSPing"))
UI.FPSPingEnabled = FPSGroup:AddToggle(T("Enable"), {Default = Config.Visuals.FPSPingEnabled, Callback = fpsPing_toggle})

-- WALLHACK TAB
local ESPGroup = WallHackTab:AddLeftGroupbox(T("RoleESP"))
UI.ESPEnabled = ESPGroup:AddToggle(T("Enable"), {Default = Config.WallHack.ESPEnabled, Callback = function(v) Config.WallHack.ESPEnabled = v end})
UI.MurdererColor = ESPGroup:AddColorPicker(T("MurdererColor"), {Default = Config.WallHack.MurdererColor, Callback = function(v) Config.WallHack.MurdererColor = v end})
UI.SheriffColor = ESPGroup:AddColorPicker(T("SheriffColor"), {Default = Config.WallHack.SheriffColor, Callback = function(v) Config.WallHack.SheriffColor = v end})
UI.InnocentColor = ESPGroup:AddColorPicker(T("InnocentColor"), {Default = Config.WallHack.InnocentColor, Callback = function(v) Config.WallHack.InnocentColor = v end})
UI.HeroColor = ESPGroup:AddColorPicker(T("HeroColor"), {Default = Config.WallHack.HeroColor, Callback = function(v) Config.WallHack.HeroColor = v end})

local BoxGroup = WallHackTab:AddLeftGroupbox(T("ESPBox"))
UI.BoxEnabled = BoxGroup:AddToggle(T("Enable"), {Default = Config.WallHack.BoxEnabled, Callback = function(v) Config.WallHack.BoxEnabled = v end})
UI.BoxColor = BoxGroup:AddColorPicker(T("Color"), {Default = Config.WallHack.BoxColor, Callback = function(v) Config.WallHack.BoxColor = v end})
UI.BoxTransparency = BoxGroup:AddSlider(T("Transparency"), {Default = Config.WallHack.BoxTransparency, Min = 0, Max = 1, Step = 0.05, Callback = function(v) Config.WallHack.BoxTransparency = v end})
UI.BoxStyle = BoxGroup:AddDropdown(T("EspBoxStyle"), {Values = {T("EspBoxSolid"), T("EspBoxOutline"), T("EspBoxGlow")}, Default = Config.WallHack.BoxStyle, Callback = function(v) Config.WallHack.BoxStyle = v end})

local TracersGroup = WallHackTab:AddRightGroupbox(T("ESPTracers"))
UI.TracersEnabled = TracersGroup:AddToggle(T("Enable"), {Default = Config.WallHack.TracersEnabled, Callback = function(v) Config.WallHack.TracersEnabled = v end})
UI.TracersColor = TracersGroup:AddColorPicker(T("Color"), {Default = Config.WallHack.TracersColor, Callback = function(v) Config.WallHack.TracersColor = v end})
UI.TracersThick = TracersGroup:AddSlider(T("EspTracersThick"), {Default = Config.WallHack.TracersThick, Min = 0.5, Max = 5, Step = 0.5, Callback = function(v) Config.WallHack.TracersThick = v end})

local SkeletonGroup = WallHackTab:AddRightGroupbox(T("ESPSkeleton"))
UI.SkeletonEnabled = SkeletonGroup:AddToggle(T("Enable"), {Default = Config.WallHack.SkeletonEnabled, Callback = function(v) Config.WallHack.SkeletonEnabled = v end})
UI.SkeletonColor = SkeletonGroup:AddColorPicker(T("EspSkeletonColor"), {Default = Config.WallHack.SkeletonColor, Callback = function(v) Config.WallHack.SkeletonColor = v end})

local GunGroup = WallHackTab:AddLeftGroupbox(T("ESPGun"))
UI.GunESPEnabled = GunGroup:AddToggle(T("Enable"), {Default = Config.WallHack.GunESPEnabled, Callback = function(v) Config.WallHack.GunESPEnabled = v end})
UI.GunESPColor = GunGroup:AddColorPicker(T("EspGunColor"), {Default = Config.WallHack.GunESPColor, Callback = function(v) Config.WallHack.GunESPColor = v end})

local TrapGroup = WallHackTab:AddLeftGroupbox(T("ESPTraps"))
UI.TrapESPEnabled = TrapGroup:AddToggle(T("Enable"), {Default = Config.WallHack.TrapESPEnabled, Callback = function(v) Config.WallHack.TrapESPEnabled = v end})
UI.TrapESPColor = TrapGroup:AddColorPicker(T("EspTrapsColor"), {Default = Config.WallHack.TrapESPColor, Callback = function(v) Config.WallHack.TrapESPColor = v end})

local XRayGroup = WallHackTab:AddRightGroupbox(T("XRay"))
UI.XRayEnabled = XRayGroup:AddToggle(T("Enable"), {Default = Config.WallHack.XRayEnabled, Callback = xray_toggle})
UI.XRayTransparency = XRayGroup:AddSlider(T("XRayTransparency"), {Default = Config.WallHack.XRayTransparency, Min = 0, Max = 1, Step = 0.05, Callback = function(v) Config.WallHack.XRayTransparency = v end})

local NameGroup = WallHackTab:AddRightGroupbox(T("NameESP"))
UI.NameESPEnabled = NameGroup:AddToggle(T("Enable"), {Default = Config.WallHack.NameESPEnabled, Callback = function(v) Config.WallHack.NameESPEnabled = v end})
UI.NameESPColor = NameGroup:AddColorPicker(T("NameESPColor"), {Default = Config.WallHack.NameESPColor, Callback = function(v) Config.WallHack.NameESPColor = v end})
UI.NameESPDistance = NameGroup:AddToggle(T("ShowDistance"), {Default = Config.WallHack.NameESPDistance, Callback = function(v) Config.WallHack.NameESPDistance = v end})

-- COMBAT TAB
local AimGroup = CombatTab:AddLeftGroupbox(T("Aimbot"))
UI.AimbotEnabled = AimGroup:AddToggle(T("Enable"), {Default = Config.Combat.AimbotEnabled, Callback = function(v) Config.Combat.AimbotEnabled = v end})
UI.AimFOVEnabled = AimGroup:AddToggle(T("AimFOV"), {Default = Config.Combat.AimFOVEnabled, Callback = function(v) Config.Combat.AimFOVEnabled = v end})
UI.FOVSize = AimGroup:AddSlider(T("FOVSize"), {Default = Config.Combat.FOVSize, Min = 20, Max = 300, Step = 5, Callback = function(v) Config.Combat.FOVSize = v end})
UI.AimSmoothness = AimGroup:AddSlider(T("Smoothness"), {Default = Config.Combat.AimSmoothness, Min = 0, Max = 1, Step = 0.05, Callback = function(v) Config.Combat.AimSmoothness = v end})
UI.AimPart = AimGroup:AddDropdown(T("AimPart"), {Values = {"Head", "HumanoidRootPart", "Torso", "UpperTorso"}, Default = Config.Combat.AimPart, Callback = function(v) Config.Combat.AimPart = v end})

local ShootGroup = CombatTab:AddLeftGroupbox(T("AutoShoot"))
UI.AutoShootEnabled = ShootGroup:AddToggle(T("Enable"), {Default = Config.Combat.AutoShootEnabled, Callback = function(v) Config.Combat.AutoShootEnabled = v end})
UI.SilentAimEnabled = ShootGroup:AddToggle(T("SilentAim"), {Default = Config.Combat.SilentAimEnabled, Callback = function(v) Config.Combat.SilentAimEnabled = v end})
UI.WallbangEnabled = ShootGroup:AddToggle(T("Wallbang"), {Default = Config.Combat.WallbangEnabled, Callback = function(v) Config.Combat.WallbangEnabled = v end})
UI.ShootDelay = ShootGroup:AddSlider(T("ShootDelay"), {Default = Config.Combat.ShootDelay, Min = 0.01, Max = 1, Step = 0.01, Callback = function(v) Config.Combat.ShootDelay = v end})
ShootGroup:AddButton(T("ButtonShoot"), function() shootMurderer() end)

local KillAuraGroup = CombatTab:AddRightGroupbox(T("KillAura"))
UI.KillAuraEnabled = KillAuraGroup:AddToggle(T("Enable"), {Default = Config.Combat.KillAuraEnabled, Callback = function(v) Config.Combat.KillAuraEnabled = v end})
UI.KillAuraRange = KillAuraGroup:AddSlider(T("KillAuraRange"), {Default = Config.Combat.KillAuraRange, Min = 5, Max = 50, Step = 1, Callback = function(v) Config.Combat.KillAuraRange = v end})
UI.KillAuraTargets = KillAuraGroup:AddDropdown(T("KillAuraTargets"), {Values = {"Murderer", "Sheriff", "Hero", "Innocent"}, Multi = true, Default = {"Murderer"}, Callback = function(v)
    Config.Combat.KillAuraTargets = {Murderer = false, Sheriff = false, Hero = false, Innocent = false}
    for _, t in ipairs(v) do if t == "Murderer" then Config.Combat.KillAuraTargets.Murderer = true elseif t == "Sheriff" then Config.Combat.KillAuraTargets.Sheriff = true elseif t == "Hero" then Config.Combat.KillAuraTargets.Hero = true elseif t == "Innocent" then Config.Combat.KillAuraTargets.Innocent = true end end
end})

local FlingGroup = CombatTab:AddRightGroupbox(T("Fling"))
UI.FlingMurderer = FlingGroup:AddToggle(T("FlingMurderer"), {Default = Config.Combat.FlingMurderer, Callback = function(v) Config.Combat.FlingMurderer = v end})
UI.FlingSheriff = FlingGroup:AddToggle(T("FlingSheriff"), {Default = Config.Combat.FlingSheriff, Callback = function(v) Config.Combat.FlingSheriff = v end})
UI.FlingHero = FlingGroup:AddToggle(T("FlingHero"), {Default = Config.Combat.FlingHero, Callback = function(v) Config.Combat.FlingHero = v end})
UI.FlingAll = FlingGroup:AddToggle(T("FlingAll"), {Default = Config.Combat.FlingAll, Callback = function(v) Config.Combat.FlingAll = v end})
UI.FlingPower = FlingGroup:AddSlider(T("FlingPower"), {Default = Config.Combat.FlingPower, Min = 0.5, Max = 3, Step = 0.1, Callback = function(v) Config.Combat.FlingPower = v end})
UI.FlingSpinning = FlingGroup:AddToggle(T("FlingSpinning"), {Default = Config.Combat.FlingSpinning, Callback = function(v) Config.Combat.FlingSpinning = v end})
FlingGroup:AddButton(T("FlingMurderer"), function() local m = getMurderer(); if m then flingPlayer(m) end end)
FlingGroup:AddButton(T("FlingSheriff"), function() local s = getSheriff(); if s then flingPlayer(s) end end)
FlingGroup:AddButton(T("FlingHero"), function() local h = getHero(); if h then flingPlayer(h) end end)

local MiscGroup = CombatTab:AddLeftGroupbox("Misc")
UI.AutoDodgeEnabled = MiscGroup:AddToggle(T("AutoDodge"), {Default = Config.Combat.AutoDodgeEnabled, Callback = function(v) Config.Combat.AutoDodgeEnabled = v end})
UI.DodgeDistance = MiscGroup:AddSlider(T("DodgeDistance"), {Default = Config.Combat.DodgeDistance, Min = 5, Max = 25, Step = 1, Callback = function(v) Config.Combat.DodgeDistance = v end})
UI.InfiniteJumpEnabled = MiscGroup:AddToggle(T("InfiniteJump"), {Default = Config.Combat.InfiniteJumpEnabled, Callback = infiniteJump_toggle})
UI.PlayerSpeedEnabled = MiscGroup:AddToggle(T("PlayerSpeed"), {Default = Config.Combat.PlayerSpeedEnabled, Callback = function(v) Config.Combat.PlayerSpeedEnabled = v end})
UI.WalkSpeed = MiscGroup:AddSlider(T("WalkSpeed"), {Default = Config.Combat.WalkSpeed, Min = 16, Max = 100, Step = 1, Callback = function(v) Config.Combat.WalkSpeed = v end})
UI.JumpPower = MiscGroup:AddSlider(T("JumpPower"), {Default = Config.Combat.JumpPower, Min = 40, Max = 200, Step = 5, Callback = function(v) Config.Combat.JumpPower = v end})
UI.NoclipEnabled = MiscGroup:AddToggle(T("Noclip"), {Default = Config.Combat.NoclipEnabled, Callback = function(v) Config.Combat.NoclipEnabled = v end})
UI.AntiFlingEnabled = MiscGroup:AddToggle(T("AntiFling"), {Default = Config.Combat.AntiFlingEnabled, Callback = function(v) Config.Combat.AntiFlingEnabled = v end})
UI.InvisEnabled = MiscGroup:AddToggle(T("Invisibility"), {Default = Config.Combat.InvisEnabled, Callback = invis_toggle})

-- AUTOFARM TAB
local CoinGroup = AutoFarmTab:AddLeftGroupbox(T("AutoCollectCoins"))
UI.CoinsEnabled = CoinGroup:AddToggle(T("Enable"), {Default = Config.AutoFarm.CoinsEnabled, Callback = function(v) Config.AutoFarm.CoinsEnabled = v end})
UI.FarmMode = CoinGroup:AddDropdown(T("FarmMode"), {Values = {"Tween", "Walk"}, Default = Config.AutoFarm.FarmMode, Callback = function(v) Config.AutoFarm.FarmMode = v end})
UI.FarmSpeed = CoinGroup:AddSlider(T("FarmSpeed"), {Default = Config.AutoFarm.FarmSpeed, Min = 10, Max = 60, Step = 1, Callback = function(v) Config.AutoFarm.FarmSpeed = v end})

local KillGroup = AutoFarmTab:AddLeftGroupbox(T("AutoFarmKill"))
UI.AutoKillEnabled = KillGroup:AddToggle(T("Enable"), {Default = Config.AutoFarm.AutoKillEnabled, Callback = function(v) Config.AutoFarm.AutoKillEnabled = v end})
UI.KillDelay = KillGroup:AddSlider(T("KillDelay"), {Default = Config.AutoFarm.KillDelay, Min = 0.1, Max = 2, Step = 0.05, Callback = function(v) Config.AutoFarm.KillDelay = v end})

local EmoteGroup = AutoFarmTab:AddRightGroupbox(T("EmoteSpam"))
UI.EmoteSpamEnabled = EmoteGroup:AddToggle(T("Enable"), {Default = Config.AutoFarm.EmoteSpamEnabled, Callback = function(v) Config.AutoFarm.EmoteSpamEnabled = v end})
UI.EmoteDelay = EmoteGroup:AddSlider(T("EmoteDelay"), {Default = Config.AutoFarm.EmoteDelay, Min = 0.05, Max = 1, Step = 0.05, Callback = function(v) Config.AutoFarm.EmoteDelay = v end})

local ThrowGroup = AutoFarmTab:AddRightGroupbox(T("AutoKnifeThrow"))
UI.AutoThrowEnabled = ThrowGroup:AddToggle(T("Enable"), {Default = Config.AutoFarm.AutoThrowEnabled, Callback = function(v) Config.AutoFarm.AutoThrowEnabled = v end})
UI.TargetPriority = ThrowGroup:AddDropdown(T("TargetPriority"), {Values = {"Closest", "Sheriff", "Murderer"}, Default = Config.AutoFarm.TargetPriority, Callback = function(v) Config.AutoFarm.TargetPriority = v end})

local GrabGroup = AutoFarmTab:AddLeftGroupbox(T("AutoGrabGun"))
UI.AutoGrabEnabled = GrabGroup:AddToggle(T("Enable"), {Default = Config.AutoFarm.AutoGrabEnabled, Callback = function(v) Config.AutoFarm.AutoGrabEnabled = v end})
UI.GrabMode = GrabGroup:AddDropdown(T("GrabMode"), {Values = {"Teleport", "Walk"}, Default = Config.AutoFarm.GrabMode, Callback = function(v) Config.AutoFarm.GrabMode = v end})

-- MOBILE TAB
local MobileGroup = MobileTab:AddLeftGroupbox(T("MobileButtons"))
UI.MobileLock = MobileGroup:AddToggle(T("LockButtons"), {Default = Config.MobileButtons.Lock, Callback = function(v) Config.MobileButtons.Lock = v; saveConfig() end})
UI.MobileScale = MobileGroup:AddSlider(T("ButtonScale"), {Default = Config.MobileButtons.Scale, Min = 0.5, Max = 2.0, Step = 0.1, Callback = function(v) Config.MobileButtons.Scale = v; saveConfig(); updateMobileButtons() end})
MobileGroup:AddDivider()

local buttonList = {
    FlingM = {Label = T("ButtonFlingM"), Callback = function() local m = getMurderer(); if m then flingPlayer(m) end end},
    FlingS = {Label = T("ButtonFlingS"), Callback = function() local s = getSheriff(); if s then flingPlayer(s) end end},
    FlingH = {Label = T("ButtonFlingH"), Callback = function() local h = getHero(); if h then flingPlayer(h) end end},
    Grab = {Label = T("ButtonGrab"), Callback = function() Config.AutoFarm.AutoGrabEnabled = not Config.AutoFarm.AutoGrabEnabled; setToggle(UI.AutoGrabEnabled, Config.AutoFarm.AutoGrabEnabled) end},
    Slide = {Label = T("ButtonSlide"), Callback = function() Config.Combat.PlayerSpeedEnabled = not Config.Combat.PlayerSpeedEnabled; setToggle(UI.PlayerSpeedEnabled, Config.Combat.PlayerSpeedEnabled) end},
    Noclip = {Label = T("ButtonNoclip"), Callback = function() Config.Combat.NoclipEnabled = not Config.Combat.NoclipEnabled; setToggle(UI.NoclipEnabled, Config.Combat.NoclipEnabled) end},
    KillAura = {Label = T("ButtonKillAura"), Callback = function() Config.Combat.KillAuraEnabled = not Config.Combat.KillAuraEnabled; setToggle(UI.KillAuraEnabled, Config.Combat.KillAuraEnabled) end},
    KillAll = {Label = T("ButtonKillAll"), Callback = function() if Config.AutoFarm.AutoKillEnabled then autoKillAll() else Config.AutoFarm.AutoKillEnabled = true; setToggle(UI.AutoKillEnabled, true); autoKillAll(); Config.AutoFarm.AutoKillEnabled = false; setToggle(UI.AutoKillEnabled, false) end end},
    TP = {Label = T("ButtonTP"), Callback = function() local char = LocalPlayer.Character; if char and char:FindFirstChild("HumanoidRootPart") then local lobby = workspace:FindFirstChild("Lobby"); if lobby then safeTeleport(lobby:GetPivot() * CFrame.new(0,3,0)) end end end},
    Aimlock = {Label = T("ButtonAimlock"), Callback = function() Config.Combat.AimbotEnabled = not Config.Combat.AimbotEnabled; setToggle(UI.AimbotEnabled, Config.Combat.AimbotEnabled) end},
    Invis = {Label = T("ButtonInvis"), Callback = function() Config.Combat.InvisEnabled = not Config.Combat.InvisEnabled; setToggle(UI.InvisEnabled, Config.Combat.InvisEnabled); invis_toggle(Config.Combat.InvisEnabled) end},
    Shoot = {Label = T("ButtonShoot"), Callback = shootMurderer},
    Dodge = {Label = T("ButtonDodge"), Callback = function() Config.Combat.AutoDodgeEnabled = not Config.Combat.AutoDodgeEnabled; setToggle(UI.AutoDodgeEnabled, Config.Combat.AutoDodgeEnabled) end},
    Farm = {Label = T("ButtonFarm"), Callback = function() Config.AutoFarm.CoinsEnabled = not Config.AutoFarm.CoinsEnabled; setToggle(UI.CoinsEnabled, Config.AutoFarm.CoinsEnabled) end},
    Speed = {Label = T("ButtonSpeed"), Callback = function() Config.Combat.PlayerSpeedEnabled = not Config.Combat.PlayerSpeedEnabled; setToggle(UI.PlayerSpeedEnabled, Config.Combat.PlayerSpeedEnabled) end},
}

for name, data in pairs(buttonList) do
    UI["Btn_" .. name] = MobileGroup:AddToggle(data.Label, {
        Default = Config.MobileButtons[name] or false,
        Callback = function(v)
            Config.MobileButtons[name] = v
            saveConfig()
            if v then createMobileButton(name, data.Label, data.Callback)
            else removeMobileButton(name) end
        end
    })
end

-- RADIO TAB
local RadioGroup = RadioTab:AddLeftGroupbox(T("Radio"))
UI.RadioId = RadioGroup:AddInput(T("RobloxId"), {Default = Config.Radio.RobloxId, Callback = function(v) Config.Radio.RobloxId = v end})
RadioGroup:AddButton(T("PlayId"), playRadio)
UI.RadioUrl = RadioGroup:AddInput(T("HttpUrl"), {Default = Config.Radio.HttpUrl, Callback = function(v) Config.Radio.HttpUrl = v end})
RadioGroup:AddButton(T("PlayHttp"), playHttpRadio)
RadioGroup:AddButton(T("StopRadio"), stopRadio)
UI.RadioVolume = RadioGroup:AddSlider(T("Volume"), {Default = Config.Radio.Volume, Min = 0, Max = 10, Step = 0.5, Callback = function(v) Config.Radio.Volume = v; if radioSound then radioSound.Volume = v end end})
UI.RadioLoop = RadioGroup:AddToggle(T("Loop"), {Default = Config.Radio.Loop, Callback = function(v) Config.Radio.Loop = v; if radioSound then radioSound.Looped = v end end})

-- SKYBOX TAB
local SkyGroup = SkyboxTab:AddLeftGroupbox(T("Skybox"))
local skyList = {}
for k in pairs(SkyboxAssets) do table.insert(skyList, k) end
table.sort(skyList)
UI.SkyboxSelect = SkyGroup:AddDropdown(T("SkyboxSelect"), {Values = skyList, Default = "HD", Callback = function(v) Config.Skybox.Current = v; if Config.Skybox.Enabled then applySkybox(v) end end})
UI.SkyboxEnable = SkyGroup:AddToggle(T("SkyboxEnable"), {Default = Config.Skybox.Enabled, Callback = function(v) Config.Skybox.Enabled = v; if v then applySkybox(Config.Skybox.Current) else resetSkybox() end end})
SkyGroup:AddButton(T("SkyboxDefault"), resetSkybox)

-- SETTINGS TAB
local SaveGroup = SettingsTab:AddLeftGroupbox(T("Settings"))
SaveGroup:AddButton(T("Save"), function() saveConfig(); WindUI:Notify({Title=T("Success"), Content=T("Saved"), Icon="check", Duration=2}) end)
SaveGroup:AddButton(T("Load"), function() loadConfig(); WindUI:Notify({Title=T("Success"), Content=T("Loaded"), Icon="check", Duration=2}) end)
SaveGroup:AddButton(T("Reset"), function()
    Config.Visuals = {HatEnabled=false, HatStyle="Classic", HatRainbow=false, HatTransparency=0.3, HatRadius=2.4, HatHeight=1.6, HatColor=Color3.fromRGB(200,180,255), HatThroughWalls=false,
        TrailEnabled=false, TrailRainbow=false, TrailGradient=false, TrailLifetime=0.5, TrailTransparency=0, TrailColor=Color3.fromRGB(200,180,255), TrailGradient1=Color3.fromRGB(0,86,255), TrailGradient2=Color3.fromRGB(255,0,0),
        FFEnabled=false, FFRainbow=false, FFColor=Color3.fromRGB(150,150,180), AuraTrailerEnabled=false, AuraTrailerColor=Color3.fromRGB(255,150,200), AuraTrailerLifetime=0.5,
        ClassicAuraEnabled=false, ClassicAuraSelection={}, ParticleAuraEnabled=false, ParticleAuraColor=Color3.fromRGB(133,220,255), ParticleAuraSelection={}, SkinChangerNick="", AnimeEnabled=false, ScreenEnabled=false, ScreenIntensity=0, FPSPingEnabled=false}
    Config.WallHack = {ESPEnabled=false, MurdererColor=Color3.fromRGB(255,0,0), SheriffColor=Color3.fromRGB(0,0,255), InnocentColor=Color3.fromRGB(0,255,0), HeroColor=Color3.fromRGB(255,215,0),
        BoxEnabled=false, BoxColor=Color3.fromRGB(255,255,255), BoxTransparency=0.65, BoxStyle="Solid", TracersEnabled=false, TracersColor=Color3.fromRGB(255,255,255), TracersThick=1.5,
        SkeletonEnabled=false, SkeletonColor=Color3.fromRGB(255,255,255), FFESPEnabled=false, FFESPColor=Color3.fromRGB(128,128,128), GunESPEnabled=false, GunESPColor=Color3.fromRGB(0,255,100),
        TrapESPEnabled=false, TrapESPColor=Color3.fromRGB(255,0,255), XRayEnabled=false, XRayTransparency=0.5, NameESPEnabled=false, NameESPColor=Color3.fromRGB(255,255,255), NameESPDistance=false}
    Config.Combat = {AimbotEnabled=false, AimFOVEnabled=false, FOVSize=100, AimSmoothness=0.5, AimPart="Head", AutoShootEnabled=false, SilentAimEnabled=false, WallbangEnabled=false, ShootDelay=0.1,
        KillAuraEnabled=false, KillAuraRange=25, KillAuraTargets={Murderer=true, Sheriff=false, Hero=false, Innocent=false}, AutoKillAllEnabled=false, TeleportMode="Teleport",
        FlingMurderer=false, FlingSheriff=false, FlingHero=false, FlingAll=false, FlingPower=1, FlingSpinning=true,
        AutoDodgeEnabled=false, DodgeDistance=14, InfiniteJumpEnabled=false, PlayerSpeedEnabled=false, WalkSpeed=16, JumpPower=50, NoclipEnabled=false, AntiFlingEnabled=false, InvisEnabled=false}
    Config.AutoFarm = {CoinsEnabled=false, FarmMode="Tween", FarmSpeed=35, AutoKillEnabled=false, KillDelay=0.5, EmoteSpamEnabled=false, EmoteDelay=0.2, AutoThrowEnabled=false, TargetPriority="Closest", AutoGrabEnabled=false, GrabMode="Teleport"}
    Config.MobileButtons = {Lock=false, Scale=1.0, FlingM=false, FlingS=false, FlingH=false, Grab=false, Slide=false, Noclip=false, KillAura=false, KillAll=false, TP=false, Aimlock=false, Invis=false, Shoot=false, Dodge=false, Farm=false, Speed=false}
    Config.Radio = {RobloxId="", HttpUrl="", Volume=2, Loop=false}
    Config.Skybox = {Enabled=false, Current="HD"}
    saveConfig()
    WindUI:Notify({Title=T("Success"), Content=T("Reset"), Icon="check", Duration=2})
end)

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
        if Config.Combat.AutoShootEnabled and tick() - lastShoot > Config.Combat.ShootDelay then shootMurderer() end
        if Config.AutoFarm.CoinsEnabled then autoFarmCoins() end
        if Config.AutoFarm.EmoteSpamEnabled then emoteSpam() end
        if Config.AutoFarm.AutoThrowEnabled then autoKnifeThrow() end
        if Config.AutoFarm.AutoGrabEnabled then autoGrabGun() end
        updateESP()
    end)
end))

addBind("SolyankaAimbot", Enum.RenderPriority.Camera.Value + 1, function() if Config.Combat.AimbotEnabled then updateAimbot() end end)

-- ===================== СОБЫТИЯ ПЕРСОНАЖА =====================
addConnection(LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if Config.Visuals.HatEnabled then hat_add(char) end
    if Config.Visuals.TrailEnabled then trail_add(char) end
    if Config.Visuals.FFEnabled then ff_apply(char) end
    if Config.Visuals.AuraTrailerEnabled then auraTrailer_toggle(true) end
    if Config.Combat.InvisEnabled then invis_toggle(true) end
    if Config.Visuals.AnimeEnabled then anime_toggle(true) end
    if Config.Visuals.FPSPingEnabled then fpsPing_toggle(true) end
end))

-- ===================== ЗАГРУЗКА КОНФИГА В UI =====================
task.spawn(function()
    task.wait(0.5)
    local toggles = {
        UI.HatEnabled, UI.TrailEnabled, UI.FFEnabled, UI.AuraTrailerEnabled, UI.ClassicAuraEnabled, UI.ParticleAuraEnabled,
        UI.ScreenEnabled, UI.AnimeEnabled, UI.FPSPingEnabled,
        UI.ESPEnabled, UI.BoxEnabled, UI.TracersEnabled, UI.SkeletonEnabled, UI.GunESPEnabled, UI.TrapESPEnabled,
        UI.XRayEnabled, UI.NameESPEnabled,
        UI.AimbotEnabled, UI.AimFOVEnabled, UI.AutoShootEnabled, UI.SilentAimEnabled, UI.WallbangEnabled,
        UI.KillAuraEnabled, UI.AutoDodgeEnabled, UI.InfiniteJumpEnabled, UI.PlayerSpeedEnabled, UI.NoclipEnabled,
        UI.AntiFlingEnabled, UI.InvisEnabled,
        UI.CoinsEnabled, UI.AutoKillEnabled, UI.EmoteSpamEnabled, UI.AutoThrowEnabled, UI.AutoGrabEnabled,
    }
    for _, el in ipairs(toggles) do if el then pcall(function() el:Set(true) end) end end
    for name, _ in pairs(buttonList) do
        if Config.MobileButtons[name] then createMobileButton(name, T("Button" .. name), buttonList[name].Callback) end
    end
    if Config.Skybox.Enabled then applySkybox(Config.Skybox.Current) end
end)

WindUI:Notify({Title = "SolyankaPaste", Content = "Loaded successfully!", Icon = "sparkles", Duration = 3})
print("✅ SolyankaPaste Hub FULL loaded!")
