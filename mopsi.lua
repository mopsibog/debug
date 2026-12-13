local _mopsiEnv = (type(getgenv) == "function" and getgenv()) or _G
if (type(_mopsiEnv.MOPSI_LOADING) == "number" and os.clock() - _mopsiEnv.MOPSI_LOADING < 30) or _mopsiEnv.AlreadyLoaded then
	pcall(function()
		if _mopsiEnv.MOPSI_NOTIFY_ERR then
			_mopsiEnv.MOPSI_NOTIFY_ERR("Ошибка", "Меню уже загружено!")
		else
			warn("[MOPSI-Hub] Меню уже загружено!")
		end
	end)
	return
end
_mopsiEnv.MOPSI_LOADING = os.clock()
local LP = (game:GetService("Players")).LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
repeat
	task.wait()
until game:IsLoaded() and ((LP and ((LP.Character and ((LP.Character:FindFirstChild("Animate") and ((LP.Character:FindFirstChildOfClass("Humanoid") and LP.Character.Humanoid:FindFirstChild("Animator")))))))))
local Animate = LP.Character.Animate
local ASSET_PREFIX = "http://www.roblox.com/asset/?id="
local Workspace = game.Workspace
game.StarterPlayer.AllowCustomAnimations = true
Workspace:SetAttribute("RbxLegacyAnimationBlending", true)
if not (getgenv()).OriginalAnimations then
	(getgenv()).OriginalAnimations = {}
	if Animate:FindFirstChild("pose") then
		local animation = LP.Character.Animate.pose:FindFirstChildOfClass("Animation")
		if animation then
			(getgenv()).OriginalAnimations[3] = animation.AnimationId
		end
	end;
	(getgenv()).OriginalAnimations[1] = Animate.idle.Animation1.AnimationId;
	(getgenv()).OriginalAnimations[2] = Animate.idle.Animation2.AnimationId
	local v285 = (getgenv()).OriginalAnimations
	v285[4] = (Animate.walk:FindFirstChildOfClass("Animation")).AnimationId
	local v286 = (getgenv()).OriginalAnimations
	v286[5] = (Animate.run:FindFirstChildOfClass("Animation")).AnimationId
	local v287 = (getgenv()).OriginalAnimations
	v287[6] = (Animate.jump:FindFirstChildOfClass("Animation")).AnimationId
	local v288 = (getgenv()).OriginalAnimations
	v288[7] = (Animate.climb:FindFirstChildOfClass("Animation")).AnimationId
	local v289 = (getgenv()).OriginalAnimations
	v289[8] = (Animate.fall:FindFirstChildOfClass("Animation")).AnimationId
	if Animate:FindFirstChild("swim") then
		local v290 = (getgenv()).OriginalAnimations
		v290[9] = (Animate.swim:FindFirstChildOfClass("Animation")).AnimationId
		local v291 = (getgenv()).OriginalAnimations
		v291[10] = (Animate.swimidle:FindFirstChildOfClass("Animation")).AnimationId
	end
end
local function getOriginalAnimationId(p1)
	local v285 = (getgenv()).OriginalAnimations[p1]
	return v285
end
local MOPSI = {
		unloaded = false,
		unloading = false,
		conns = {},
		toggles = {},
		espEntries = {},
		esp2Saved = {},
		xraySaved = {},
		antiKillSaved = {},
		antiFlingSaved = {},
		activeFlingTarget = nil,
		invisModel = nil,
		cleanups = {},
		orig = {},
	}
MOPSI.getInvisClone = function()
	if MOPSI.invisModel and MOPSI.invisModel.Parent then
		return MOPSI.invisModel
	end
	return nil
end
MOPSI.getActiveCharacter = function()
	local ghost = MOPSI.getInvisClone()
	if ghost then
		return ghost
	end
	return LP.Character
end
MOPSI.trackConn = function(p1)
		if p1 then
			table.insert(MOPSI.conns, p1)
		end
		local v285 = p1
		return v285
	end
MOPSI.addCleanup = function(p1)
		if type(p1) == "function" then
			table.insert(MOPSI.cleanups, p1)
		end
	end
local initHum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
local initCamera = Workspace.CurrentCamera
local Lighting = game:GetService("Lighting")
MOPSI.orig = {
		WalkSpeed = initHum and initHum.WalkSpeed or 16,
		JumpPower = initHum and initHum.JumpPower or 50,
		HipHeight = initHum and initHum.HipHeight or 0,
		Gravity = Workspace.Gravity,
		FPDH = Workspace.FallenPartsDestroyHeight,
		FOV = initCamera and initCamera.FieldOfView or 70,
		MaxZoom = LP.CameraMaxZoomDistance,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		FogEnd = Lighting.FogEnd,
	}
MOPSI.restoreESP2 = function()
		local v285, v286, v287 = pairs(MOPSI.esp2Saved)
		for k, v in v285, v286, v287 do
			if k and k.Parent then
				pcall(function()
					k.Size = v.Size
					k.Transparency = v.Transparency
					k.Color = v.Color
					k.Material = v.Material
					k.CanCollide = v.CanCollide
				end)
			end
		end
		table.clear(MOPSI.esp2Saved)
	end
MOPSI.restoreXray = function()
		local v285, v286, v287 = pairs(MOPSI.xraySaved)
		for k, v in v285, v286, v287 do
			if k and k.Parent then
				pcall(function()
					k.LocalTransparencyModifier = v
				end)
			end
		end
		table.clear(MOPSI.xraySaved)
	end
MOPSI.restoreAntiKill = function()
		local v285, v286, v287 = pairs(MOPSI.antiKillSaved)
		for k, v in v285, v286, v287 do
			if k and k.Parent then
				pcall(function()
					k.CanTouch = v
				end)
			end
		end
		table.clear(MOPSI.antiKillSaved)
	end
MOPSI.restoreAntiFling = function()
		local v285, v286, v287 = pairs(MOPSI.antiFlingSaved)
		for k, v in v285, v286, v287 do
			if k and k.Parent then
				pcall(function()
					k.CanCollide = v
				end)
			end
		end
		table.clear(MOPSI.antiFlingSaved)
	end
local v1 = nil
local VirtualUser = game:GetService("VirtualUser")
local v2 = MOPSI.trackConn
v2((game:GetService("Players")).LocalPlayer.Idled:connect(function()
	local v285 = VirtualUser
	local v286 = VirtualUser.Button2Down
	v286(v285, Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
	task.wait(1)
	local v287 = VirtualUser
	local v288 = VirtualUser.Button2Up
	v288(v287, Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
end))
local v3 = 0
local v4 = 0
local v5 = getgenv()
v5.Settings = {
		Favorite = {},
		Custom = {
			Name = nil,
			Idle = nil,
			Idle2 = nil,
			Idle3 = nil,
			Walk = nil,
			Run = nil,
			Jump = nil,
			Climb = nil,
			Fall = nil,
			Swim = nil,
			SwimIdle = nil,
			Wave = 9527883498,
			Laugh = 507770818,
			Cheer = 507770677,
			Point = 507770453,
			Sit = 2506281703,
			Dance = 507771019,
			Dance2 = 507776043,
			Dance3 = 507777268,
			Weight = 9,
			Weight2 = 1,
		},
		Chat = false,
		Day = false,
		Player = nil,
		EmoteChat = false,
		Animate = false,
		RandomAnim = false,
		Refresh = false,
		DeathPosition = nil,
		Noclip = false,
		RapePlayer = false,
		TwerkAss = false,
		TwerkAss2 = false,
		Annoy = false,
		PlayAlways = false,
		Platform = false,
		FlySpeed = 50,
		InfJump = false,
		AntiKill = false,
		ClickTeleport = false,
		ClickToSelect = false,
		AnimationSpeedToggle = false,
		EmotePrefix = "/em",
		AnimationPrefix = "/a",
		EmoteSpeed = 1,
		AnimationSpeed = 1,
		ReverseSpeed = -1,
		SelectedAnimation = "",
		LastEmote = "",
		Looped = false,
		Reversed = false,
		Time = false,
		TimePosition = 1,
		Orbit = false,
		OrbitRadius = 5,
		OrbitSpeed = 5,
		ESP = false,
		ESP2 = false,
		ESP_Names = true,
		ESP_Health = true,
		ESPHue = 0,
		Xray = false,
		Crosshair = false,
		CrosshairHue = 0,
		CrosshairSize = 10,
		Spin = false,
		SpinSpeed = 10,
		AntiFling = false,
		WalkFling = false,
		AutoFarm = false,
		ChatSpam = false,
		SpamMessage = "MOPSI",
		SpamDelay = 1000,
		FrogJump = false,
		FrogPower = 60,
		WalkSpeed = 16,
		JumpPower = 50,
		WhiteList = {},
		Gyroscope = false,
		GyroSensitivity = 15,
		GyroInvertX = false,
		GyroInvertY = false,
		AntiVoid = false,
		FreeCamSpeed = 60,
		Waypoints = {},
		Favorites = {},
		AnimFavorites = { Emotes = {}, AnimPacks = {} },
		Hotkeys = {},
		Theme = "Darker",
		UITransparency = false,
		Language = "English",
		PickerWidth = nil,
		PickerHeight = nil,
		NotifyScale = 100,
		TargetHighlight = true,
		TargetHighlightHue = 1 / 6,
		HideHotkeys = false,
		MenuKeybind = "RightAlt",
		Keybinds = {},
	}
MOPSI.configFile = "MOPSI-Hub/mopsi_config.txt"
if isfolder and ((makefolder and not isfolder("MOPSI-Hub"))) then
	pcall(makefolder, "MOPSI-Hub")
end
if isfile and not isfile(MOPSI.configFile) then
	if isfile("MOPSI-Hub/Animations_Settings.txt") and readfile then
		local okLeg, legData = pcall(function()
			return (game:GetService("HttpService")):JSONDecode(readfile("MOPSI-Hub/Animations_Settings.txt"))
		end)
		if okLeg and type(legData) == "table" then
			(getgenv()).Settings = legData
		end
	end
	if writefile then
		local v285 = pcall
		local v286 = writefile
		local HttpService2 = game:GetService("HttpService")
		local v287 = (game:GetService("HttpService")).JSONEncode
		v285(v286, MOPSI.configFile, v287(HttpService2, (getgenv()).Settings))
	end
end
UpdateFile = function()
		if MOPSI.unloading then
			return
		end
		if writefile then
			if isfolder and ((makefolder and not isfolder("MOPSI-Hub"))) then
				pcall(makefolder, "MOPSI-Hub")
			end
			local v285 = pcall
			local v286 = writefile
			local HttpService2 = game:GetService("HttpService")
			local v287 = (game:GetService("HttpService")).JSONEncode
			v285(v286, MOPSI.configFile, v287(HttpService2, (getgenv()).Settings))
		end
	end
if readfile and isfile(MOPSI.configFile) then
	local v285 = getgenv()
	local HttpService2 = game:GetService("HttpService")
	local okCfg, decodedCfg = pcall(HttpService2.JSONDecode, HttpService2, readfile(MOPSI.configFile))
	if okCfg and type(decodedCfg) == "table" then
		v285.Settings = decodedCfg
	end
	if Settings.EmotePrefix and Settings.EmotePrefix == "/e" then
		Settings.EmotePrefix = "/em"
		UpdateFile()
	end
	local v287 = nil
	if Settings.FrogJump == v287 then
		v287 = false
		Settings.FrogJump = v287
	end
	v287 = Settings.FrogPower
	local v288 = nil
	if v287 == v288 then
		v288 = 60
		Settings.FrogPower = v288
	end
	v288 = Settings.WalkSpeed
	local v289 = nil
	if v288 == v289 then
		v289 = 16
		Settings.WalkSpeed = v289
	end
	v289 = Settings.JumpPower
	local v290 = nil
	if v289 == v290 then
		v290 = 50
		Settings.JumpPower = v290
	end
	v290 = Settings.WhiteList
	local v291 = nil
	if v290 == v291 then
		Settings.WhiteList = {}
	end
	v291 = Settings.Gyroscope
	local v292 = nil
	if v291 == v292 then
		v292 = false
		Settings.Gyroscope = v292
	end
	v292 = Settings.GyroSensitivity
	local v293 = nil
	if v292 == v293 then
		v293 = 15
		Settings.GyroSensitivity = v293
	end
	v293 = Settings.GyroInvertX
	local v294 = nil
	if v293 == v294 then
		v294 = false
		Settings.GyroInvertX = v294
	end
	v294 = Settings.GyroInvertY
	local v295 = nil
	if v294 == v295 then
		v295 = false
		Settings.GyroInvertY = v295
	end
	v295 = Settings.AntiVoid
	local v296 = nil
	if v295 == v296 then
		v296 = false
		Settings.AntiVoid = v296
	end
	v296 = Settings.FreeCamSpeed
	local v297 = nil
	if v296 == v297 then
		v297 = 60
		Settings.FreeCamSpeed = v297
	end
	v297 = Settings.Waypoints
	local v298 = nil
	if v297 == v298 then
		Settings.Waypoints = {}
	end
	v298 = Settings.Favorites
	local v299 = nil
	if v298 == v299 then
		Settings.Favorites = {}
	end
	v299 = Settings.Hotkeys
	local v300 = nil
	if v299 == v300 then
		Settings.Hotkeys = {}
	end
	v300 = Settings.Theme
	local v301 = nil
	if v300 == v301 then
		v301 = "Darker"
		Settings.Theme = v301
	end
	v301 = Settings.UITransparency
	local v302 = nil
	if v301 == v302 then
		v302 = false
		Settings.UITransparency = v302
	end
	v302 = Settings.Language
	if v302 ~= "English" and Settings.Language ~= "Русский" then
		Settings.Language = "English"
	end
	if type(Settings.NotifyScale) ~= "number" then
		Settings.NotifyScale = 100
	else
		Settings.NotifyScale = math.clamp(math.round(Settings.NotifyScale), 50, 180)
	end
	if Settings.TargetHighlight == nil then
		Settings.TargetHighlight = true
	end
	if type(Settings.TargetHighlightHue) ~= "number" then
		Settings.TargetHighlightHue = 1 / 6
	else
		Settings.TargetHighlightHue = math.clamp(Settings.TargetHighlightHue, 0, 1)
	end
	if type(Settings.PickerWidth) ~= "number" then
		Settings.PickerWidth = nil
	end
	if type(Settings.PickerHeight) ~= "number" then
		Settings.PickerHeight = nil
	end
	if type(Settings.HideHotkeys) ~= "boolean" then
		Settings.HideHotkeys = false
	end
	if Settings.MenuKeybind == nil or type(Settings.MenuKeybind) ~= "string" or Settings.MenuKeybind == "" or not Enum.KeyCode[Settings.MenuKeybind] then
		Settings.MenuKeybind = "RightAlt"
	end
	if type(Settings.Keybinds) ~= "table" then
		Settings.Keybinds = {}
	end
	if type(Settings.AnimFavorites) ~= "table" then
		Settings.AnimFavorites = { Emotes = {}, AnimPacks = {} }
	else
		if type(Settings.AnimFavorites.Emotes) ~= "table" then
			Settings.AnimFavorites.Emotes = {}
		end
		if type(Settings.AnimFavorites.AnimPacks) ~= "table" then
			Settings.AnimFavorites.AnimPacks = {}
		end
	end
end
local T = nil
local setLanguage = nil
local refreshUI = nil
local Translations = {
		["Главная"] = "Home",
		["Избранное"] = "Favorites",
		["Троллинг"] = "Trolling",
		["Визуал"] = "Visuals",
		["Движение"] = "Movement",
		["Анимации"] = "Animations",
		["Свои анимации"] = "Custom Animations",
		["Настройки"] = "Settings",
		["MOPSI-Hub - Ошибка"] = "MOPSI-Hub - Error",
		["MOPSI-Hub - Успех"] = "MOPSI-Hub - Success",
		["ОПАСНОСТЬ"] = "DANGER",
		["Игрок зашел"] = "Player joined",
		["Отказ"] = "Denied",
		["Игрок в белом списке"] = "Player is whitelisted",
		["Ошибка"] = "Error",
		["Ошибка!"] = "Error!",
		["Успех"] = "Success",
		["Успех!"] = "Success!",
		["Цель сидит"] = "Target is sitting",
		["У цели отсутствует HumanoidRootPart и Head"] = "Target has no HumanoidRootPart or Head",
		["HumanoidRootPart не найден"] = "HumanoidRootPart not found",
		["MOPSI-Hub успешно загружен"] = "MOPSI-Hub loaded successfully",
		["Нажмите Q, чтобы открыть меню. Мы свернули его, так как вы перешли с другого сервера."] = "Press Q to open the menu. It was minimized after server hop.",
		["Выбор"] = "Select",
		["Поиск (нажмите, если нужно)..."] = "Search (tap if needed)...",
		["Ввод..."] = "Enter...",
		["Выбрать..."] = "Select...",
		["Избранное пусто"] = "Favorites is empty",
		["Нажмите на звёздочку рядом с любой функцией, чтобы добавить её сюда."] = "Tap the star button next to any feature to add it here.",
		["Выбран:"] = "Selected:",
		["Кодером скрипта является @FAUSTssg"] = "Script coded by @FAUSTssg",
		["Скрипт ПОЛНОСТЬЮ БЕСПЛАТНЫЙ, если вы у кого-то его купили, то вы Еблан."] = "This script is 100% FREE. If you bought it from someone, you got scammed (idiot).",
		["Следите за обновлениями!"] = "Stay updated!",
		["Ссылка на Telegram скопирована в буфер обмена!"] = "Telegram link copied to clipboard!",
		["Ваш исполнитель не поддерживает копирование в буфер обмена"] = "Your executor does not support clipboard copying",
		["Выбор цели"] = "Target Selection",
		["Выберите игрока"] = "Select Player",
		["Обновить список игроков"] = "Refresh Player List",
		["Действия и слежка"] = "Actions & Spectate",
		["Телепорт"] = "Teleport",
		["Осмотреть"] = "Inspect",
		["Наблюдать"] = "Spectate",
		["Игрок не найден! Выберите игрока в выпадающем списке выше."] = "Player not found! Select a player from the dropdown above.",
		["Следовать"] = "Follow",
		["Fling (Выбранный)"] = "Fling Target",
		["Игрок не выбран"] = "No player selected",
		["Орбита"] = "Orbit",
		["Радиус орбиты"] = "Orbit Radius",
		["Ввести радиус"] = "Enter Radius",
		["Скорость орбиты"] = "Orbit Speed",
		["Ввести скорость"] = "Enter Speed",
		["Число"] = "Number",
		["Взаимодействие (R15)"] = "Interactions (R15)",
		["Раздражать"] = "Annoy",
		["Надругаться"] = "Bang",
		["Надругаться 3"] = "Bang 3",
		["Надругаться 4"] = "Bang 4",
		["Быть надруганным"] = "Get Banged",
		["Быть надруганным 2"] = "Get Banged 2",
		["Быть надруганным 3"] = "Get Banged 3",
		["Быть надруганным 4"] = "Get Banged 4",
		["Быть надруганным 5"] = "Get Banged 5",
		["Быть надруганным 6"] = "Get Banged 6",
		["Быть надруганным 7"] = "Get Banged 7",
		["Быть надруганным 8"] = "Get Banged 8",
		["Быть надруганным 9"] = "Get Banged 9",
		["Быть надруганным 10"] = "Get Banged 10",
		["Быть надруганным 11"] = "Get Banged 11",
		["Быть надруганным 12"] = "Get Banged 12",
		["Быть надруганным 13"] = "Get Banged 13",
		["Шлепнуть по заднице"] = "Slap Ass",
		["Минет"] = "Suck",
		["Преследовать"] = "Stalk / Follow",
		["Игрок не найден! Выберите игрока в списке выше."] = "Player not found! Select a player in the list above.",
		["ESP и хитбоксы"] = "ESP & Hitboxes",
		["Включить ESP"] = "Enable ESP",
		["Включить ESP2 (Хитбоксы)"] = "Enable ESP2 (Hitboxes)",
		["Отображать имена"] = "Show Names",
		["Отображать здоровье"] = "Show Health",
		["Цвет ESP (HUE)"] = "ESP Color (HUE)",
		["Прицел (Crosshair)"] = "Crosshair",
		["Включить Crosshair"] = "Enable Crosshair",
		["Цвет Crosshair (HUE)"] = "Crosshair Color (HUE)",
		["Размер Crosshair"] = "Crosshair Size",
		["Ввести размер Crosshair"] = "Enter Crosshair Size",
		["Камера и графика"] = "Camera & Graphics",
		["Угол обзора (FOV)"] = "Field of View (FOV)",
		["Ввести FOV"] = "Enter FOV",
		["Зум"] = "Zoom",
		["Ввести Зум"] = "Enter Zoom",
		["Ввести FPS"] = "Enter FPS Cap",
		["День/Ночь"] = "Day/Night",
		["Full Bright (Яркий свет)"] = "Full Bright",
		["Гироскоп (BETA)"] = "Gyroscope (BETA)",
		["Включить гироскоп (BETA)"] = "Enable Gyroscope (BETA)",
		["Гироскоп"] = "Gyroscope",
		["Датчик гироскопа недоступен на этом устройстве"] = "Gyroscope sensor is unavailable on this device",
		["Чувствительность гироскопа"] = "Gyro Sensitivity",
		["Ввести чувствительность гироскопа"] = "Enter Gyro Sensitivity",
		["Число (1-100)"] = "Number (1-100)",
		["Инвертировать ось X (горизонт)"] = "Invert X Axis (Horizontal)",
		["Инвертировать ось Y (вертикаль)"] = "Invert Y Axis (Vertical)",
		["Выдача предметов"] = "Item Giver",
		["Список предметов"] = "Items List",
		["Поиск предмета"] = "Search Item",
		["Название предмета"] = "Item name",
		["Обновить список предметов"] = "Refresh Items List",
		["Выдать всё (ReplicatedStorage)"] = "Give All (ReplicatedStorage)",
		["Спам в чат"] = "Chat Spam",
		["Включить спам"] = "Enable Chat Spam",
		["Сообщение для спама"] = "Spam Message",
		["Текст для спама"] = "Spam text",
		["Задержка (Мс)"] = "Spam Delay (Ms)",
		["Ввести задержку (Мс)"] = "Enter Spam Delay (Ms)",
		["Любое число (мс)"] = "Any number (ms)",
		["Задержка спама"] = "Spam Delay",
		["Параметры персонажа"] = "Character Stats",
		["Скорость ходьбы"] = "WalkSpeed",
		["Ввести скорость ходьбы"] = "Enter WalkSpeed",
		["Сила прыжка"] = "JumpPower",
		["Ввести силу прыжка"] = "Enter JumpPower",
		["Гравитация"] = "Gravity",
		["Ввести гравитацию"] = "Enter Gravity",
		["Высота бедер"] = "HipHeight",
		["Ввести высоту бедер"] = "Enter HipHeight",
		["Полёт и коллизия"] = "Flight & Collision",
		["Скорость полета"] = "Fly Speed",
		["Ввести скорость полета"] = "Enter Fly Speed",
		["Свободная камера (FreeCam)"] = "FreeCam",
		["FreeCam (Свободная камера)"] = "FreeCam (Free Camera)",
		["Скорость FreeCam"] = "FreeCam Speed",
		["Ввести скорость FreeCam"] = "Enter FreeCam Speed",
		["Защита и телепорт"] = "Protection & Teleport",
		["Anti-Fling (Анти-Флинг) (BETA)"] = "Anti-Fling (BETA)",
		["Клик-телепорт включен; CTRL + Клик (или тап на телефоне)"] = "Click-TP enabled: CTRL + Click (or tap on mobile)",
		["When you reset your character, you'll respawn in the same position you"] = "When you reset your character, you'll respawn in the same position you",
		["died in."] = "died in.",
		["Точки телепорта"] = "Waypoints",
		["Точка не найдена"] = "Waypoint not found",
		["Название точки"] = "Waypoint Name",
		["Пусто = авто (Точка 1...)"] = "Empty = auto (Waypoint 1...)",
		["Сохранённые точки (Телепорт)"] = "Saved Waypoints (Teleport)",
		["Сохранить текущую позицию"] = "Save Current Position",
		["Персонаж не найден"] = "Character not found",
		["Точка "] = "Waypoint ",
		["Точка сохранена"] = "Waypoint Saved",
		["Телепортироваться к выбранной"] = "Teleport to Selected",
		["Сначала выберите точку из списка"] = "Select a waypoint from the list first",
		["Удалить выбранную точку"] = "Delete Selected Waypoint",
		["Точка удалена"] = "Waypoint Deleted",
		["Эффекты и трюки"] = "Effects & Tricks",
		["Frog Jump (Лягушка)"] = "Frog Jump",
		["Сила Лягушки"] = "Frog Jump Power",
		["Ввести силу лягушки"] = "Enter Frog Power",
		["Spin (Вращение)"] = "Spin",
		["Скорость вращения"] = "Spin Speed",
		["Ввести скорость вращения"] = "Enter Spin Speed",
		["Невидимка (BETA)"] = "Invisible (BETA)",
		["Запись маршрута"] = "Path Recorder",
		["Статус записи"] = "Recording Status",
		["Готово к записи"] = "Ready to record",
		["Начать запись"] = "Start Recording",
		["Идёт запись..."] = "Recording...",
		["Остановить запись"] = "Stop Recording",
		["Воспроизвести (Цикл)"] = "Play (Loop)",
		["Нет записи!"] = "No recording!",
		["Воспроизведение..."] = "Playing...",
		["Остановить воспроизведение"] = "Stop Playback",
		["Остановлено"] = "Stopped",
		["Эмоции и паки (R15)"] = "Emotes & Packs (R15)",
		["Информация об анимации"] = "Animation Info",
		["Эмоции (R15)"] = "Emotes (R15)",
		["Выбрать анимацию"] = "Select Animation Pack",
		["Играть анимацию (ID)"] = "Play Animation (ID)",
		["ID анимации"] = "Animation ID",
		["Случайная анимация"] = "Random Animation",
		["Сбросить анимации"] = "Reset Animations",
		["Скорость анимации"] = "Animation Speed",
		["Ввести скорость анимации"] = "Enter Animation Speed",
		["Позы и стойки (R15)"] = "Poses & Stances (R15)",
		["Быстрая настройка"] = "Quick Setup",
		["Эмоции (Анимация)"] = "Emote Slot (Custom)",
		["Сначала выберите эмоцию во вкладке (Главная)!"] = "Select an emote in Animations first!",
		["Случайная анимация покоя"] = "Random Idle Animation",
		["Выбрать случайные анимации из эмоций"] = "Randomize All Animation Slots",
		["Слоты анимаций"] = "Animation Slots",
		["Установить Idle1"] = "Set Idle 1",
		["Установить Idle2"] = "Set Idle 2",
		["Установить Ходьбу"] = "Set Walk",
		["Установить Бег"] = "Set Run",
		["Установить Прыжок"] = "Set Jump",
		["Установить Лазание"] = "Set Climb",
		["Установить Падение"] = "Set Fall",
		["Установить Плавание (Покой)"] = "Set Swim Idle",
		["Установить Плавание"] = "Set Swim",
		["Автоматизация"] = "Automation",
		["Авто-фарм"] = "Auto Farm",
		["Полет"] = "Flight",
		["Активирован режим фарминга."] = "Auto-farm mode activated.",
		["Золото собрано!"] = "Gold collected!",
		["Внешний вид"] = "Appearance",
		["Язык (Language)"] = "Language",
		["Цветовая тема"] = "Color Theme",
		["Прозрачность меню"] = "Menu Transparency",
		["Белый список (WhiteList)"] = "Whitelist",
		["Участники:"] = "Members:",
		["Выбрать игрока для WhiteList"] = "Select Player for Whitelist",
		["Добавить в WhiteList"] = "Add to Whitelist",
		["Удалить из WhiteList"] = "Remove from Whitelist",
		["Обновить список удаления"] = "Refresh Removal List",
		["Сервер и сброс"] = "Server & Reset",
		["Перезайти"] = "Rejoin",
		["Выгрузить меню"] = "Unload Menu",
		["Сбросить настройки"] = "Reset Settings",
		["Файл настроек удален. Пожалуйста, перезапустите скрипт или перезайдите в игру."] = "Settings file deleted. Please re-execute the script or rejoin.",
		["Файл настроек не найден или ваше ПО не поддерживает удаление файлов."] = "Settings file not found or your executor cannot delete files.",
		["Сохранить текущие анимации (Файл)"] = "Save Current Animations (File)",
		["сохранены в папку workspace!"] = "saved to workspace folder!",
		["скопированы в буфер обмена"] = "copied to clipboard",
		["Экзекутор не поддерживает writefile и setclipboard"] = "Executor does not support writefile or setclipboard",
		["Персонаж или скрипт Animate не найдены"] = "Character or Animate script not found",
		["Локальные скрипты"] = "LocalScripts",
		["Выберите локальный скрипт"] = "Select LocalScript",
		["Скрипт выбран"] = "Script Selected",
		["Поиск скрипта (название/путь)"] = "Search Script (name/path)",
		["Название или путь"] = "Name or path",
		["Включить/Выключить выбранный скрипт"] = "Toggle Selected Script",
		["Скрипт изменен"] = "Script Toggled",
		["Сначала выберите скрипт из списка!"] = "Select a script from the list first!",
		["Список обновлен"] = "List Updated",
		["Обновить список скриптов"] = "Refresh Scripts List",
		["Меню уже загружено!"] = "Menu is already loaded!",
		["Размер уведомлений (%)"] = "Notification Size (%)",
		["Подсветка цели"] = "Target Highlight",
		["Цвет подсветки цели (HUE)"] = "Target Highlight Color (HUE)",
		["Скрыть хоткеи"] = "Hide Hotkeys",
		["Показать хоткеи"] = "Show Hotkeys",
		["Server Hop"] = "Server Hop",
		["Low Online"] = "Low Online",
		["Поиск другого сервера..."] = "Searching for another server...",
		["Поиск сервера с низким онлайном..."] = "Searching for a low-player server...",
		["Телепорт на другой сервер"] = "Teleporting to another server",
		["Подходящих серверов не найдено"] = "No suitable servers found",
		["Не удалось получить список серверов"] = "Failed to fetch server list",
		["Клавиша меню"] = "Menu Keybind",
	}
local ReverseTranslations = {}
local v6, v7, v8 = pairs(Translations)
for k, v in v6, v7, v8 do
	if not ReverseTranslations[v] then
		ReverseTranslations[v] = k
	end
end
ReverseTranslations["When you reset your character, you'll respawn in the same position you"] = "После сброса/смерти вы возродитесь на том же месте,"
ReverseTranslations["died in."] = "где умерли."
local function isRussian()
	local v285 = Settings.Language == "Русский" or Settings.Language == "Russian"
	return v285
end
local function translateDynamicToEN(p1)
	local v285 = p1:match("^Телепортирован к (.+)$")
	if v285 then
		local v301 = "Teleported to " .. v285
		return v301
	end
	v285 = p1:match("^Осмотр (.+)$")
	if v285 then
		local v301 = "Inspecting " .. v285
		return v301
	end
	v285 = p1:match("^Наблюдение за (.+)$")
	if v285 then
		local v301 = "Spectating " .. v285
		return v301
	end
	v285 = p1:match("^Прекращено наблюдение за (.+)$")
	if v285 then
		local v301 = "Stopped spectating " .. v285
		return v301
	end
	v285 = p1:match("^Администратор на сервере: (.+)$")
	if v285 then
		local v301 = "Admin in server: " .. v285
		return v301
	end
	local v286, v287 = p1:match("^Загружено (%d+) анимаций и (%d+) эмоций!$")
	local v288 = v286
	local v289 = v287
	if v288 and v289 then
		local v301 = "Loaded " .. (v288  .. (" animations and " .. (v289  .. " emotes!")))
		return v301
	end
	v285 = p1:match("^Записано кадров: (%d+)$")
	if v285 then
		local v301 = "Recorded frames: " .. v285
		return v301
	end
	v285 = p1:match("^Перемещён к точке: (.+)$")
	if v285 then
		local v301 = "Teleported to waypoint: " .. v285
		return v301
	end
	v285 = p1:match("^Установлено: (.+) мс$")
	if v285 then
		local v301 = "Set to: " .. (v285  .. " ms")
		return v301
	end
	v285 = p1:match("^Игрок (.+) добавлен$")
	if v285 then
		local v301 = "Player " .. (v285  .. " added")
		return v301
	end
	v285 = p1:match("^Игрок (.+) удален$")
	if v285 then
		local v301 = "Player " .. (v285  .. " removed")
		return v301
	end
	v285 = p1:match("^Найдено локальных скриптов: (%d+)$")
	if v285 then
		local v301 = "LocalScripts found: " .. v285
		return v301
	end
	if p1 == "Состояние: Выключен" then
		local v301 = "State: Disabled"
		return v301
	end
	if p1 == "Состояние: Включен" then
		local v301 = "State: Enabled"
		return v301
	end
	v285 = p1:match("^(.+) теперь ВЫКЛЮЧЕН$")
	if v285 then
		local v301 = v285  .. " is now DISABLED"
		return v301
	end
	v285 = p1:match("^(.+) теперь ВКЛЮЧЕН$")
	if v285 then
		local v301 = v285  .. " is now ENABLED"
		return v301
	end
	v285 = p1:match("^Анимации (.+)$")
	if v285 then
		local v301 = "Animations for " .. v285
		return v301
	end
	local v290, v291, v292 = p1:match("^Выбранная анимация: (.-) // Скорость: (.-) // Заморожено: (.-)$")
	local v293 = v290
	local v294 = v291
	local v295 = v292
	if v293 then
		local v301 = v295 == "Да" and "Yes" or (v295 == "Нет" and "No" or v295)
		local v302 = "Selected animation: " .. (v293  .. (" // Speed: " .. (v294  .. (" // Frozen: " .. v301))))
		return v302
	end
	local v296, v297 = p1:match("^Текущая анимация: (.-) // Скорость: (.-)$")
	local v298 = v296
	local v299 = v297
	if v298 then
		local v301 = "Current animation: " .. (v298  .. (" // Speed: " .. v299))
		return v301
	end
	local v300 = nil
	return v300
end
local function translateDynamicToRU(p1)
	local v285 = p1:match("^Recorded frames: (%d+)$")
	if v285 then
		local v297 = "Записано кадров: " .. v285
		return v297
	end
	local v286, v287, v288 = p1:match("^Selected animation: (.-) // Speed: (.-) // Frozen: (.-)$")
	local v289 = v286
	local v290 = v287
	local v291 = v288
	if v289 then
		local v297 = v291 == "Yes" and "Да" or (v291 == "No" and "Нет" or v291)
		local v298 = "Выбранная анимация: " .. (v289  .. (" // Скорость: " .. (v290  .. (" // Заморожено: " .. v297))))
		return v298
	end
	local v292, v293 = p1:match("^Current animation: (.-) // Speed: (.-)$")
	local v294 = v292
	local v295 = v293
	if v294 then
		local v297 = "Текущая анимация: " .. (v294  .. (" // Скорость: " .. v295))
		return v297
	end
	local v296 = nil
	return v296
end
T = function(p1)
		if type(p1) ~= "string" then
			local v286 = p1
			return v286
		end
		if isRussian() then
			local v286 = ReverseTranslations[p1] or (translateDynamicToRU(p1) or p1)
			return v286
		end
		local v285 = Translations[p1] or (translateDynamicToEN(p1) or p1)
		return v285
	end
local v9 = {}
refreshUI = function(p1)
		if type(p1) == "function" then
			table.insert(v9, p1)
		end
	end
local function v10(p1)
	if not p1 then
		return
	end
	local v285 = isRussian() and ReverseTranslations or Translations
	local v286 = ipairs
	local v287, v288, v289 = v286(p1:GetDescendants())
	for k, v in v287, v288, v289 do
		if v:IsA("TextLabel") or v:IsA("TextButton") then
			local v290 = v.Text
			if v290 and v290 ~= "" then
				local v291 = v285[v290]
				if v291 and v291 ~= v290 then
					v.Text = v291
				elseif not isRussian() then
					local v292 = translateDynamicToEN(v290)
					if v292 then
						v.Text = v292
					end
				else
					local v292 = translateDynamicToRU(v290)
					if v292 then
						v.Text = v292
					end
				end
			end
		elseif v:IsA("TextBox") then
			local v290 = v.PlaceholderText
			if v290 and v290 ~= "" then
				local v291 = v285[v290]
				if v291 and v291 ~= v290 then
					v.PlaceholderText = v291
				end
			end
		end
	end
end
setLanguage = function()
		local v285, v286, v287 = ipairs(v9)
		for k, v in v285, v286, v287 do
			pcall(v)
		end
		local activeFluent = MOPSI._fluent
		local activeWin = MOPSI._window
		local mainGui = activeFluent and activeFluent.GUI or (activeWin and activeWin.Root and activeWin.Root:FindFirstAncestorOfClass("ScreenGui"))
		if mainGui then
			v10(mainGui)
		end
		if activeWin and activeWin.Root and activeWin.Root ~= mainGui then
			v10(activeWin.Root)
		end
		if MOPSI.activePicker then
			v10(MOPSI.activePicker)
		end
		local v288 = LP and LP:FindFirstChild("PlayerGui")
		local v289 = (mainGui and mainGui.Parent and mainGui.Parent:FindFirstChild("MOPSI_HotkeysGui")) or (v288 and v288:FindFirstChild("MOPSI_HotkeysGui"))
		if v289 then
			v10(v289)
		end
	end
local httpRequest = syn and syn.request or (http and http.request or (http_request or (fluxus and fluxus.request or request)))
local HttpService = game:GetService("HttpService")
local serverHop = function(lowOnline)
		if MOPSI._hopping then
			return
		end
		local hopSeq = (MOPSI._hopSeq or 0) + 1
		MOPSI._hopSeq = hopSeq
		MOPSI._hopping = true
		task.delay(15, function()
			if MOPSI._hopSeq == hopSeq then
				MOPSI._hopping = false
			end
		end)
		task.spawn(function()
			local function stopHop()
				if MOPSI._hopSeq == hopSeq then
					MOPSI._hopping = false
				end
			end
			local function fetchPage(sortOrder, cursor)
				local path = "v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=" .. sortOrder .. "&limit=100" .. (cursor and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
				local hosts = { "https://games.roblox.com/", "https://games.roproxy.com/" }
				local lastErr = "no http"
				for _, host in ipairs(hosts) do
					local url = host .. path
					local function tryDecode(raw)
						if type(raw) ~= "string" or raw == "" then
							return nil
						end
						local okD, dec = pcall(HttpService.JSONDecode, HttpService, raw)
						if okD and type(dec) == "table" and type(dec.data) == "table" then
							return dec
						end
						if okD and type(dec) == "table" and type(dec.errors) == "table" and dec.errors[1] then
							lastErr = tostring(dec.errors[1].message or dec.errors[1].code or "API error")
						end
						return nil
					end
					if httpRequest then
						local okReq, res = pcall(httpRequest, {
							Url = url,
							Method = "GET",
							Headers = {
								["Accept"] = "application/json",
							},
						})
						if okReq and type(res) == "table" then
							if res.StatusCode == nil or (res.StatusCode >= 200 and res.StatusCode < 300) then
								local dec = tryDecode(res.Body)
								if dec then
									return dec
								end
							else
								lastErr = "HTTP " .. tostring(res.StatusCode)
								tryDecode(res.Body)
							end
						end
					end
					local okGet, rawGet = pcall(function()
						return game:HttpGet(url)
					end)
					if okGet then
						local dec = tryDecode(rawGet)
						if dec then
							return dec
						end
					end
					local okAsync, rawAsync = pcall(function()
						return game:HttpGetAsync(url)
					end)
					if okAsync then
						local dec = tryDecode(rawAsync)
						if dec then
							return dec
						end
					end
				end
				return nil, lastErr
			end
			local function collectFromOrder(sortOrder, maxPages, targetCount, outList)
				local cursor = nil
				local gotAnyPage = false
				local errMsg = nil
				for page = 1, maxPages do
					if MOPSI.unloaded or MOPSI._hopSeq ~= hopSeq then
						break
					end
					local decoded, fetchErr = fetchPage(sortOrder, cursor)
					if not decoded then
						errMsg = fetchErr
						break
					end
					gotAnyPage = true
					for _, srv in ipairs(decoded.data) do
						if type(srv) == "table" and srv.id and tostring(srv.id) ~= tostring(game.JobId) then
							local playing = tonumber(srv.playing) or 0
							local maxP = tonumber(srv.maxPlayers) or 0
							if playing > 0 and maxP > 0 and playing < maxP then
								table.insert(outList, { id = tostring(srv.id), playing = playing })
							end
						end
					end
					cursor = decoded.nextPageCursor
					if not cursor or cursor == "" or #outList >= targetCount then
						break
					end
					task.wait(0.25)
				end
				return gotAnyPage, errMsg
			end

			notifySuccessTimed("Server Hop", lowOnline and "Поиск сервера с низким онлайном..." or "Поиск другого сервера...", 3)
			local candidates = {}
			local anyDecoded, lastErr
			if lowOnline then
				anyDecoded, lastErr = collectFromOrder("Asc", 5, 10, candidates)
			else
				anyDecoded, lastErr = collectFromOrder("Desc", 2, 15, candidates)
				if #candidates == 0 and not MOPSI.unloaded then
					local okAsc, errAsc = collectFromOrder("Asc", 3, 15, candidates)
					anyDecoded = anyDecoded or okAsc
					lastErr = lastErr or errAsc
				end
			end

			if not anyDecoded then
				stopHop()
				warn("[MOPSI-Hub] ServerHop error: " .. tostring(lastErr))
				notifyError("Ошибка", "Не удалось получить список серверов")
				return
			end
			if #candidates == 0 then
				stopHop()
				notifyError("Server Hop", "Подходящих серверов не найдено")
				return
			end
			if lowOnline then
				table.sort(candidates, function(a, b)
					return a.playing < b.playing
				end)
			else
				for i = #candidates, 2, -1 do
					local j = math.random(1, i)
					candidates[i], candidates[j] = candidates[j], candidates[i]
				end
			end
			local TeleportService = game:GetService("TeleportService")
			local idx = 1
			local failConn = nil
			local function tryJoin()
				if MOPSI.unloaded or MOPSI._hopSeq ~= hopSeq or idx > #candidates or idx > 4 then
					stopHop()
					if failConn then
						pcall(function()
							failConn:Disconnect()
						end)
						failConn = nil
					end
					if idx > 1 and not MOPSI.unloaded then
						notifyError("Server Hop", "Подходящих серверов не найдено")
					end
					return
				end
				local picked = candidates[idx]
				idx = idx + 1
				if lowOnline then
					notifySuccessTimed("Low Online", "Low Online (" .. tostring(picked.playing) .. ")", 3)
				else
					notifySuccessTimed("Server Hop", "Телепорт на другой сервер", 3)
				end
				local okTp, errTp = pcall(function()
					TeleportService:TeleportToPlaceInstance(game.PlaceId, picked.id, LP)
				end)
				if not okTp then
					warn("[MOPSI-Hub] Teleport error: " .. tostring(errTp))
					task.defer(tryJoin)
				end
			end
			failConn = MOPSI.trackConn(TeleportService.TeleportInitFailed:Connect(function(player)
				if player == LP then
					task.delay(0.5, tryJoin)
				end
			end))
			tryJoin()
		end)
	end
getPlayersByName = function(p1)
		local v285 = string.lower(p1)
		local v286 = #p1
		local v287 = {}
		local v288 = pairs
		local v289, v290, v291 = v288((game:GetService("Players")):GetPlayers())
		for k, v in v289, v290, v291 do
			local v292 = v.Name
			if v292 ~= (game:GetService("Players")).LocalPlayer then
				if v285:sub(0, 1) == "@" then
					local v293 = string.sub
					local v294 = v293(string.lower(v.Name), 1, v286 - 1)
					if v294 == v285:sub(2) then
						local v295 = v
						return v295
					end
				else
					local v293 = string.sub
					local v294 = v293(string.lower(v.Name), 1, v286) == v285
					if not v294 then
						local v295 = string.sub
						v294 = v295(string.lower(v.DisplayName), 1, v286) == v285
					end
					if v294 then
						local v295 = v
						return v295
					end
				end
			end
		end
	end
local v11 = nil
local function v12(p1)
	if v11 then
		pcall(function()
			v11:Destroy()
		end)
		v11 = nil
	end
	if MOPSI.targetCharConn then
		pcall(function()
			MOPSI.targetCharConn:Disconnect()
		end)
		MOPSI.targetCharConn = nil
	end
	MOPSI.trackedTargetPlayer = (p1 and p1.Parent) and p1 or nil
	local function attachToChar(char)
		if v11 then
			pcall(function()
				v11:Destroy()
			end)
			v11 = nil
		end
		if MOPSI.unloaded or Settings.TargetHighlight == false or not char or not char.Parent then
			return
		end
		v11 = Instance.new("Highlight")
		v11.Name = "MOPSI_ESP"
		v11.FillColor = Color3.fromHSV(Settings.TargetHighlightHue or (1 / 6), 1, 1)
		v11.FillTransparency = .5
		v11.OutlineColor = Color3.fromRGB(0, 0, 0)
		v11.OutlineTransparency = 0
		v11.Adornee = char
		v11.Parent = char
	end
	if MOPSI.trackedTargetPlayer then
		local targetPlr = MOPSI.trackedTargetPlayer
		MOPSI.targetCharConn = targetPlr.CharacterAdded:Connect(function(newChar)
			if MOPSI.unloaded or MOPSI.trackedTargetPlayer ~= targetPlr then
				return
			end
			attachToChar(newChar)
			task.delay(.35, function()
				if not MOPSI.unloaded and MOPSI.trackedTargetPlayer == targetPlr and targetPlr.Character == newChar and Settings.TargetHighlight ~= false then
					if not v11 or not v11.Parent or v11.Parent ~= newChar then
						attachToChar(newChar)
					end
				end
			end)
		end)
		if targetPlr.Character then
			attachToChar(targetPlr.Character)
		end
	end
end
MOPSI.setTargetHighlight = v12
MOPSI.updateTargetHighlightColor = function()
	if v11 and v11.Parent then
		v11.FillColor = Color3.fromHSV(Settings.TargetHighlightHue or (1 / 6), 1, 1)
	end
end
MOPSI.trackConn((game:GetService("Players")).PlayerRemoving:Connect(function(plr)
	if MOPSI.trackedTargetPlayer == plr then
		v12(nil)
	end
end))
MOPSI.addCleanup(function()
	if MOPSI.targetCharConn then
		pcall(function()
			MOPSI.targetCharConn:Disconnect()
		end)
		MOPSI.targetCharConn = nil
	end
	MOPSI.trackedTargetPlayer = nil
end)
local v13 = function(p1)
		if MOPSI.unloaded or p1 == game.Players.LocalPlayer then
			return
		end
		local function v285(p2)
			if MOPSI.unloaded or not p2 then
				return
			end
			local hrp = p2:WaitForChild("HumanoidRootPart", 10)
			if MOPSI.unloaded or not hrp then
				return
			end
			local highlight = Instance.new("Highlight")
			highlight.Name = "MOPSI_GlobalESP"
			highlight.FillTransparency = .5
			highlight.OutlineTransparency = 0
			highlight.Parent = p2
			local billboard = Instance.new("BillboardGui")
			billboard.Name = "MOPSI_Billboard"
			billboard.AlwaysOnTop = true
			local v287 = billboard
			v287.Size = UDim2.new(0, 200, 0, 50)
			local v288 = billboard
			v288.ExtentsOffset = Vector3.new(0, 3, 0)
			local v289 = billboard
			v289.Parent = p2:WaitForChild("Head", 10) or hrp
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			local v290 = label
			v290.Size = UDim2.new(1, 0, 1, 0)
			local v291 = label
			v291.TextColor3 = Color3.new(1, 1, 1)
			label.TextStrokeTransparency = 0
			label.Font = Enum.Font.SourceSansBold
			label.Parent = billboard
			local v292 = { highlight = highlight, billboard = billboard }
			table.insert(MOPSI.espEntries, v292)
			local v293 = nil
			v293 = (game:GetService("RunService")).RenderStepped:Connect(function()
					if MOPSI.unloaded or (not p2 or (not p2.Parent or not p1.Parent)) then
						if highlight then
							pcall(function()
								highlight:Destroy()
							end)
						end
						if billboard then
							pcall(function()
								billboard:Destroy()
							end)
						end
						if v293 then
							v293:Disconnect()
						end
						return
					end
					highlight.Enabled = Settings.ESP
					local v294 = Color3.fromHSV(Settings.ESPHue or 0, 1, 1)
					highlight.FillColor = v294
					local v295 = highlight
					v295.OutlineColor = Color3.new(1, 1, 1)
					billboard.Enabled = Settings.ESP and ((Settings.ESP_Names or Settings.ESP_Health))
					if billboard.Enabled then
						local cam2 = Workspace.CurrentCamera
						local v296 = cam2 and ((cam2.CFrame.Position - hrp.Position)).Magnitude or 100
						local v297 = math.clamp
						local v298 = math.floor
						local v299 = v297(v298(140 / math.sqrt(v296 + 8) + .5), 8, 32)
						label.TextSize = v299
						local v300 = billboard
						local v301 = UDim2.new
						local v302 = math.max(160, v299 * 12)
						v300.Size = v301(0, v302, 0, math.max(24, v299 * 2))
						local v303 = ""
						if Settings.ESP_Names then
							v303 = p1.DisplayName
						end
						if Settings.ESP_Health then
							local hum = p2:FindFirstChildOfClass("Humanoid")
							if hum then
								v303 = v303  .. (((v303 ~= "" and " | " or "")) .. (math.floor(hum.Health) .. " HP"))
							end
						end
						label.Text = v303
					end
				end)
			v292.conn = v293
			MOPSI.trackConn(v293)
		end
		local v286 = MOPSI.trackConn
		v286(p1.CharacterAdded:Connect(v285))
		if p1.Character then
			v285(p1.Character)
		end
	end
local v14 = pairs
local v15, v16, v17 = v14(game.Players:GetPlayers())
for k, v in v15, v16, v17 do
	v13(v)
end
local v18 = MOPSI.trackConn
v18(game.Players.PlayerAdded:Connect(v13))
local crosshairGui = Instance.new("ScreenGui")
crosshairGui.Name = "MOPSI_Crosshair"
local v19 = crosshairGui
v19.Parent = game:GetService("CoreGui")
crosshairGui.Enabled = Settings.Crosshair or false
local frame = Instance.new("Frame")
frame.Name = "HorizontalLine"
frame.Parent = crosshairGui
local v20 = frame
v20.AnchorPoint = Vector2.new(.5, .5)
local v21 = frame
v21.Position = UDim2.new(.5, 0, .5, 0)
local v22 = frame
v22.Size = UDim2.new(0, ((Settings.CrosshairSize or 10)) * 2, 0, 2)
local v23 = frame
v23.BackgroundColor3 = Color3.fromHSV(Settings.CrosshairHue or 0, 1, 1)
frame.BorderSizePixel = 0
local frame2 = Instance.new("Frame")
frame2.Name = "VerticalLine"
frame2.Parent = crosshairGui
local v24 = frame2
v24.AnchorPoint = Vector2.new(.5, .5)
local v25 = frame2
v25.Position = UDim2.new(.5, 0, .5, 0)
local v26 = frame2
v26.Size = UDim2.new(0, 2, 0, ((Settings.CrosshairSize or 10)) * 2)
local v27 = frame2
v27.BackgroundColor3 = Color3.fromHSV(Settings.CrosshairHue or 0, 1, 1)
frame2.BorderSizePixel = 0
local function v28()
	crosshairGui.Enabled = Settings.Crosshair
	local v285 = frame
	v285.Size = UDim2.new(0, Settings.CrosshairSize * 2, 0, 2)
	local v286 = frame2
	v286.Size = UDim2.new(0, 2, 0, Settings.CrosshairSize * 2)
	local v287 = Color3.fromHSV(Settings.CrosshairHue, 1, 1)
	frame.BackgroundColor3 = v287
	frame2.BackgroundColor3 = v287
end
local UIS = game:GetService("UserInputService")
local v29 = nil
local v30 = nil
local v31 = 0
local v32 = 0
pcall(function()
	local v285 = MOPSI.trackConn
	v285(UIS.DeviceRotationChanged:Connect(function(p1, p2)
		if typeof(p2) == "CFrame" then
			v29 = p2
		end
	end))
end)
RunService:BindToRenderStep("MOPSI_GyroCamera", Enum.RenderPriority.Camera.Value + 1, function()
	if not Settings.Gyroscope then
		v30 = nil
		v31 = 0
		v32 = 0
		return
	end
	local v285, v286, v287 = pcall(function()
			local v296 = UIS
			return v296:GetDeviceRotation()
		end)
	local v288 = v285
	local v289 = v286
	local v290 = v287
	if v288 and typeof(v290) == "CFrame" then
		v29 = v290
	end
	if not v29 then
		return
	end
	if not v30 then
		v30 = v29
		return
	end
	local v291 = v30:ToObjectSpace(v29)
	v30 = v29
	local v292, v293 = v291:ToEulerAnglesYXZ()
	local v294 = v292
	local v295 = v293
	if math.abs(v294) < 1.5 and math.abs(v295) < 1.5 then
		local v296 = ((Settings.GyroSensitivity or 15)) / 10
		local v297 = Settings.GyroInvertX and -1 or 1
		local v298 = math.clamp
		local v299 = v31 + (v294 * v296) * ((Settings.GyroInvertY and -1 or 1))
		local v300 = -math.rad(78)
		v31 = v298(v299, v300, math.rad(78))
		v32 = v32 + (v295 * v296) * v297
	end
	local cam2 = Workspace.CurrentCamera
	if not cam2 then
		return
	end
	if math.abs(v31) > .0001 or math.abs(v32) > .0001 then
		local cf = cam2.CFrame
		local pos = cam2.Focus.Position
		local v296 = cf.Rotation:PointToObjectSpace(cf.Position - pos)
		local v297, v298 = cf:ToEulerAnglesYXZ()
		local v299 = math.clamp
		local v300 = v297 + v31
		local v301 = -math.rad(82)
		local v302 = v299(v300, v301, math.rad(82))
		local v303 = v298 + v32
		local v304 = CFrame.new(pos)
		local v305 = v304 * CFrame.fromEulerAnglesYXZ(v302, v303, 0)
		cam2.CFrame = v305 * CFrame.new(v296)
	end
end)
task.spawn(function()
	while not MOPSI.unloaded and task.wait(.5) do
		if Settings.ESP2 and not MOPSI.unloaded then
			local v285, v286, v287 = pairs(MOPSI.esp2Saved)
			for k, v in v285, v286, v287 do
				if not k or not k.Parent then
					local v292 = nil
					MOPSI.esp2Saved[k] = v292
				end
			end
			local v288 = ipairs
			local v289, v290, v291 = v288(game.Players:GetPlayers())
			for k, v in v289, v290, v291 do
				if v ~= LP and v.Character then
					local hrp = v.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						if not MOPSI.esp2Saved[hrp] then
							MOPSI.esp2Saved[hrp] = {
									Size = hrp.Size,
									Transparency = hrp.Transparency,
									Color = hrp.Color,
									Material = hrp.Material,
									CanCollide = hrp.CanCollide,
								}
						end
						hrp.Size = Vector3.new(4, 6, 2)
						hrp.Transparency = .7
						hrp.Color = Color3.fromHSV(Settings.ESPHue or 0, 1, 1)
						hrp.Material = Enum.Material.Neon
						hrp.CanCollide = false
					end
				end
			end
		end
	end
end)
local function v33()
	local v285 = ipairs
	local v286, v287, v288 = v285(game.Players:GetPlayers())
	for k, v in v286, v287, v288 do
		if v:GetRankInGroup(1200769) >= 100 or v.UserId == 1 then
			SendError("ОПАСНОСТЬ", "Администратор на сервере: " .. v.Name)
		end
	end
end
local v34 = MOPSI.trackConn
v34(game.Players.PlayerAdded:Connect(function(p1)
	if MOPSI.unloaded then
		return
	end
	SendCheck("Игрок зашел", p1.DisplayName .. (" (@" .. (p1.Name .. ")")))
	v33()
end))
task.defer(function()
	if not MOPSI.unloaded then
		pcall(v33)
	end
end)
local v35 = {}
local function v36()
	local v285 = {}
	local v286 = pairs
	local v287, v288, v289 = v286((game:GetService("Players")):GetPlayers())
	for k, v in v287, v288, v289 do
		if v ~= (game:GetService("Players")).LocalPlayer then
			table.insert(v285, v.DisplayName .. (" (@" .. (v.Name .. ")")))
		end
	end
	table.sort(v285)
	local v290 = v285
	return v290
end
local v37 = function()
		local v285 = v36()
		local v286, v287, v288 = pairs(v35)
		for k, v in v286, v287, v288 do
			pcall(function()
				v:Refresh(v285, true)
			end)
		end
	end
local v38 = MOPSI.trackConn
v38((game:GetService("Players")).PlayerAdded:Connect(v37))
local v39 = MOPSI.trackConn
v39((game:GetService("Players")).PlayerRemoving:Connect(v37))
local function v40(p1)
	local v285 = type(p1) == "string" and p1:match("@([%w_]+)") or nil
	local v286 = v285 and (game:GetService("Players")):FindFirstChild(v285) or nil
	v12(v286)
	local v287 = v286
	return v287
end
local function v41(p1)
	if not p1 then
		return
	end
	local backpack = game.Players.LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		(p1:Clone()).Parent = backpack
	end
end
local v42 = {}
local function v43(p1)
	v42 = {}
	local v285 = {}
	local v286 = pairs
	local v287 = game.ReplicatedStorage
	local v288 = Workspace
	local v289 = game.ServerStorage
	local starterGear = game.Players.LocalPlayer:WaitForChild("StarterGear")
	local v290, v291, v292 = v286({
			v287,
			v288,
			v289,
			starterGear,
			game:GetService("StarterPack"),
		})
	for k, v in v290, v291, v292 do
		pcall(function()
			local v294 = pairs
			local v295, v296, v297 = v294(v:GetDescendants())
			for k2, v298 in v295, v296, v297 do
				if ((v298:IsA("Tool") or v298:IsA("HopperBin"))) and not v42[v298.Name] then
					local v299 = not p1
					if not v299 then
						local v300 = v298.Name:lower()
						local v301 = (v298.Name:lower()).find
						v299 = v301(v300, p1:lower())
					end
					if v299 then
						v42[v298.Name] = v298
						table.insert(v285, v298.Name)
					end
				end
			end
		end)
	end
	table.sort(v285)
	local v293 = v285
	return v293
end
local function v44(p1)
	if not Settings.FrogJump then
		return
	end
	local hum = p1:FindFirstChildOfClass("Humanoid")
	local hrp = p1:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then
		return
	end
	local v285 = hum.MoveDirection
	local v286 = v285.Magnitude > .1 and v285.Unit or hrp.CFrame.LookVector
	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	local v287 = v286 * ((Settings.FrogPower or 60))
	bv.Velocity = v287 + Vector3.new(0, hum.JumpPower, 0)
	bv.Parent = hrp
	Debris:AddItem(bv, .15)
end
local function v45(p1)
	if not p1 then
		return
	end
	local hum = p1:WaitForChild("Humanoid", 10)
	if not hum then
		return
	end
	hum.StateChanged:Connect(function(p2, p3)
		if p3 == Enum.HumanoidStateType.Jumping then
			if p1 == LP.Character and MOPSI.getInvisClone() then
				return
			end
			v44(p1)
		end
	end)
end
v45(LP.Character)
local v46 = false
local v47 = false
local v48 = {}
local v49 = nil
local v50 = nil
local v51 = 0
local function v52()
	v48 = {}
	v46 = true
	v51 = tick()
	local char = MOPSI.getActiveCharacter()
	if not char then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	if v49 then
		v49:Disconnect()
	end
	v49 = (game:GetService("RunService")).Heartbeat:Connect(function()
			if not v46 then
				return
			end
			local char2 = MOPSI.getActiveCharacter()
			local v285 = char2 and char2:FindFirstChild("HumanoidRootPart")
			if v285 then
				local v286 = table.insert
				local v287 = v48
				v286(v287, { cframe = v285.CFrame, time = tick() - v51 })
			end
		end)
end
local function v53()
	v46 = false
	if v49 then
		v49:Disconnect()
		local v285 = nil
		v49 = v285
	end
end
local function v54()
	if #v48 == 0 then
		return
	end
	v47 = true
	local v285 = tick()
	local v286 = 1
	if v50 then
		v50:Disconnect()
	end
	v50 = (game:GetService("RunService")).Heartbeat:Connect(function()
			if not v47 or MOPSI.unloaded then
				return
			end
			local char = MOPSI.getActiveCharacter()
			local v287 = char and char:FindFirstChild("HumanoidRootPart")
			local v288 = char and char:FindFirstChildOfClass("Humanoid")
			if not v287 or (not v288 or v288.Health <= 0) then
				return
			end
			local v289 = tick() - v285
			while v286 < #v48 and v48[v286 + 1].time <= v289 do
				v286 = v286 + 1
			end
			pcall(function()
				v287.AssemblyLinearVelocity = Vector3.zero
				v287.AssemblyAngularVelocity = Vector3.zero
				v287.Velocity = Vector3.zero
				v287.RotVelocity = Vector3.zero
			end)
			v287.CFrame = v48[v286].cframe
			if v286 >= #v48 and v289 >= v48[#v48].time then
				if v47 then
					v286 = 1
					v285 = tick()
				elseif v50 then
					v50:Disconnect()
				end
			end
		end)
end
local function v55()
	v47 = false
	if v50 then
		v50:Disconnect()
		local v285 = nil
		v50 = v285
	end
end
local v56 = function(p1)
		local v285, v286 = pcall(function()
				local v294 = game
				local v295 = p1
				return v294:HttpGet(v295)
			end)
		local v287 = v285
		local v288 = v286
		if v287 and ((type(v288) == "string" and #v288 > 1000)) then
			local v294 = v288
			return v294
		end
		if httpRequest then
			local v294, v295 = pcall(function()
					local v298 = httpRequest
					local v299 = { Url = p1, Method = "GET" }
					return v298(v299)
				end)
			local v296 = v294
			local v297 = v295
			if v296 and ((type(v297) == "table" and ((type(v297.Body) == "string" and #v297.Body > 1000)))) then
				local v298 = v297.Body
				return v298
			end
		end
		local v289, v290 = pcall(function()
				local v294 = game
				local v295 = p1
				return v294:HttpGetAsync(v295)
			end)
		local v291 = v289
		local v292 = v290
		if v291 and ((type(v292) == "string" and #v292 > 1000)) then
			local v294 = v292
			return v294
		end
		local v293 = nil
		return v293
	end
local v57 = nil
local v58, v59, v60 = ipairs({ "https://github.com/ActualMasterOogway/Fluent-Renewed/releases/download/v1.0.8/Fluent.luau", "https://github.com/ActualMasterOogway/Fluent-Renewed/releases/latest/download/Fluent.luau" })
for k, v in v58, v59, v60 do
	v57 = v56(v)
	if v57 then
		break
	end
end
if not v57 then
	_mopsiEnv.MOPSI_LOADING = nil
	warn("[MOPSI-Hub] Не удалось загрузить библиотеку Fluent-Renewed (проверьте интернет или поддержку HttpGet/request).")
	return
end
local v61, v62 = loadstring(v57)
local v63 = v61
local v64 = v62
if not v63 then
	_mopsiEnv.MOPSI_LOADING = nil
	local v285 = warn
	v285("[MOPSI-Hub] Ошибка компиляции Fluent-Renewed: " .. tostring(v64))
	return
end
local v65, v66 = pcall(v63)
local v67 = v65
local Fluent_1 = v66
if not v67 or type(Fluent_1) ~= "table" then
	_mopsiEnv.MOPSI_LOADING = nil
	local v285 = warn
	v285("[MOPSI-Hub] Ошибка инициализации Fluent-Renewed: " .. tostring(Fluent_1))
	return
end
MOPSI._fluent = Fluent_1
MOPSI.notifyToasts = {}
MOPSI.applyNotifyScaleToObj = function(toastObj, scale)
	if not toastObj or not toastObj.Parent then
		return
	end
	local s = math.clamp(scale or ((Settings.NotifyScale or 100) / 100), .5, 1.8)
	local holder = toastObj.Parent
	if holder and holder:IsA("GuiObject") then
		holder.ClipsDescendants = false
		local layout = holder:FindFirstChildWhichIsA("UIListLayout")
		if layout then
			layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		end
	end
	local uiScale = toastObj:FindFirstChild("MOPSI_NotifyScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Name = "MOPSI_NotifyScale"
		uiScale.Parent = toastObj
	end
	uiScale.Scale = s
end
MOPSI.applyNotifyScale = function(scale)
	local s = math.clamp(scale or ((Settings.NotifyScale or 100) / 100), .5, 1.8)
	for i = #MOPSI.notifyToasts, 1, -1 do
		local obj = MOPSI.notifyToasts[i]
		if obj and obj.Parent then
			MOPSI.applyNotifyScaleToObj(obj, s)
		else
			table.remove(MOPSI.notifyToasts, i)
		end
	end
end
do
	local origNotify = Fluent_1.Notify
	if type(origNotify) == "function" then
		Fluent_1.Notify = function(self, cfg)
			local gui = Fluent_1.GUI
			local before = {}
			if gui then
				for _, d in ipairs(gui:GetDescendants()) do
					if d:IsA("Frame") then
						before[d] = true
					end
				end
			end
			local res = origNotify(self, cfg)
			task.defer(function()
				if type(res) == "table" then
					local root = res.Root or res.Instance or res.Frame or res.Holder
					if typeof(root) == "Instance" and root:IsA("GuiObject") then
						table.insert(MOPSI.notifyToasts, root)
						MOPSI.applyNotifyScaleToObj(root)
						return
					end
				end
				if gui then
					for _, d in ipairs(gui:GetDescendants()) do
						if d:IsA("Frame") and not before[d] and d.Parent and d.Parent ~= gui and d.Parent:FindFirstChildWhichIsA("UIListLayout") then
							table.insert(MOPSI.notifyToasts, d)
							MOPSI.applyNotifyScaleToObj(d)
						end
					end
				end
			end)
			return res
		end
	end
end
local function notifyError(p1, p2)
	local v285 = Fluent_1
	local v286 = Fluent_1.Notify
	local v287 = T
	local v288 = T
	v286(v285, {
		Title = T("MOPSI-Hub - Ошибка"),
		Content = v287(tostring(p1 or "")),
		SubContent = v288(tostring(p2 or "")),
		Duration = 4,
	})
end
_mopsiEnv.MOPSI_NOTIFY_ERR = notifyError
local function notifySuccess(p1, p2)
	local v285 = Fluent_1
	local v286 = Fluent_1.Notify
	local v287 = T
	local v288 = T
	v286(v285, {
		Title = T("MOPSI-Hub - Успех"),
		Content = v287(tostring(p1 or "")),
		SubContent = v288(tostring(p2 or "")),
		Duration = 4,
	})
end
local function notifySuccessTimed(p1, p2, p3)
	local v285 = Fluent_1
	local v286 = Fluent_1.Notify
	local v287 = T
	local v288 = T
	v286(v285, {
		Title = T("MOPSI-Hub - Успех"),
		Content = v287(tostring(p1 or "")),
		SubContent = v288(tostring(p2 or "")),
		Duration = p3,
	})
end;
(getgenv()).FPDH = Workspace.FallenPartsDestroyHeight
local function flingPlayer(p1, p2)
	local v285 = table.find
	if v285((getgenv()).Settings.WhiteList, p1.Name) then
		if not p2 then
			notifyError("Отказ", "Игрок в белом списке")
		end
		return
	end
	local Players2 = game:GetService("Players")
	local lp2 = Players2.LocalPlayer
	local char = lp2.Character
	local v286 = char and char:FindFirstChildOfClass("Humanoid")
	local v287 = v286 and v286.RootPart
	local char2 = p1.Character
	if not char2 then
		return
	end
	local hum = char2:FindFirstChildOfClass("Humanoid")
	local v288 = hum and hum.RootPart
	local head = char2:FindFirstChild("Head")
	local accessory = char2:FindFirstChildOfClass("Accessory")
	local v289 = accessory and accessory:FindFirstChild("Handle")
	if char and ((v286 and v287)) then
		if v287.Velocity.Magnitude < 50 then
			(getgenv()).OldPos = v287.CFrame
		end
		if hum and ((hum.Sit and not p2)) then
			local v296 = notifyError
			local v297 = "Ошибка"
			local v298 = "Цель сидит"
			return v296(v297, v298)
		end
		if head then
			Workspace.CurrentCamera.CameraSubject = head
		elseif not head and v289 then
			Workspace.CurrentCamera.CameraSubject = v289
		elseif hum and v288 then
			Workspace.CurrentCamera.CameraSubject = hum
		end
		if not char2:FindFirstChildWhichIsA("BasePart") then
			return
		end
		local v290 = function(p12, p22, p3)
				if not v287 or (not v287.Parent or (not p12 or not p12.Parent)) then
					return
				end
				local v296 = (CFrame.new(p12.Position) * p22) * p3
				v287.CFrame = v296
				if char and char.Parent then
					char:SetPrimaryPartCFrame(v296)
				end
				local v297 = Vector3.new(90000000, 900000000, 90000000)
				local v298 = Vector3.new(900000000, 900000000, 900000000)
				v287.Velocity = v297
				v287.RotVelocity = v298
				pcall(function()
					v287.AssemblyLinearVelocity = v297
					v287.AssemblyAngularVelocity = v298
				end)
			end
		local v291 = function(p22)
				local v296 = 2
				local v297 = tick()
				local v298 = 0
				repeat
					if MOPSI.unloaded or (not v287 or (not v287.Parent or (not v286 or v286.Health <= 0))) then
						break
					end
					if p22 and ((p22.Parent and ((hum and hum.Parent)))) then
						local v299 = p22.Velocity.Magnitude
						local v300 = v288 and (v288.Parent and v288) or p22
						local v301 = v300 and v300.Velocity.Magnitude or 0
						if v299 < 50 then
							v298 = v298 + 100
							local v302 = v290
							local v303 = CFrame.new(0, 1.5, 0) + (hum.MoveDirection * v299) / 1.25
							local v304 = CFrame.Angles
							v302(p22, v303, v304(math.rad(v298), 0, 0))
							task.wait()
							local v305 = v290
							local v306 = CFrame.new(0, -1.5, 0) + (hum.MoveDirection * v299) / 1.25
							local v307 = CFrame.Angles
							v305(p22, v306, v307(math.rad(v298), 0, 0))
							task.wait()
							local v308 = v290
							local v309 = CFrame.new(2.25, 1.5, -2.25) + (hum.MoveDirection * v299) / 1.25
							local v310 = CFrame.Angles
							v308(p22, v309, v310(math.rad(v298), 0, 0))
							task.wait()
							local v311 = v290
							local v312 = CFrame.new(-2.25, -1.5, 2.25) + (hum.MoveDirection * v299) / 1.25
							local v313 = CFrame.Angles
							v311(p22, v312, v313(math.rad(v298), 0, 0))
							task.wait()
							local v314 = v290
							local v315 = CFrame.new(0, 1.5, 0) + hum.MoveDirection
							local v316 = CFrame.Angles
							v314(p22, v315, v316(math.rad(v298), 0, 0))
							task.wait()
							local v317 = v290
							local v318 = CFrame.new(0, -1.5, 0) + hum.MoveDirection
							local v319 = CFrame.Angles
							v317(p22, v318, v319(math.rad(v298), 0, 0))
							task.wait()
						else
							local v302 = v290
							local v303 = CFrame.new(0, 1.5, hum.WalkSpeed)
							local v304 = CFrame.Angles
							v302(p22, v303, v304(math.rad(90), 0, 0))
							task.wait()
							local v305 = v290
							local v306 = CFrame.new(0, -1.5, -hum.WalkSpeed)
							v305(p22, v306, CFrame.Angles(0, 0, 0))
							task.wait()
							local v307 = v290
							local v308 = CFrame.new(0, 1.5, hum.WalkSpeed)
							local v309 = CFrame.Angles
							v307(p22, v308, v309(math.rad(90), 0, 0))
							task.wait()
							local v310 = v290
							local v311 = CFrame.new(0, 1.5, v301 / 1.25)
							local v312 = CFrame.Angles
							v310(p22, v311, v312(math.rad(90), 0, 0))
							task.wait()
							local v313 = v290
							local v314 = CFrame.new(0, -1.5, -v301 / 1.25)
							v313(p22, v314, CFrame.Angles(0, 0, 0))
							task.wait()
							local v315 = v290
							local v316 = CFrame.new(0, 1.5, v301 / 1.25)
							local v317 = CFrame.Angles
							v315(p22, v316, v317(math.rad(90), 0, 0))
							task.wait()
							local v318 = v290
							local v319 = CFrame.new(0, -1.5, 0)
							local v320 = CFrame.Angles
							v318(p22, v319, v320(math.rad(90), 0, 0))
							task.wait()
							local v321 = v290
							local v322 = CFrame.new(0, -1.5, 0)
							v321(p22, v322, CFrame.Angles(0, 0, 0))
							task.wait()
							local v323 = v290
							local v324 = CFrame.new(0, -1.5, 0)
							local v325 = CFrame.Angles
							v323(p22, v324, v325(math.rad(-90), 0, 0))
							task.wait()
							local v326 = v290
							local v327 = CFrame.new(0, -1.5, 0)
							v326(p22, v327, CFrame.Angles(0, 0, 0))
							task.wait()
						end
					else
						break
					end
				until MOPSI.unloaded or (not p22 or (not p22.Parent or (p22.Velocity.Magnitude > 500 or (p22.Parent ~= p1.Character or (p1.Parent ~= Players2 or (p1.Character ~= char2 or (hum.Sit or (v286.Health <= 0 or tick() > v297 + v296))))))))
			end
		MOPSI.activeFlingTarget = p1
		local v292, v293 = pcall(function()
				Workspace.FallenPartsDestroyHeight = 0 / 0
				local bv = Instance.new("BodyVelocity")
				bv.Name = "EpixVel"
				bv.Parent = v287
				bv.Velocity = Vector3.new(900000000, 900000000, 900000000)
				bv.MaxForce = Vector3.new(1 / 0, 1 / 0, 1 / 0)
				v286:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
				if v288 and head then
					if ((v288.CFrame.p - head.CFrame.p)).Magnitude > 5 then
						v291(head)
					else
						v291(v288)
					end
				elseif v288 and not head then
					v291(v288)
				elseif not v288 and head then
					v291(head)
				elseif not v288 and ((not head and ((accessory and v289)))) then
					v291(v289)
				else
					bv:Destroy()
					v286:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
					Workspace.CurrentCamera.CameraSubject = v286
					local v298 = Workspace
					v298.FallenPartsDestroyHeight = (getgenv()).FPDH
					notifyError("Ошибка", "У цели отсутствует HumanoidRootPart и Head")
					return
				end
				bv:Destroy()
				v286:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
				Workspace.CurrentCamera.CameraSubject = v286
				local v296 = tick()
				repeat
					if MOPSI.unloaded or (not v287 or (not v287.Parent or (not v286 or (v286.Health <= 0 or not (getgenv()).OldPos)))) then
						break
					end
					local v298 = (getgenv()).OldPos
					local v299 = v298 * CFrame.new(0, .5, 0)
					v287.CFrame = v299
					if char and char.Parent then
						char:SetPrimaryPartCFrame(v299)
					end
					v286:ChangeState("GettingUp")
					local v300 = ipairs
					local v301, v302, v303 = v300(char:GetChildren())
					for k, v in v301, v302, v303 do
						if v:IsA("BasePart") then
							local v304 = Vector3.zero
							v.RotVelocity = Vector3.zero
							v.Velocity = v304
							pcall(function()
								v.AssemblyLinearVelocity = Vector3.zero
								v.AssemblyAngularVelocity = Vector3.zero
							end)
						end
					end
					task.wait()
					local pos = v287.Position
				until ((pos - (getgenv()).OldPos.p)).Magnitude < 25 or tick() - v296 > 2.5
				local v297 = Workspace
				v297.FallenPartsDestroyHeight = (getgenv()).FPDH
			end)
		local v294 = v292
		local v295 = v293
		if MOPSI.activeFlingTarget == p1 then
			local v296 = nil
			MOPSI.activeFlingTarget = v296
		end
		if not v294 then
			local v296 = warn
			v296("MOPSI SkidFling error: " .. tostring(v295))
		end
	else
		local v290 = notifyError
		local v291 = "Ошибка"
		local v292 = "HumanoidRootPart не найден"
		return v290(v291, v292)
	end
end
task.spawn(function()
	if (getgenv()).Teleported then
		notifySuccess("MOPSI-Hub успешно загружен", "Нажмите Q, чтобы открыть меню. Мы свернули его, так как вы перешли с другого сервера.")
	end
end)
local v68 = {
		Fashion = 3333331310,
		["Baby Dance"] = 4265725525,
		["Cha-Cha"] = 6862001787,
		Monkey = 3333499508,
		Shuffle = 4349242221,
		["Top Rock"] = 3361276673,
		["Around Town"] = 3303391864,
		["Fancy Feet"] = 3333432454,
		["Hype Dance"] = 3695333486,
		Bodybuilder = 3333387824,
		Idol = 4101966434,
		Curtsy = 4555816777,
		Happy = 4841405708,
		["Quiet Waves"] = 7465981288,
		Sleep = 4686925579,
		["Floss Dance"] = 5917459365,
		Shy = 3337978742,
		Godlike = 3337994105,
		["Hero Landing"] = 5104344710,
		["High Wave"] = 5915690960,
		Cower = 4940563117,
		Bored = 5230599789,
		["Show Dem Wrists -KSI"] = 7198989668,
		Celebrate = 3338097973,
		Dash = 582855105,
		Beckon = 5230598276,
		Haha = 3337966527,
		["Lasso Turn - Tai Verdes"] = 7942896991,
		["Line Dance"] = 4049037604,
		Shrug = 3334392772,
		Point2 = 3344585679,
		Stadium = 3338055167,
		Confused = 4940561610,
		["Side to Side"] = 3333136415,
		["Old Town Road Dance - Lil Nas X\""] = 5937560570,
		Hello = 3344650532,
		["Dolphin Dance"] = 5918726674,
		Samba = 6869766175,
		["Break Dance"] = 5915648917,
		["Hips Poppin' - Zara Larsson"] = 6797888062,
		["Wake Up Call - KSI"] = 7199000883,
		Greatest = 3338042785,
		["On The Outside - Twenty One"] = 7422779536,
		["Boxing Punch - KSI"] = 7202863182,
		Sad = 4841407203,
		["Flowing Breeze"] = 7465946930,
		Twirl = 3334968680,
		["Jumping Wave"] = 4940564896,
		["HOLIDAY Dance - Lil Nas X (LNX)"] = 5937558680,
		["Take Me Under - Zara Larsson"] = 6797890377,
		Shuffle = 4349242221,
		Dizzy = 3361426436,
		["Dancing' Shoes - Twenty One"] = 7404878500,
		Fashionable = 3333331310,
		["Fast Hands"] = 4265701731,
		Tree = 4049551434,
		Agree = 4841397952,
		["Power Blast"] = 4841403964,
		Swoosh = 3361481910,
		["Jumping Cheer"] = 5895324424,
		Disagree = 4841401869,
		["Rodeo Dance - Lil Nas X (LNX)"] = 5918728267,
		["It Ain't My Fault - Zara Larsson"] = 6797891807,
		["Rock On"] = 5915714366,
		["Block Partier"] = 6862022283,
		["Dorky Dance"] = 4212455378,
		Zombie = 4210116953,
		["AOK - Tai Verdes"] = 7942885103,
		T = 3338010159,
		["Cobra Arms - Tai   Verdes"] = 7942890105,
		["Panini Dance - Lil Nas X (LNX)"] = 5915713518,
		Fishing = 3334832150,
		Robot = 3338025566,
		["Around Town"] = 3303391864,
		["Saturday Dance - Twenty One"] = 7422807549,
		["Top Rock"] = 3361276673,
		["Keeping Time"] = 4555808220,
		["Air Dance"] = 4555782893,
		["Fancy Feet"] = 3333432454,
		["Rock Guitar - Royal Blood"] = 6532134724,
		["Borock's Rage"] = 3236842542,
		["Ud'zal's Summoning"] = 3303161675,
		Y = 4349285876,
		["Swan Dance"] = 7465997989,
		Louder = 3338083565,
		["Up and Down - Twenty One"] = 7422797678,
		Swish = 3361481910,
		["Drummer Moves - Twenty One"] = 7422527690,
		Sneaky = 3334424322,
		["Heisman Pose"] = 3695263073,
		Jacks = 3338066331,
		["Cha-Cha 2"] = 3695322025,
		["BURBERRY LOLA ATTITUDE - NIMBUS"] = 10147821284,
		["BURBERRY LOLA  ATTITUDE - GEM"] = 10147815602,
		["BURBERRY LOLA ATTITUDE - HYDRO"] = 10147823318,
		["BURBERRY LOLA ATTITUDE - BLOOM"] = 10147817997,
		["Superhero Reveal"] = 3695373233,
		["Air Guitar"] = 3695300085,
		["Dismissive Wave"] = 3333272779,
		["Country Line  Dance - Lil Nas X"] = 5915712534,
		Salute = 3333474484,
		Applaud = 5915693819,
		["Get Out"] = 3333272779,
		["Hwaiting (화이팅)"] = 9527885267,
		["Annyeong (안녕)"] = 9527883498,
		["Bunny Hop"] = 4641985101,
		["Sandwich Dance"] = 4406555273,
		["Hyperfast  5G Dance Move"] = 9408617181,
		["Victory - 24kGoldn"] = 9178377686,
		Tantrum = 5104341999,
		["Rock Star - Royal Blood"] = 10714400171,
		["Drum Solo - Royal Blood"] = 6532839007,
		["Drum Master - Royal Blood"] = 6531483720,
		["High Hands"] = 9710985298,
		Tilt = 3334538554,
		["Gashina - SUNMI"] = 9527886709,
		["Chicken Dance"] = 4841399916,
		["You can't sit with us - Sunmi"] = 9983520970,
		["Frosty Flair - Tommy Hilfiger"] = 10214311282,
		["Floor Rock Freeze - Tommy Hilfiger"] = 10214314957,
		["Boom Boom Clap - George Ezra"] = 10370346995,
		["Cartwheel - George Ezra"] = 10370351535,
		["Chill Vibes - George Ezra"] = 10370353969,
		["Sidekicks - George Ezra"] = 10370362157,
		["The Conductor - George Ezra"] = 10370359115,
		["Super Charge"] = 10478338114,
		["Swag Walk"] = 10478341260,
		["Mean Mug - Tommy Hilfiger"] = 10214317325,
		["V Pose - Tommy Hilfiger"] = 10214319518,
		["Uprise - Tommy Hilfiger"] = 10275008655,
		["2 Baddies Dance Move - NCT 127"] = 12259828678,
		["Kick It Dance Move - NCT 127"] = 12259826609,
		["Sticker Dance Move - NCT 127"] = 12259825026,
		["Elton John - Rock Out"] = 11753474067,
		["Elton John - Heart Skip"] = 11309255148,
		["Elton John - Still Standing"] = 11444443576,
		["Elton John - Elevate"] = 11394033602,
		["Elton John - Cat Man"] = 11444441914,
		["Elton John - Piano Jump"] = 11453082181,
		["Alo Yoga Pose - Triangle"] = 12507084541,
		["Alo Yoga Pose - Warrior II"] = 12507083048,
		["Alo Yoga Pose - Lotus Position"] = 12507085924,
		["Alo Yoga Pose - Warrior II"] = 12507083048,
		["Alo Yoga Pose - Triangle"] = 12507084541,
		["TWICE-Moonlight-Sunrise"] = 12714233242,
		["TWICE-Set-Me-Free-Dance-1"] = 12714228341,
		["TWICE-Set-Me-Free-Dance-2"] = 12714231087,
		["Ay-Yo-Dance-Move-NCT-127"] = 12804157977,
		["TWICE-The-Feels"] = 12874447851,
		Zombie = 10714089137,
		["Rise-Above-The-Chainsmokers"] = 12992262118,
		["TWICE-What-Is-Love"] = 13327655243,
		["Man-City-Bicycle-Kick"] = 13421057998,
		["TWICE-Fancy"] = 13520524517,
		["TWICE Pop by Nayeon"] = 13768941455,
		["Tommy - Archer"] = 13823324057,
		["TWICE-Pop-by-Nayeon"] = 13768941455,
		["Man City Backflip"] = 13694100677,
		["Man-City-Scorpion-Kick"] = 13694096724,
		["Arm Twist"] = 10713968716,
		["Tommy - Archer"] = 13823324057,
		["YUNGBLUD – HIGH KICK"] = 14022936101,
		["TWICE Like Ooh-Ahh"] = 14123781004,
		["Baby Queen - Air Guitar & Knee Slide"] = 14352335202,
		["Baby Queen - Dramatic Bow"] = 14352337694,
		["Baby Queen - Face Frame"] = 14352340648,
		["Baby Queen - Bouncy Twirl"] = 14352343065,
		["Baby Queen - Strut"] = 14352362059,
		["BLACKPINK Pink Venom - Get em Get em Get em"] = 14548619594,
		["BLACKPINK Pink Venom - I Bring the Pain Like…"] = 14548620495,
		["BLACKPINK Pink Venom - Straight to Ya Dome"] = 14548621256,
		["TWICE LIKEY"] = 14899979575,
		["TWICE Feel Special"] = 14899980745,
		["BLACKPINK Shut Down - Part 1"] = 14901306096,
		["BLACKPINK Shut Down - Part 2"] = 14901308987,
		["Bone Chillin' Bop"] = 15122972413,
		["Paris Hilton - Sliving For The Groove"] = 15392759696,
		["Paris Hilton - Iconic IT-Grrrl"] = 15392756794,
		["Paris Hilton - Checking My Angles"] = 15392752812,
		["BLACKPINK JISOO Flower"] = 15439354020,
		["BLACKPINK JENNIE You and Me"] = 15439356296,
		["Rock n Roll"] = 15505458452,
		["Air Guitar"] = 15505454268,
		["Victory Dance"] = 15505456446,
		["Flex Walk"] = 15505459811,
		["Olivia Rodrigo Head Bop"] = 15517864808,
		["Olivia Rodrigo good 4 u"] = 15517862739,
		["Olivia Rodrigo Fall Back to Float"] = 15549124879,
		["Nicki Minaj That's That Super Bass"] = 15571446961,
		["Nicki Minaj Boom Boom Boom"] = 15571448688,
		["Nicki Minaj Anaconda"] = 15571450952,
		["Nicki Minaj Starships"] = 15571453761,
		["Yungblud Happier Jump"] = 15609995579,
		["Festive Dance"] = 15679621440,
		["BLACKPINK LISA Money"] = 15679623052,
		["BLACKPINK ROSÉ On The Ground"] = 15679624464,
		["Imagine Dragons - “Bones” Dance"] = 15689279687,
		["GloRilla - \"Tomorrow\" Dance"] = 15689278184,
		["d4vd - Backflip"] = 15693621070,
		["ericdoa - dance"] = 15698402762,
		["Cuco - Levitate"] = 15698404340,
		["Mean Girls Dance Break"] = 15963314052,
		["Paris Hilton Sanasa"] = 16126469463,
		["BLACKPINK Ice Cream"] = 16181797368,
		["BLACKPINK Kill This Love"] = 16181798319,
		["TWICE I GOT YOU part 1"] = 16215030041,
		["TWICE I GOT YOU part 2"] = 16256203246,
		["Dave's Spin Move - Glass Animals"] = 16272432203,
		["Sol de Janeiro - Samba"] = 16270690701,
		["Beauty Touchdown"] = 16302968986,
		["Skadoosh Emote - Kung Fu Panda 4"] = 16371217304,
		["Jawny - Stomp"] = 16392075853,
		["Mae Stephens - Piano Hands"] = 16553163212,
		["BLACKPINK Boombayah Emote"] = 16553164850,
		["BLACKPINK DDU-DU DDU-DU"] = 16553170471,
		["HIPMOTION - Amaarae"] = 16572740012,
		["Mae Stephens – Arm Wave"] = 16584481352,
		["Wanna play?"] = 16646423316,
		["BLACKPINK-How-You-Like-That"] = 16874470507,
		["BLACKPINK - Lovesick Girls"] = 16874472321,
		["Mini Kong"] = 17000021306,
		["HUGO Let's Drive!"] = 17360699557,
		["Wisp - air guitar"] = 17370775305,
		["Vans Ollie"] = 18305395285,
		["Sturdy Dance - Ice Spice"] = 17746180844,
		Shuffle = 17748314784,
		["Rolling Stones Guitar Strum"] = 18148804340,
		["Rock Out - Bebe Rexha"] = 18225053113,
		["SpongeBob Imaginaaation 🌈"] = 18443237526,
		["SpongeBob Dance"] = 18443245017,
		["Shrek Roar"] = 18524313628,
		["Team USA Breaking Emote"] = 18526288497,
		["NBA WNBA Fadeaway"] = 18526362841,
		["Vroom Vroom"] = 18526397037,
		["TMNT Dance"] = 18665811005,
		["Olympic Dismount"] = 18665825805,
		["BLACKPINK As If It's Your Last"] = 18855536648,
		["BLACKPINK Don't know what to do"] = 18855531354,
		["TWICE ABCD by Nayeon"] = 18933706381,
		["Charli xcx - Apple Dance"] = 18946844622,
		["The Zabb"] = 129470135909814,
		["Fashion Klossette - Runway my way"] = 80995190624232,
		["ALTÉGO - Couldn’t Care Less"] = 107875941017127,
		["Fashion Roadkill"] = 136831243854748,
		["Skibidi Toilet - Titan Speakerman Laser Spin"] = 134283166482394,
		["Chappell Roan HOT TO GO!"] = 85267023718407,
		["Secret Handshake Dance"] = 71243990877913,
		["KATSEYE - Touch"] = 135876612109535,
		["Fashion Spin"] = 131669256082047,
		["TWICE Strategy"] = 97311229290836,
		["NBA Monster Dunk"] = 1.3274883344915e+014,
		["DearALICE - Ariana"] = 1.3431842594929e+014,
		["The Weeknd Starboy Strut"] = 71105746210464,
		["The Weeknd Opening Night"] = 133110725387025,
		["Robot M3GAN"] = 125803725853577,
		["M3GAN's Dance"] = 99649534578309,
		["Rasputin – Boney M."] = 114872820353992,
		["Thanos Happy Jump - Squid Game"] = 97611664803614,
		["Young-hee Head Spin - Squid Game"] = 112011282168475,
		["TWICE Takedown"] = 140182843839424,
		["Stray Kids Walkin On Water"] = 125064469983655,
		["TWICE TAKEDOWN DANCE 2"] = 127104635954695,
	}
local v69 = {
		Emotes = { Weight = 9, Weight2 = 1 },
		Stylish = {
			Idle = 616136790,
			Idle2 = 616138447,
			Idle3 = 886888594,
			Walk = 616146177,
			Run = 616140816,
			Jump = 616139451,
			Climb = 616133594,
			Fall = 616134815,
			Swim = 616143378,
			SwimIdle = 616144772,
			Weight = 9,
			Weight2 = 1,
		},
		Zombie = {
			Idle = 616158929,
			Idle2 = 616160636,
			Idle3 = 885545458,
			Walk = 616168032,
			Run = 616163682,
			Jump = 616161997,
			Climb = 616156119,
			Fall = 616157476,
			Swim = 616165109,
			SwimIdle = 616166655,
			Weight = 9,
			Weight2 = 1,
		},
		Robot = {
			Idle = 616088211,
			Idle2 = 616089559,
			Idle3 = 885531463,
			Walk = 616095330,
			Run = 616091570,
			Jump = 616090535,
			Climb = 616086039,
			Fall = 616087089,
			Swim = 616092998,
			SwimIdle = 616094091,
			Weight = 9,
			Weight2 = 1,
		},
		Toy = {
			Idle = 782841498,
			Idle2 = 782845736,
			Idle3 = 980952228,
			Walk = 782843345,
			Run = 782842708,
			Jump = 782847020,
			Climb = 782843869,
			Fall = 782846423,
			Swim = 782844582,
			SwimIdle = 782845186,
			Weight = 9,
			Weight2 = 1,
		},
		Cartoony = {
			Idle = 742637544,
			Idle2 = 742638445,
			Idle3 = 885477856,
			Walk = 742640026,
			Run = 742638842,
			Jump = 742637942,
			Climb = 742636889,
			Fall = 742637151,
			Swim = 742639220,
			SwimIdle = 742639812,
			Weight = 9,
			Weight2 = 1,
		},
		Superhero = {
			Idle = 616111295,
			Idle2 = 616113536,
			Idle3 = 885535855,
			Walk = 616122287,
			Run = 616117076,
			Jump = 616115533,
			Climb = 616104706,
			Fall = 616108001,
			Swim = 616119360,
			SwimIdle = 616120861,
			Weight = 9,
			Weight2 = 1,
		},
		Mage = {
			Idle = 707742142,
			Idle2 = 707855907,
			Idle3 = 885508740,
			Walk = 707897309,
			Run = 707861613,
			Jump = 707853694,
			Climb = 707826056,
			Fall = 707829716,
			Swim = 707876443,
			SwimIdle = 707894699,
			Weight = 9,
			Weight2 = 1,
		},
		Levitation = {
			Idle = 616006778,
			Idle2 = 616008087,
			Idle3 = 886862142,
			Walk = 616013216,
			Run = 616010382,
			Jump = 616008936,
			Climb = 616003713,
			Fall = 616005863,
			Swim = 616011509,
			SwimIdle = 616012453,
			Weight = 9,
			Weight2 = 1,
		},
		Vampire = {
			Idle = 1083445855,
			Idle2 = 1083450166,
			Idle3 = 1088037547,
			Walk = 1083473930,
			Run = 1083462077,
			Jump = 1083455352,
			Climb = 1083439238,
			Fall = 1083443587,
			Swim = 1083464683,
			SwimIdle = 1083467779,
			Weight = 9,
			Weight2 = 1,
		},
		Elder = {
			Idle = 845397899,
			Idle2 = 845400520,
			Idle3 = 901160519,
			Walk = 845403856,
			Run = 845386501,
			Jump = 845398858,
			Climb = 845392038,
			Fall = 845396048,
			Swim = 845401742,
			SwimIdle = 845403127,
			Weight = 9,
			Weight2 = 1,
		},
		Werewolf = {
			Idle = 1083195517,
			Idle2 = 1083214717,
			Idle3 = 1099492820,
			Walk = 1083178339,
			Run = 1083216690,
			Jump = 1083218792,
			Climb = 1083182000,
			Fall = 1083189019,
			Swim = 1083222527,
			SwimIdle = 1083225406,
			Weight = 9,
			Weight2 = 1,
		},
		Knight = {
			Idle = 657595757,
			Idle2 = 657568135,
			Idle3 = 885499184,
			Walk = 657552124,
			Run = 657564596,
			Jump = 658409194,
			Climb = 658360781,
			Fall = 657600338,
			Swim = 657560551,
			SwimIdle = 657557095,
			Weight = 9,
			Weight2 = 1,
		},
		Bold = {
			Idle = 16738333868,
			Idle2 = 16738334710,
			Idle3 = 16738335517,
			Walk = 16738340646,
			Run = 16738337225,
			Jump = 16738336650,
			Climb = 16738332169,
			Fall = 16738333171,
			Swim = 16738339158,
			SwimIdle = 16738339817,
			Weight = 9,
			Weight2 = 1,
		},
		Astronaut = {
			Idle = 891621366,
			Idle2 = 891633237,
			Idle3 = 1047759695,
			Walk = 891667138,
			Run = 891636393,
			Jump = 891627522,
			Climb = 891609353,
			Fall = 891617961,
			Swim = 891639666,
			SwimIdle = 891663592,
			Weight = 9,
			Weight2 = 1,
		},
		Bubbly = {
			Idle = 910004836,
			Idle2 = 910009958,
			Idle3 = 1018536639,
			Walk = 910034870,
			Run = 910025107,
			Jump = 910016857,
			Climb = 909997997,
			Fall = 910001910,
			Swim = 910028158,
			SwimIdle = 910030921,
			Weight = 9,
			Weight2 = 1,
		},
		Pirate = {
			Idle = 750781874,
			Idle2 = 750782770,
			Idle3 = 885515365,
			Walk = 750785693,
			Run = 750783738,
			Jump = 750782230,
			Climb = 750779899,
			Fall = 750780242,
			Swim = 750784579,
			SwimIdle = 750785176,
			Weight = 9,
			Weight2 = 1,
		},
		Rthro = {
			Idle = 2510196951,
			Idle2 = 2510197257,
			Idle3 = 3711062489,
			Walk = 2510202577,
			Run = 2510198475,
			Jump = 2510197830,
			Climb = 2510192778,
			Fall = 2510195892,
			Swim = 2510199791,
			SwimIdle = 2510201162,
			Weight = 9,
			Weight2 = 1,
		},
		Ninja = {
			Idle = 656117400,
			Idle2 = 656118341,
			Idle3 = 886742569,
			Walk = 656121766,
			Run = 656118852,
			Jump = 656117878,
			Climb = 656114359,
			Fall = 656115606,
			Swim = 656119721,
			SwimIdle = 656121397,
			Weight = 9,
			Weight2 = 1,
		},
		Oldschool = {
			Idle = 5319828216,
			Idle2 = 5319831086,
			Idle3 = 5392107832,
			Walk = 5319847204,
			Run = 5319844329,
			Jump = 5319841935,
			Climb = 5319816685,
			Fall = 5319839762,
			Swim = 5319850266,
			SwimIdle = 5319852613,
			Weight = 9,
			Weight2 = 1,
		},
		Realistic = {
			Idle = 17172918855,
			Idle2 = 17173014241,
			Idle3 = 17173014241,
			Walk = 11600249883,
			Run = 11600211410,
			Jump = 11600210487,
			Climb = 11600205519,
			Fall = 11600206437,
			Swim = 11600212676,
			SwimIdle = 11600213505,
			Weight = 9,
			Weight2 = 1,
		},
		["No Boundaries"] = {
			Idle = 18747067405,
			Idle2 = 18747063918,
			Idle3 = 18747063918,
			Walk = 18747074203,
			Run = 18747070484,
			Jump = 18747069148,
			Climb = 18747060903,
			Fall = 18747062535,
			Swim = 18747073181,
			SwimIdle = 18747071682,
			Weight = 9,
			Weight2 = 1,
		},
		["NFL Animation"] = {
			Idle = 92080889861410,
			Idle2 = 74451233229259,
			Idle3 = 80884010501210,
			Walk = 110358958299415,
			Run = 117333533048078,
			Jump = 119846112151352,
			Climb = 134630013742019,
			Fall = 129773241321032,
			Swim = 132697394189921,
			SwimIdle = 79090109939093,
			Weight = 9,
			Weight2 = 1,
		},
		["Adidas Aura"] = {
			Idle = 110211186840347,
			Idle2 = 114191137265065,
			Idle3 = 99129837931148,
			Walk = 83842218823011,
			Run = 118320322718866,
			Jump = 109996626521204,
			Climb = 97824616490448,
			Fall = 95603166884636,
			Swim = 134530128383903,
			SwimIdle = 94922130551805,
			Weight = 9,
			Weight2 = 1,
		},
		["Adidas Sports"] = {
			Idle = 18537376492,
			Idle2 = 18537371272,
			Idle3 = 18537374150,
			Walk = 18537392113,
			Run = 18537384940,
			Jump = 18537380791,
			Climb = 18537363391,
			Fall = 18537367238,
			Swim = 18537389531,
			SwimIdle = 18537387180,
			Weight = 9,
			Weight2 = 1,
		},
		["Adidas Community "] = {
			Idle = 122257458498464,
			Idle2 = 102357151005774,
			Idle3 = 89262795687364,
			Walk = 122150855457006,
			Run = 82598234841035,
			Jump = 75290611992385,
			Climb = 88763136693023,
			Fall = 98600215928904,
			Swim = 133308483266208,
			SwimIdle = 1.0934652032416e+014,
			Weight = 9,
			Weight2 = 1,
		},
		["Wickled Popular"] = {
			Idle = 118832222982049,
			Idle2 = 76049494037641,
			Idle3 = 1.3825520017608e+014,
			Walk = 92072849924640,
			Run = 72301599441680,
			Jump = 104325245285198,
			Climb = 131326830509784,
			Fall = 121152442762481,
			Swim = 99384245425157,
			SwimIdle = 113199415118199,
			Weight = 9,
			Weight2 = 1,
		},
		["Catwalk Glam"] = {
			Idle = 133806214992291,
			Idle2 = 94970088341563,
			Idle3 = 87105332133518,
			Walk = 109168724482748,
			Run = 81024476153754,
			Jump = 116936326516985,
			Climb = 119377220967554,
			Fall = 92294537340807,
			Swim = 134591743181628,
			SwimIdle = 98854111361360,
			Weight = 9,
			Weight2 = 1,
		},
		Princess = {
			Idle = 941003647,
			Idle2 = 941013098,
			Idle3 = 1159195712,
			Walk = 941028902,
			Run = 941015281,
			Jump = 941008832,
			Climb = 940996062,
			Fall = 941000007,
			Swim = 941018893,
			SwimIdle = 941025398,
			Weight = 9,
			Weight2 = 1,
		},
		Confident = {
			Idle = 1069977950,
			Idle2 = 1069987858,
			Idle3 = 1116160740,
			Walk = 1070017263,
			Run = 1070001516,
			Jump = 1069984524,
			Climb = 1069946257,
			Fall = 1069973677,
			Swim = 1070009914,
			SwimIdle = 1070012133,
			Weight = 9,
			Weight2 = 1,
		},
		Popstar = {
			Idle = 1212900985,
			Idle2 = 1150842221,
			Idle3 = 1239733474,
			Walk = 1212980338,
			Run = 1212980348,
			Jump = 1212954642,
			Climb = 1213044953,
			Fall = 1212900995,
			Swim = 1212852603,
			SwimIdle = 1070012133,
			Weight = 9,
			Weight2 = 1,
		},
		Patrol = {
			Idle = 1149612882,
			Idle2 = 1150842221,
			Idle3 = 1159573567,
			Walk = 1151231493,
			Run = 1150967949,
			Jump = 1150944216,
			Climb = 1148811837,
			Fall = 1148863382,
			Swim = 1151204998,
			SwimIdle = 1151221899,
			Weight = 9,
			Weight2 = 1,
		},
		Sneaky = {
			Idle = 1132473842,
			Idle2 = 1132477671,
			Idle3 = "None",
			Walk = 1132510133,
			Run = 1132494274,
			Jump = 1132489853,
			Climb = 1132461372,
			Fall = 1132469004,
			Swim = 1132500520,
			SwimIdle = 1132506407,
			Weight = 9,
			Weight2 = 1,
		},
		Cowboy = {
			Idle = 1014390418,
			Idle2 = 1014398616,
			Idle3 = 1159487651,
			Walk = 1014421541,
			Run = 1014401683,
			Jump = 1014394726,
			Climb = 1014380606,
			Fall = 1014384571,
			Swim = 1014406523,
			SwimIdle = 1014411816,
			Weight = 9,
			Weight2 = 1,
		},
		Ghost = {
			Idle = 616006778,
			Idle2 = 616008087,
			Idle3 = 616008087,
			Walk = 616013216,
			Run = 616013216,
			Jump = 616008936,
			Climb = 0,
			Fall = 616005863,
			Swim = 616011509,
			SwimIdle = 616012453,
			Weight = 9,
			Weight2 = 1,
		},
		["Ghost 2"] = {
			Idle = 1151221899,
			Idle2 = 1151221899,
			Idle3 = "None",
			Walk = 1151221899,
			Run = 1151221899,
			Jump = 1151221899,
			Climb = 0,
			Fall = 1151221899,
			Swim = 16738339158,
			SwimIdle = 1151221899,
			Weight = 9,
			Weight2 = 1,
		},
		["Mr. Toilet"] = {
			Idle = 4417977954,
			Idle2 = 4417978624,
			Idle3 = 4441285342,
			Walk = 2510202577,
			Run = 4417979645,
			Jump = 2510197830,
			Climb = 2510192778,
			Fall = 2510195892,
			Swim = 2510199791,
			SwimIdle = 2510201162,
			Weight = 9,
			Weight2 = 1,
		},
		Udzal = {
			Idle = 3303162274,
			Idle2 = 3303162549,
			Idle3 = 3710161342,
			Walk = 3303162967,
			Run = 3236836670,
			Jump = 2510197830,
			Climb = 2510192778,
			Fall = 2510195892,
			Swim = 2510199791,
			SwimIdle = 2510201162,
			Weight = 9,
			Weight2 = 1,
		},
		["Oinan Thickhoof"] = {
			Idle = 657595757,
			Idle2 = 657568135,
			Idle3 = 885499184,
			Walk = 2510202577,
			Run = 3236836670,
			Jump = 2510197830,
			Climb = 2510192778,
			Fall = 2510195892,
			Swim = 2510199791,
			SwimIdle = 2510201162,
			Weight = 9,
			Weight2 = 1,
		},
		Borock = {
			Idle = 3293641938,
			Idle2 = 3293642554,
			Idle3 = 3710131919,
			Walk = 2510202577,
			Run = 3236836670,
			Jump = 2510197830,
			Climb = 2510192778,
			Fall = 2510195892,
			Swim = 2510199791,
			SwimIdle = 2510201162,
			Weight = 9,
			Weight2 = 1,
		},
		["Blocky Mech"] = {
			Idle = 4417977954,
			Idle2 = 4417978624,
			Idle3 = 4441285342,
			Walk = 2510202577,
			Run = 4417979645,
			Jump = 2510197830,
			Climb = 2510192778,
			Fall = 2510195892,
			Swim = 2510199791,
			SwimIdle = 2510201162,
			Weight = 9,
			Weight2 = 1,
		},
		["Stylized Female"] = {
			Idle = 4708191566,
			Idle2 = 4708192150,
			Idle3 = 121221,
			Walk = 4708193840,
			Run = 4708192705,
			Jump = 4708188025,
			Climb = 4708184253,
			Fall = 4708186162,
			Swim = 4708189360,
			SwimIdle = 4708190607,
			Weight = 9,
			Weight2 = 1,
		},
		R15 = {
			Idle = 4211217646,
			Idle2 = 4211218409,
			Idle3 = "None",
			Walk = 4211223236,
			Run = 4211220381,
			Jump = 4211219390,
			Climb = 4211214992,
			Fall = 4211216152,
			Swim = 4211221314,
			SwimIdle = 4374694239,
			Weight = 9,
			Weight2 = 1,
		},
		Mocap = {
			Idle = 913367814,
			Idle2 = 913373430,
			Idle3 = "None",
			Walk = 913402848,
			Run = 913376220,
			Jump = 913370268,
			Climb = 913362637,
			Fall = 913365531,
			Swim = 913384386,
			SwimIdle = 913389285,
			Weight = 9,
			Weight2 = 1,
		},
		["Wicked \"Dancing Through Life\""] = {
			Idle = 92849173543269,
			Idle2 = 132238900951109,
			Idle3 = 87867222929430,
			Walk = 73718308412641,
			Run = 135515454877967,
			Jump = 78508480717326,
			Climb = 129447497744818,
			Fall = 78147885297412,
			Swim = 110657013921774,
			SwimIdle = 129183123083281,
			Weight = 9,
			Weight2 = 1,
		},
		Unboxed = {
			Idle = 98281136301627,
			Idle2 = 138183121662404,
			Idle3 = 133117300343405,
			Walk = 90478085024465,
			Run = 134824450619865,
			Jump = 121454505477205,
			Climb = 121145883950231,
			Fall = 94788218468396,
			Swim = 105962919001086,
			SwimIdle = 129126268464847,
			Weight = 9,
			Weight2 = 1,
		},
	}
local v70 = {}
local v71, v72, v73 = pairs(v69)
for k, v in v71, v72, v73 do
	if k ~= "Weight" and ((k ~= "Weight2" and ((k ~= "Custom" and k ~= "Emotes")))) then
		table.insert(v70, k)
		v4 = v4 + 1
	end
end
local v74 = {}
local v75, v76, v77 = pairs(v68)
for k, v in v75, v76, v77 do
	table.insert(v74, k)
	v3 = v3 + 1
end
task.spawn(function()
	notifySuccessTimed("MOPSI-Hub", "Загружено " .. (v4  .. (" анимаций и " .. (v3  .. " эмоций!"))), 9)
end)
table.sort(v70, function(p1, p2)
	local v285 = p1:lower()
	local v286 = v285 < p2:lower()
	return v286
end)
local function v78()
	if not (getgenv()).AlreadyLoaded then
		return
	end
	repeat
		wait()
	until (game:GetService("Players")).LocalPlayer.Character and (((game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate") and (((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and (game:GetService("Players")).LocalPlayer.Character.Humanoid:FindFirstChild("Animator")))))
	local animator = ((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")):FindFirstChildOfClass("Animator")
	local v285 = ipairs
	local v286, v287, v288 = v285(animator:GetPlayingAnimationTracks())
	for k, v in v286, v287, v288 do
		v:Stop()
	end
end
local function v79()
	if not (getgenv()).AlreadyLoaded then
		return
	end
	repeat
		task.wait()
	until (game:GetService("Players")).LocalPlayer.Character and (((game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate") and (((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and ((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")):FindFirstChild("Animator")))));
	((game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate")).Disabled = true
	local v285 = ipairs
	local v286, v287, v288 = v285(((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")):GetPlayingAnimationTracks())
	for k, v in v286, v287, v288 do
		v:Stop()
	end;
	((game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate")).Disabled = false
	local hum = (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local v289 = hum.WalkSpeed
	hum.WalkSpeed = 0
	task.wait()
	hum.WalkSpeed = v289
	local v290 = ipairs
	local v291, v292, v293 = v290(hum:GetPlayingAnimationTracks())
	for k, v in v291, v292, v293 do
		v:AdjustSpeed(Settings.AnimationSpeed)
	end
end
local function v80(p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12)
	repeat
		wait()
	until (game:GetService("Players")).LocalPlayer.Character and (game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate")
	local animate = (game:GetService("Players")).LocalPlayer.Character.Animate
	if animate:FindFirstChild("idle") then
		animate.idle.Animation1.AnimationId = ASSET_PREFIX .. p1
		local v285 = animate.idle.Animation1.Weight
		v285.Value = tostring(p11)
		local v286 = animate.idle.Animation2.Weight
		v286.Value = tostring(p12)
		animate.idle.Animation2.AnimationId = ASSET_PREFIX .. p2
	end
	if p3 and animate:FindFirstChild("pose") then
		(animate.pose:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p3
	end;
	(animate.walk:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p4;
	(animate.run:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p5;
	(animate.jump:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p6;
	(animate.climb:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p7;
	(animate.fall:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p8
	if animate:FindFirstChild("swim") then
		(animate.swim:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p9;
		(animate.swimidle:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p10
	end
end
local function v81(p1, p2)
	repeat
		wait()
	until (game:GetService("Players")).LocalPlayer.Character and (game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate")
	local animate = (game:GetService("Players")).LocalPlayer.Character.Animate
	if p1:match("idle") then
		if animate:FindFirstChild("pose") then
			(animate.pose:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p2
		end
	end
	if p1 == "idle1" then
		animate.idle.Animation1.AnimationId = ASSET_PREFIX .. p2
	elseif p1 == "idle2" then
		animate.idle.Animation2.AnimationId = ASSET_PREFIX .. p2
	elseif p1:match("dance") then
		local v285 = pairs
		local v286, v287, v288 = v285(animate[p1]:GetChildren())
		for k, v in v286, v287, v288 do
			if v:IsA("Animation") then
				v.AnimationId = ASSET_PREFIX .. p2
			end
		end
	else
		local v285 = nil
		local v286 = pairs
		local v287, v288, v289 = v286(animate:GetChildren())
		for k, v in v287, v288, v289 do
			if v.Name == p1 then
				v285 = v
				break
			end
		end
		if v285 then
			(v285:FindFirstChildOfClass("Animation")).AnimationId = ASSET_PREFIX .. p2
		end
	end
	v79()
end
local function v82(p1)
	local anim = Instance.new("Animation")
	anim.AnimationId = "rbxassetid://" .. p1
	local v285 = _G
	v285.LoadAnim = ((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")):LoadAnimation(anim)
	_G.LoadAnim.Priority = Enum.AnimationPriority.Idle
	if not Settings.PlayAlways then
		_G.LoadAnim:Stop()
	end
	if Settings.Reversed then
		_G.LoadAnim:Play(0)
		_G.LoadAnim:AdjustSpeed(Settings.ReverseSpeed)
	else
		_G.LoadAnim:Play(0)
		_G.LoadAnim:AdjustSpeed(Settings.EmoteSpeed)
	end
	if Settings.Looped then
		_G.LoadAnim.Looped = Settings.Looped
	end
	if Settings.Time then
		_G.LoadAnim.TimePosition = _G.LoadAnim.TimePosition - Settings.TimePosition
	end
	if not (game:GetService("Players")).LocalPlayer.Character.Animate.Disabled then
		(game:GetService("Players")).LocalPlayer.Character.Animate.Disabled = true
	end
end
local function v83()
	local v285 = (game:GetService("Players")).LocalPlayer.Character and (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if v285 and v285.RigType == Enum.HumanoidRigType.R15 then
		local v286 = "R15"
		return v286
	else
		local v286 = "R6"
		return v286
	end
end
local function v84(p1)
	v82(v68[p1])
end
local v85 = function(p1)
		local v285, v286, v287 = pairs(v69)
		for k, v in v285, v286, v287 do
			lower_string = string.lower(k)
			lower_emote = string.lower(p1)
			if string.find(k, p1) or string.find(lower_string, lower_emote) then
				local v288 = k
				return v288
			end
		end
	end
local function v86(p1)
	local v285, v286, v287 = pairs(v68)
	for k, v in v285, v286, v287 do
		upper_string = string.upper(k)
		upper_emote = string.upper(p1)
		if upper_string == upper_emote then
			local v291 = k
			return v291
		end
	end
	local v288, v289, v290 = pairs(v68)
	for k, v in v288, v289, v290 do
		lower_string = string.lower(k)
		lower_emote = string.lower(p1)
		if string.find(k, p1) or string.find(lower_string, lower_emote) then
			local v291 = k
			return v291
		end
	end
end
local function v87()
	local v285 = nil
	local v286 = 0
	local v287, v288, v289 = pairs(v68)
	for k in v287, v288, v289 do
		v286 = v286 + 1
	end
	local v290 = math.random(1, v286)
	v286 = 0
	local v291, v292, v293 = pairs(v68)
	for k, v in v291, v292, v293 do
		v286 = v286 + 1
		if v286 == v290 then
			v285 = k
			break
		end
	end
	local v294 = v285
	local v295 = v68[v285]
	return v294, v295
end
if Settings.SelectedAnimation and Settings.SelectedAnimation ~= "" then
	repeat
		wait()
	until (game:GetService("Players")).LocalPlayer.Character and (game:GetService("Players")).LocalPlayer.Character:FindFirstChild("Animate")
	if Settings.SelectedAnimation == "Custom" and v83() == "R15" then
		v78()
		local v285 = Settings.Custom.Idle or getOriginalAnimationId(1)
		local v286 = Settings.Custom.Idle2 or getOriginalAnimationId(2)
		local v287 = Settings.Custom.Idle3 or getOriginalAnimationId(3)
		local v288 = Settings.Custom.Walk or getOriginalAnimationId(4)
		local v289 = Settings.Custom.Run or getOriginalAnimationId(5)
		local v290 = Settings.Custom.Jump or getOriginalAnimationId(6)
		local v291 = Settings.Custom.Climb or getOriginalAnimationId(7)
		local v292 = Settings.Custom.Fall or getOriginalAnimationId(8)
		local v293 = Settings.Custom.Swim or getOriginalAnimationId(9)
		v80(v285, v286, v287, v288, v289, v290, v291, v292, v293, Settings.Custom.SwimIdle or getOriginalAnimationId(10), Settings.Custom.Weight, Settings.Custom.Weight2)
		if Settings.Custom.Wave then
			v81("wave", Settings.Custom.Wave)
		end
		if Settings.Custom.Laugh then
			v81("laugh", Settings.Custom.Laugh)
		end
		if Settings.Custom.Cheer then
			v81("cheer", Settings.Custom.Cheer)
		end
		if Settings.Custom.Point then
			v81("point", Settings.Custom.Point)
		end
		if Settings.Custom.Sit then
			v81("sit", Settings.Custom.Sit)
		end
		if Settings.Custom.Dance then
			v81("dance", Settings.Custom.Dance)
		end
		if Settings.Custom.Dance2 then
			v81("dance2", Settings.Custom.Dance2)
		end
		if Settings.Custom.Dance3 then
			v81("dance3", Settings.Custom.Dance3)
		end
	elseif v83() == "R15" then
		v78()
		v80(v69[Settings.SelectedAnimation].Idle, v69[Settings.SelectedAnimation].Idle2, v69[Settings.SelectedAnimation].Idle3, v69[Settings.SelectedAnimation].Walk, v69[Settings.SelectedAnimation].Run, v69[Settings.SelectedAnimation].Jump, v69[Settings.SelectedAnimation].Climb, v69[Settings.SelectedAnimation].Fall, v69[Settings.SelectedAnimation].Swim, v69[Settings.SelectedAnimation].SwimIdle, v69[Settings.SelectedAnimation].Weight, v69[Settings.SelectedAnimation].Weight2)
		if Settings.Custom.Wave then
			v81("wave", Settings.Custom.Wave)
		end
		if Settings.Custom.Laugh then
			v81("laugh", Settings.Custom.Laugh)
		end
		if Settings.Custom.Cheer then
			v81("cheer", Settings.Custom.Cheer)
		end
		if Settings.Custom.Point then
			v81("point", Settings.Custom.Point)
		end
		if Settings.Custom.Sit then
			v81("sit", Settings.Custom.Sit)
		end
		if Settings.Custom.Dance then
			v81("dance", Settings.Custom.Dance)
		end
		if Settings.Custom.Dance2 then
			v81("dance2", Settings.Custom.Dance2)
		end
		if Settings.Custom.Dance3 then
			v81("dance3", Settings.Custom.Dance3)
		end
		v79()
		local v285 = (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") or (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("AnimationController")
		local v286 = v285:GetPlayingAnimationTracks()
		local v287, v288, v289 = pairs(v286)
		for k, v in v287, v288, v289 do
			v:AdjustSpeed(Settings.AnimationSpeed)
		end
	end
end
game.TextChatService.OnIncomingMessage = function(p1)
		local v285 = tostring(p1.TextSource)
		local v286 = tostring(p1.Text)
		if v285 == game.Players.LocalPlayer.Name and ((Settings.Chat and v286:match(Settings.EmotePrefix))) or v285 == game.Players.LocalPlayer.Name and ((Settings.Animate and v286:match(Settings.AnimationPrefix))) then
			p1.Status = Enum.TextChatMessageStatus.InvalidTextChannelPermissions
		end
	end
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
repeat
	task.wait()
until Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize.X > 10
local cam = Workspace.CurrentCamera
local v88 = cam.ViewportSize
local v89 = (GuiService:GetGuiInset()).Y
local v90 = math.max(240, v88.Y - v89)
local v91 = UserInputService.TouchEnabled or (v88.X < 900 or v88.Y < 560)
local v92 = v91
if v92 then
	local v285 = math.clamp
	v92 = v285(math.floor(v88.X * .88), 340, 640)
end
local v93 = v92 or 640
local v94 = v91
if v94 then
	local v285 = math.clamp
	v94 = v285(math.floor(v90 * .8), 230, 410)
end
local v95 = v94 or 470
local v96 = v91
if v96 then
	local v285 = math.clamp
	v96 = v285(math.floor(v93 * .27), 110, 145)
end
local v97 = v96 or 155
local v98 = v93 < 520 and 115 or 150
if Fluent_1.GUI then
	Fluent_1.GUI.IgnoreGuiInset = true
end
local v99 = Settings.Theme and (table.find(Fluent_1.Themes, Settings.Theme) and Settings.Theme) or "Darker"
local v100 = nil
local v101 = nil
local v102 = false
local v103 = {}
local v104 = false
local function v105(p1)
	if httpRequest then
		local v294, v295 = pcall(function()
				local v298 = httpRequest
				local v299 = { Url = p1, Method = "GET" }
				return v298(v299)
			end)
		local v296 = v294
		local v297 = v295
		if v296 and ((type(v297) == "table" and ((type(v297.Body) == "string" and ((#v297.Body > 50000 and v297.Body:sub(1, 2) == "\255\216")))))) then
			local v298 = v297.Body
			return v298
		end
	end
	local v285, v286 = pcall(function()
			local v294 = game
			local v295 = p1
			return v294:HttpGet(v295)
		end)
	local v287 = v285
	local v288 = v286
	if v287 and ((type(v288) == "string" and ((#v288 > 50000 and v288:sub(1, 2) == "\255\216")))) then
		local v294 = v288
		return v294
	end
	local v289, v290 = pcall(function()
			local v294 = game
			local v295 = p1
			return v294:HttpGetAsync(v295)
		end)
	local v291 = v289
	local v292 = v290
	if v291 and ((type(v292) == "string" and ((#v292 > 50000 and v292:sub(1, 2) == "\255\216")))) then
		local v294 = v292
		return v294
	end
	local v293 = nil
	return v293
end
local function v106()
	if v104 then
		return
	end
	v104 = true
	local v285 = getcustomasset or getsynasset
	if not v285 or not writefile then
		warn("[MOPSI-Hub] Исполнитель не поддерживает getcustomasset/writefile для локальных картинок.")
		return
	end
	task.spawn(function()
		local v286 = "https://raw.githubusercontent.com/mopsibog/MOPSI-Hub/main/mops.jpg"
		local v287 = { "MOPSI-Hub/mops.jpg", "mops.jpg" }
		if isfolder and ((makefolder and not isfolder("MOPSI-Hub"))) then
			pcall(makefolder, "MOPSI-Hub")
		end
		local v288 = nil
		local v289 = nil
		local v290, v291, v292 = ipairs(v287)
		for k, v in v290, v291, v292 do
			if isfile and ((isfile(v) and readfile)) then
				local v297, v298 = pcall(readfile, v)
				local v299 = v297
				local v300 = v298
				if v299 and ((type(v300) == "string" and ((#v300 > 50000 and v300:sub(1, 2) == "\255\216")))) then
					v289 = v
					break
				end
			end
		end
		if not v289 then
			v288 = v105(v286)
			if not v288 then
				warn("[MOPSI-Hub] Не удалось скачать mops.jpg (проверьте request/HttpGet).")
				return
			end
			local v297, v298, v299 = ipairs(v287)
			for k, v in v297, v298, v299 do
				if pcall(writefile, v, v288) then
					v289 = v
					break
				end
			end
		end
		if not v289 then
			warn("[MOPSI-Hub] Не удалось сохранить mops.jpg на диск.")
			return
		end
		local v293, v294 = pcall(v285, v289)
		local v295 = v293
		local v296 = v294
		if ((not v295 or (type(v296) ~= "string" or v296 == ""))) and v289 ~= "mops.jpg" then
			if not v288 and readfile then
				local v297, v298 = pcall(readfile, v289)
				local v299 = v297
				local v300 = v298
				if v299 then
					v288 = v300
				end
			end
			if v288 and pcall(writefile, "mops.jpg", v288) then
				local v297, v298 = pcall(v285, "mops.jpg")
				v296 = v298
				v295 = v297
			end
		end
		if v295 and ((type(v296) == "string" and v296 ~= "")) then
			v101 = v296
			v102 = true
			local v297, v298, v299 = ipairs(v103)
			for k, v in v297, v298, v299 do
				pcall(v, v296)
			end
			v103 = {}
		else
			local v297 = warn
			v297("[MOPSI-Hub] getcustomasset не загрузил mops.jpg: " .. tostring(v296))
		end
	end)
end
v100 = function()
		local v285 = v102 and v101 or nil
		return v285
	end
local v107 = function(p1)
		if type(p1) ~= "function" then
			return
		end
		if v102 and v101 then
			task.spawn(p1, v101)
		else
			table.insert(v103, p1)
			v106()
		end
	end
local v108 = Fluent_1
local v109 = Fluent_1.CreateWindow
local v110 = Vector2.new
local v111 = math.min(320, v93)
local Window = v109(v108, {
		Title = "MOPSI-Hub v8-biturbo",
		SubTitle = "by @FAUSTssg",
		TabWidth = v97,
		Size = UDim2.fromOffset(v93, v95),
		Resize = false,
		MinSize = v110(v111, math.min(220, v95)),
		Acrylic = false,
		Theme = v99,
		MinimizeKey = Enum.KeyCode.F15,
		Mobile = { GetIcon = function(p1)
				local v285 = v100()
				if v285 then
					local v288 = { Image = v285, ImageRectOffset = Vector2.zero, ImageRectSize = Vector2.zero }
					return v288
				end
				local v286 = Fluent_1.Utilities
				local v287 = p1 and "phosphor-eye" or "phosphor-eye-slash"
				return v286:GetIcon(v287)
			end, Size = UDim2.fromOffset(48, 48) },
	})
MOPSI._window = Window
local v112 = math.max
local v113 = v112(8, math.floor(((v88.X - v93)) / 2))
local v114 = math.max(v89 + 6, (v88.Y - v95) - 12)
local v115 = math.clamp
local v116 = math.floor(((v88.Y - v95)) / 2)
local v117 = v115(v116 - ((v91 and 24 or 14)), v89 + 6, v114)
local v118 = Window
v118.Position = UDim2.fromOffset(v113, v117)
if Window.Root then
	local v285 = Window.Root
	v285.Position = UDim2.fromOffset(v113, v117)
	Window.Root.Visible = true
end
task.defer(function()
	if Window.Root then
		local v285 = Window.Root
		v285.Position = UDim2.fromOffset(v113, v117)
	end
end)
Window.Minimized = false
Fluent_1:ToggleTransparency(Settings.UITransparency == true)
if Window.HideButton then
	local v285 = Window.HideButton
	if v91 then
		v285.Visible = true
	end
	local v286 = v285
	v286.Size = UDim2.fromOffset(48, 48)
	local v287 = v285
	v287.Position = UDim2.new(1, -64, .16, 0)
	local v288 = v285
	v288.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	v285.BackgroundTransparency = .15
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = v285
	local stroke = Instance.new("UIStroke")
	local v289 = stroke
	v289.Color = Color3.fromRGB(85, 85, 85)
	stroke.Thickness = 1.5
	stroke.Parent = v285
	local img = Instance.new("ImageLabel")
	img.Name = "MOPSI_HidePhoto"
	local v290 = img
	v290.Size = UDim2.fromScale(1, 1)
	local v291 = img
	v291.Position = UDim2.fromScale(0, 0)
	img.BackgroundTransparency = 1
	img.ScaleType = Enum.ScaleType.Crop
	img.Visible = false
	img.ZIndex = v285.ZIndex + 4
	img.Parent = v285
	local corner2 = Instance.new("UICorner")
	corner2.CornerRadius = UDim.new(0, 12)
	corner2.Parent = img
	local v292 = nil
	local v293 = false
	local function v294()
		if v293 or (not v285 or not v285.Parent) then
			return
		end
		v293 = true
		if v292 then
			v285.Image = v292
			v285.ImageRectOffset = Vector2.zero
			v285.ImageRectSize = Vector2.zero
			v285.ImageTransparency = 1
			img.Image = v292
			img.ImageTransparency = Window.Minimized and 0 or .12
			img.Visible = true
			stroke.Color = Window.Minimized and Color3.fromRGB(220, 220, 220) or Color3.fromRGB(85, 85, 85)
		else
			img.Visible = false
			local v295 = Fluent_1.Utilities:GetIcon(Window.Minimized and "phosphor-eye" or "phosphor-eye-slash")
			if v295 then
				v285.Image = v295.Image
				v285.ImageRectOffset = v295.ImageRectOffset
				v285.ImageRectSize = v295.ImageRectSize
				v285.ImageTransparency = 0
			end
		end
		v293 = false
	end
	v107(function(p1)
		v292 = p1
		v294()
	end);
	(v285:GetPropertyChangedSignal("Image")):Connect(function()
		if v292 and not v293 then
			v294()
		end
	end);
	(v285:GetPropertyChangedSignal("ImageRectOffset")):Connect(function()
		if v292 and not v293 then
			v294()
		end
	end);
	(v285:GetPropertyChangedSignal("ImageTransparency")):Connect(function()
		if v292 and ((not v293 and v285.ImageTransparency ~= 1)) then
			v294()
		end
	end)
	Window.PostMinimized:Connect(function()
		v294()
		task.defer(v294)
	end)
	v285.MouseButton1Click:Connect(function()
		task.defer(v294)
	end)
end
local v119 = {
		["Главная"] = "house",
		["Избранное"] = "star",
		["Троллинг"] = "skull",
		["Визуал"] = "eye",
		["Движение"] = "zap",
		["Анимации"] = "play",
		["Свои анимации"] = "sparkles",
		BABFT = "hammer",
		["Настройки"] = "settings",
	}
local v120 = 0
local function v121(p1)
	v120 = v120 + 1
	local v285 = p1  .. ("_" .. tostring(v120))
	return v285
end
local function v122(p1, p2)
	if not p1 then
		return
	end
	if p1.TitleLabel then
		p1.TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	end
	if p1.LabelHolder and p2 then
		local v285 = p1.LabelHolder
		v285.Size = UDim2.new(1, -p2, 0, 0)
	end
end
local v123 = nil
local v124 = nil
local pickerResizeConns = {}
local function clearPickerResizeConns()
	for _, c in ipairs(pickerResizeConns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(pickerResizeConns)
end
v123 = function()
		clearPickerResizeConns()
		MOPSI.activePicker = nil
		if v124 then
			v124:Destroy()
			local v285 = nil
			v124 = v285
		end
	end
local function v125(p1, p2)
	local v285 = Fluent_1.Utilities and Fluent_1.Utilities.Themes
	local v286 = v285 and v285[Fluent_1.Theme]
	local v287 = v285 and v285.Dark
	local v288 = v286 and v286[p1] or (v287 and v287[p1] or p2)
	return v288
end
MOPSI.attachRainbowGradient = function(parentObj)
	local seq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
		ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
		ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
	})
	local grad = Instance.new("UIGradient")
	grad.Name = "MOPSI_HueGradient"
	grad.Color = seq
	grad.Parent = parentObj
	return grad
end
Fluent_1._OpenMobileDropdown = function(p1, p2, p3, p4, p5)
		v123()
		local favKey = type(p5) == "table" and p5.favKey or nil
		local favMap = nil
		if favKey then
			Settings.AnimFavorites = Settings.AnimFavorites or {}
			Settings.AnimFavorites[favKey] = Settings.AnimFavorites[favKey] or {}
			favMap = Settings.AnimFavorites[favKey]
		end
		local v285 = Fluent_1.GUI or Window.Root and Window.Root:FindFirstAncestorOfClass("ScreenGui")
		if not v285 then
			return
		end
		local cam2 = Workspace.CurrentCamera
		local v286 = cam2 and cam2.ViewportSize or Vector2.new(800, 600)
		local v287 = UserInputService.TouchEnabled or (v286.X < 900 or v286.Y < 560)
		local minW, minH = 220, 180
		local maxW = math.max(300, math.floor(v286.X * .92))
		local maxH = math.max(240, math.floor(v286.Y * .9))
		local defW = math.clamp(math.floor(v286.X * ((v287 and .72 or .36))), 250, 420)
		local defH = math.clamp(math.floor(v286.Y * ((v287 and .78 or .62))), 210, 380)
		local v289 = math.clamp(tonumber(Settings.PickerWidth) or defW, minW, maxW)
		local v291 = math.clamp(tonumber(Settings.PickerHeight) or defH, minH, maxH)
		local v292 = v125
		local v293 = v292("DropdownHolder", Color3.fromRGB(28, 28, 28))
		local v294 = v125
		local v295 = v294("DropdownBorder", Color3.fromRGB(70, 70, 70))
		local v296 = v125
		local v297 = v296("Element", Color3.fromRGB(50, 50, 50))
		local v298 = v125
		local v299 = v298("Accent", Color3.fromRGB(96, 205, 255))
		local v300 = v125
		local v301 = v300("Text", Color3.fromRGB(240, 240, 240))
		local v302 = v125
		local v303 = v302("SubText", Color3.fromRGB(170, 170, 170))
		local v304 = v125
		local v305 = v304("DialogInput", Color3.fromRGB(40, 40, 40))
		local btn = Instance.new("TextButton")
		btn.Name = "MOPSI_DropdownBackdrop"
		btn.Size = UDim2.fromScale(1, 1)
		btn.Position = UDim2.fromScale(0, 0)
		btn.BackgroundColor3 = Color3.new(0, 0, 0)
		btn.BackgroundTransparency = .45
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 500
		btn.Parent = v285
		v124 = btn
		MOPSI.activePicker = btn
		btn.MouseButton1Click:Connect(v123)
		local frame3 = Instance.new("Frame")
		frame3.Size = UDim2.fromOffset(v289, v291)
		frame3.Position = UDim2.fromScale(.5, .5)
		frame3.AnchorPoint = Vector2.new(.5, .5)
		frame3.BackgroundColor3 = v293
		frame3.BorderSizePixel = 0
		frame3.Active = true
		frame3.ZIndex = 501
		frame3.Parent = btn
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = frame3
		local stroke = Instance.new("UIStroke")
		stroke.Color = v295
		stroke.Thickness = 1
		stroke.Parent = frame3
		local frame4 = Instance.new("Frame")
		frame4.Size = UDim2.new(1, 0, 0, 38)
		frame4.BackgroundTransparency = 1
		frame4.ZIndex = 502
		frame4.Parent = frame3
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -48, 1, 0)
		label.Position = UDim2.fromOffset(12, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamSemibold
		label.TextSize = 14
		label.TextColor3 = v301
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		local v306 = T
		label.Text = v306(tostring(p1 or "Выбор"))
		label.ZIndex = 502
		label.Parent = frame4
		local btn2 = Instance.new("TextButton")
		btn2.Size = UDim2.fromOffset(36, 34)
		btn2.Position = UDim2.new(1, -4, .5, 0)
		btn2.AnchorPoint = Vector2.new(1, .5)
		btn2.BackgroundTransparency = 1
		btn2.Text = ""
		btn2.ZIndex = 503
		btn2.Parent = frame4
		local v307, v308, v309 = ipairs({ 45, -45 })
		for k, v in v307, v308, v309 do
			local frame6 = Instance.new("Frame")
			frame6.Size = UDim2.fromOffset(14, 2)
			frame6.Position = UDim2.fromScale(.5, .5)
			frame6.AnchorPoint = Vector2.new(.5, .5)
			frame6.Rotation = v
			frame6.BackgroundColor3 = v303
			frame6.BorderSizePixel = 0
			frame6.ZIndex = 504
			frame6.Parent = btn2
			local corner3 = Instance.new("UICorner")
			corner3.CornerRadius = UDim.new(1, 0)
			corner3.Parent = frame6
		end
		local resizingPicker = false
		local dragState = { active = false, input = nil, startMouse = Vector3.zero, startPos = Vector2.zero }
		local dragHandle = Instance.new("TextButton")
		dragHandle.Name = "PickerDragHandle"
		dragHandle.Size = UDim2.new(1, -42, 1, 0)
		dragHandle.Position = UDim2.fromOffset(0, 0)
		dragHandle.BackgroundTransparency = 1
		dragHandle.Text = ""
		dragHandle.AutoButtonColor = false
		dragHandle.Active = true
		dragHandle.ZIndex = 503
		dragHandle.Parent = frame4
		local function ensureTopLeftAnchor()
			if frame3.AnchorPoint ~= Vector2.zero then
				local curPos = frame3.AbsolutePosition - btn.AbsolutePosition
				frame3.AnchorPoint = Vector2.zero
				frame3.Position = UDim2.fromOffset(math.round(curPos.X), math.round(curPos.Y))
			end
		end
		dragHandle.InputBegan:Connect(function(inp)
			if inp.UserInputState ~= Enum.UserInputState.Begin or dragState.active or resizingPicker then
				return
			end
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				ensureTopLeftAnchor()
				dragState.active = true
				dragState.input = inp
				dragState.startMouse = inp.Position
				dragState.startPos = Vector2.new(frame3.Position.X.Offset, frame3.Position.Y.Offset)
			end
		end)
		table.insert(pickerResizeConns, UserInputService.InputChanged:Connect(function(inp)
			if not dragState.active or not frame3 or not frame3.Parent then
				return
			end
			if inp == dragState.input or (dragState.input and dragState.input.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = inp.Position - dragState.startMouse
				local view = (btn and btn.AbsoluteSize.X > 0) and btn.AbsoluteSize or (cam2 and cam2.ViewportSize or v286)
				local curW = frame3.AbsoluteSize.X > 0 and frame3.AbsoluteSize.X or frame3.Size.X.Offset
				local curH = frame3.AbsoluteSize.Y > 0 and frame3.AbsoluteSize.Y or frame3.Size.Y.Offset
				local nx = math.clamp(math.round(dragState.startPos.X + delta.X), 4, math.max(4, math.floor(view.X - curW - 4)))
				local ny = math.clamp(math.round(dragState.startPos.Y + delta.Y), 4, math.max(4, math.floor(view.Y - curH - 4)))
				frame3.Position = UDim2.fromOffset(nx, ny)
			end
		end))
		table.insert(pickerResizeConns, UserInputService.InputEnded:Connect(function(inp)
			if not dragState.active then
				return
			end
			if inp == dragState.input or (dragState.input and dragState.input.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseButton1) then
				dragState.active = false
				dragState.input = nil
			end
		end))
		btn2.MouseButton1Click:Connect(v123)
		local v310 = p2() or {}
		local v311 = #v310 > 8
		local frame5 = Instance.new("Frame")
		frame5.Size = UDim2.new(1, -20, 0, 32)
		frame5.Position = UDim2.fromOffset(10, 40)
		frame5.BackgroundColor3 = v305
		frame5.BorderSizePixel = 0
		frame5.Visible = v311
		frame5.ZIndex = 502
		frame5.Parent = frame3
		local corner2 = Instance.new("UICorner")
		corner2.CornerRadius = UDim.new(0, 6)
		corner2.Parent = frame5
		local stroke2 = Instance.new("UIStroke")
		stroke2.Color = v295
		stroke2.Transparency = .4
		stroke2.Thickness = 1
		stroke2.Parent = frame5
		local inputBox = Instance.new("TextBox")
		local v312 = inputBox
		v312.Size = UDim2.new(1, -16, 1, 0)
		local v313 = inputBox
		v313.Position = UDim2.fromOffset(8, 0)
		inputBox.BackgroundTransparency = 1
		inputBox.Font = Enum.Font.Gotham
		inputBox.TextSize = 13
		inputBox.TextColor3 = v301
		inputBox.PlaceholderColor3 = v303
		local v314 = inputBox
		v314.PlaceholderText = T("Поиск (нажмите, если нужно)...")
		inputBox.Text = ""
		inputBox.ClearTextOnFocus = false
		inputBox.TextXAlignment = Enum.TextXAlignment.Left
		inputBox.ZIndex = 503
		inputBox.Parent = frame5
		local scroll = Instance.new("ScrollingFrame")
		local v315 = scroll
		v315.Size = UDim2.new(1, -14, 1, v311 and -86 or -50)
		local v316 = scroll
		v316.Position = UDim2.fromOffset(8, v311 and 78 or 42)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = v287 and 6 or 4
		scroll.ScrollBarImageColor3 = v303
		scroll.ScrollingDirection = Enum.ScrollingDirection.Y
		local v317 = scroll
		v317.CanvasSize = UDim2.fromScale(0, 0)
		scroll.ZIndex = 502
		scroll.Parent = frame3
		local layout = Instance.new("UIListLayout")
		local v318 = layout
		v318.Padding = UDim.new(0, 4)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = scroll;
		(layout:GetPropertyChangedSignal("AbsoluteContentSize")):Connect(function()
			local v322 = scroll
			v322.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 6)
		end)
		local v319 = v287 and 36 or 30
		local v320 = function()
				if not scroll or not scroll.Parent then
					return
				end
				local v322 = ipairs
				local v323, v324, v325 = v322(scroll:GetChildren())
				for k, v in v323, v324, v325 do
					if v:IsA("GuiObject") then
						v:Destroy()
					end
				end
				local v326 = string.lower(inputBox.Text or "")
				local v327 = p3()
				local v328 = p2() or {}
				local ordered = {}
				if favMap then
					local other = {}
					for _, item in ipairs(v328) do
						if favMap[tostring(item)] then
							table.insert(ordered, item)
						else
							table.insert(other, item)
						end
					end
					for _, item in ipairs(other) do
						table.insert(ordered, item)
					end
				else
					ordered = v328
				end
				local v329, v330, v331 = ipairs(ordered)
				for k, v in v329, v330, v331 do
					local v332 = tostring(v)
					local v333 = v326 == ""
					if not v333 then
						local v334 = string.find
						v333 = v334(string.lower(v332), v326, 1, true)
					end
					if v333 then
						local v334 = v327 == v
						local isFavItem = favMap and favMap[v332] == true or false
						local btn3 = Instance.new("TextButton")
						btn3.Size = UDim2.new(1, -8, 0, v319)
						btn3.BackgroundColor3 = v334 and v297 or (isFavItem and v297:Lerp(Color3.fromRGB(255, 205, 55), .22) or v297)
						btn3.BackgroundTransparency = v334 and .38 or (isFavItem and .48 or .78)
						btn3.BorderSizePixel = 0
						btn3.Text = ""
						btn3.AutoButtonColor = true
						btn3.ZIndex = 503
						btn3.Parent = scroll
						local corner3 = Instance.new("UICorner")
						corner3.CornerRadius = UDim.new(0, 6)
						corner3.Parent = btn3
						if isFavItem then
							local favStroke = Instance.new("UIStroke")
							favStroke.Color = Color3.fromRGB(255, 205, 55)
							favStroke.Transparency = .45
							favStroke.Thickness = 1
							favStroke.Parent = btn3
						end
						if v334 then
							local frame6 = Instance.new("Frame")
							frame6.Size = UDim2.new(0, 4, .55, 0)
							frame6.Position = UDim2.new(0, 3, .5, 0)
							frame6.AnchorPoint = Vector2.new(0, .5)
							frame6.BackgroundColor3 = v299
							frame6.BorderSizePixel = 0
							frame6.ZIndex = 504
							frame6.Parent = btn3
							local corner4 = Instance.new("UICorner")
							corner4.CornerRadius = UDim.new(0, 2)
							corner4.Parent = frame6
						end
						local label2 = Instance.new("TextLabel")
						label2.Size = UDim2.new(1, favMap and -48 or -20, 1, 0)
						label2.Position = UDim2.fromOffset(12, 0)
						label2.BackgroundTransparency = 1
						label2.Font = (v334 or isFavItem) and Enum.Font.GothamSemibold or Enum.Font.Gotham
						label2.TextSize = 13
						label2.TextColor3 = isFavItem and Color3.fromRGB(255, 224, 115) or v301
						label2.TextXAlignment = Enum.TextXAlignment.Left
						label2.TextTruncate = Enum.TextTruncate.AtEnd
						label2.Text = v332
						label2.ZIndex = 504
						label2.Parent = btn3
						if favMap then
							local starBtn = Instance.new("TextButton")
							starBtn.Name = "FavAnimBtn"
							starBtn.Size = UDim2.fromOffset(30, v319)
							starBtn.Position = UDim2.new(1, -4, .5, 0)
							starBtn.AnchorPoint = Vector2.new(1, .5)
							starBtn.BackgroundTransparency = 1
							starBtn.Font = Enum.Font.GothamBold
							starBtn.TextSize = 16
							starBtn.Text = ""
							starBtn.ZIndex = 506
							starBtn.Parent = btn3
							local starAsset = Fluent_1.Utilities and Fluent_1.Utilities.GetIcon and Fluent_1.Utilities:GetIcon("star")
							local starIcon = nil
							if starAsset then
								starIcon = Instance.new("ImageLabel")
								starIcon.Size = UDim2.fromOffset(16, 16)
								starIcon.Position = UDim2.fromScale(.5, .5)
								starIcon.AnchorPoint = Vector2.new(.5, .5)
								starIcon.BackgroundTransparency = 1
								starIcon.Image = starAsset.Image
								starIcon.ImageRectOffset = starAsset.ImageRectOffset
								starIcon.ImageRectSize = starAsset.ImageRectSize
								starIcon.ImageColor3 = isFavItem and Color3.fromRGB(255, 205, 55) or Color3.fromRGB(130, 130, 130)
								starIcon.ZIndex = 507
								starIcon.Parent = starBtn
							else
								starBtn.Text = "*"
								starBtn.TextColor3 = isFavItem and Color3.fromRGB(255, 205, 55) or Color3.fromRGB(130, 130, 130)
							end
							starBtn.MouseButton1Click:Connect(function()
								local addingFav = not favMap[v332]
								if addingFav then
									favMap[v332] = true
								else
									favMap[v332] = nil
								end
								UpdateFile()
								local prevPos = scroll.CanvasPosition
								task.defer(function()
									v320()
									if scroll and scroll.Parent then
										scroll.CanvasPosition = addingFav and Vector2.zero or prevPos
									end
								end)
							end)
						end
						btn3.MouseButton1Click:Connect(function()
							v123()
							p4(v)
						end)
					end
				end
			end;
		(inputBox:GetPropertyChangedSignal("Text")):Connect(v320)
		v320()
		local pickerResize = Instance.new("TextButton")
		pickerResize.Name = "PickerResizeHandle"
		pickerResize.Size = UDim2.fromOffset(22, 22)
		pickerResize.Position = UDim2.fromScale(1, 1)
		pickerResize.AnchorPoint = Vector2.new(1, 1)
		pickerResize.BackgroundTransparency = 1
		pickerResize.Text = ""
		pickerResize.AutoButtonColor = false
		pickerResize.ZIndex = 508
		pickerResize.Parent = frame3
		for _, spec in ipairs({ { 11, -6, -6 }, { 6, -4, -4 } }) do
			local bar = Instance.new("Frame")
			bar.Size = UDim2.fromOffset(spec[1], 1.5)
			bar.Position = UDim2.new(1, spec[2], 1, spec[3])
			bar.AnchorPoint = Vector2.new(.5, .5)
			bar.Rotation = -45
			bar.BackgroundColor3 = v303
			bar.BorderSizePixel = 0
			bar.ZIndex = 509
			bar.Parent = pickerResize
		end
		local resizeInput = nil
		local resizeStartPos = Vector3.zero
		local resizeStartW = v289
		local resizeStartH = v291
		pickerResize.InputBegan:Connect(function(inp)
			if inp.UserInputState ~= Enum.UserInputState.Begin or dragState.active then
				return
			end
			if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				ensureTopLeftAnchor()
				resizingPicker = true
				resizeInput = inp
				resizeStartPos = inp.Position
				resizeStartW = frame3.Size.X.Offset
				resizeStartH = frame3.Size.Y.Offset
			end
		end)
		table.insert(pickerResizeConns, UserInputService.InputChanged:Connect(function(inp)
			if not resizingPicker or not frame3 or not frame3.Parent then
				return
			end
			if inp == resizeInput or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseMovement) then
				local delta = inp.Position - resizeStartPos
				local nw = math.clamp(math.floor(resizeStartW + delta.X), minW, maxW)
				local nh = math.clamp(math.floor(resizeStartH + delta.Y), minH, maxH)
				frame3.Size = UDim2.fromOffset(nw, nh)
				local view = (btn and btn.AbsoluteSize.X > 0) and btn.AbsoluteSize or (cam2 and cam2.ViewportSize or v286)
				local nx = math.clamp(frame3.Position.X.Offset, 4, math.max(4, math.floor(view.X - nw - 4)))
				local ny = math.clamp(frame3.Position.Y.Offset, 4, math.max(4, math.floor(view.Y - nh - 4)))
				frame3.Position = UDim2.fromOffset(nx, ny)
			end
		end))
		table.insert(pickerResizeConns, UserInputService.InputEnded:Connect(function(inp)
			if not resizingPicker then
				return
			end
			if inp == resizeInput or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseButton1) then
				resizingPicker = false
				resizeInput = nil
				if frame3 and frame3.Parent then
					Settings.PickerWidth = frame3.Size.X.Offset
					Settings.PickerHeight = frame3.Size.Y.Offset
					UpdateFile()
				end
			end
		end))
		local v321 = v320
		return v321
	end
if Window.OnMinimized then
	Window.OnMinimized:Connect(v123)
end
if Fluent_1.OnUnload then
	Fluent_1.OnUnload:Connect(function()
		v123()
		if v1 then
			v1()
		end
	end)
end
local WindowAPI = {}
local v126 = nil
local v127 = nil
local v128 = {}
local v129 = {}
local v130 = {}
local v131 = nil
local function v132()
	local v285 = Fluent_1.Utilities and Fluent_1.Utilities.Themes
	local v286 = v285 and v285[Fluent_1.Theme]
	local v287 = v285 and v285.Dark
	local v288 = v286 and v286.Accent or (v287 and v287.Accent or Color3.fromRGB(96, 205, 255))
	local v289 = (v288.R * .299 + v288.G * .587) + v288.B * .114
	if v289 < .28 then
		local v291 = Color3.fromRGB
		local v292 = 96
		local v293 = 205
		local v294 = 255
		return v291(v292, v293, v294)
	end
	local v290 = v288
	return v290
end
local function v133()
	if v131 and v131.Parent then
		v131.Enabled = not (Settings.HideHotkeys == true)
		local v287 = v131
		return v287
	end
	local v285 = Fluent_1.GUI and Fluent_1.GUI.Parent or (game:GetService("Players")).LocalPlayer:FindFirstChild("PlayerGui")
	if not v285 then
		local v287 = nil
		return v287
	end
	local mOPSI_HotkeysGui = v285:FindFirstChild("MOPSI_HotkeysGui")
	if mOPSI_HotkeysGui then
		mOPSI_HotkeysGui:Destroy()
	end
	v131 = Instance.new("ScreenGui")
	v131.Name = "MOPSI_HotkeysGui"
	v131.IgnoreGuiInset = true
	v131.ResetOnSpawn = false
	v131.DisplayOrder = 10
	v131.Enabled = not (Settings.HideHotkeys == true)
	v131.Parent = v285
	local v286 = v131
	return v286
end
MOPSI.addCleanup(function()
	local v285, v286, v287 = pairs(v130)
	for k, v in v285, v286, v287 do
		if v.conns then
			local v288, v289, v290 = ipairs(v.conns)
			for k2, v291 in v288, v289, v290 do
				pcall(function()
					v291:Disconnect()
				end)
			end
		end
	end
	if v131 then
		pcall(function()
			v131:Destroy()
		end)
		local v288 = nil
		v131 = v288
	end
	table.clear(v130)
end)
local function v134(p1)
	local v285 = v130[p1]
	local v286 = v128[p1]
	if not v285 or not v286 then
		return
	end
	if v285.refreshLang then
		v285.refreshLang()
	end
	local v287 = v132()
	if v286.kind == "Toggle" then
		local v288 = v286.getValue and v286.getValue() == true or false
		if v288 then
			v285.stroke.Color = v287
			v285.stroke.Thickness = 2.5
			local v289 = v285.btn
			local v290 = v287.Lerp
			v289.BackgroundColor3 = v290(v287, Color3.fromRGB(18, 18, 18), .72)
			if v285.dot then
				v285.dot.BackgroundColor3 = v287
			end
		else
			local v289 = v285.stroke
			v289.Color = Color3.fromRGB(75, 75, 75)
			v285.stroke.Thickness = 1.5
			local v290 = v285.btn
			v290.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
			if v285.dot then
				local v291 = v285.dot
				v291.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
			end
		end
	elseif v286.kind == "Slider" and v285.syncSlider then
		v285.syncSlider()
		local v288 = v285.stroke
		v288.Color = Color3.fromRGB(75, 75, 75)
		v285.stroke.Thickness = 1.5
		local v289 = v285.btn
		v289.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	elseif v286.kind == "Dropdown" and v285.syncDropdown then
		v285.syncDropdown()
		local v288 = v286.getValue and v286.getValue()
		local v289 = nil
		local v290 = v288 ~= v289
		if v290 then
			v289 = ""
			v290 = v288 ~= v289
		end
		if v290 then
			v285.stroke.Color = v287
			v285.stroke.Thickness = 2
			local v291 = v285.btn
			v289 = "Lerp"
			local v292 = v287[v289]
			v291.BackgroundColor3 = v292(v287, Color3.fromRGB(18, 18, 18), .78)
		else
			v290 = v285
			local v291 = v290.stroke
			v291.Color = Color3.fromRGB(75, 75, 75)
			v285.stroke.Thickness = 1.5
			local v292 = v285.btn
			v292.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
		end
	else
		local v288 = v285.stroke
		v288.Color = Color3.fromRGB(75, 75, 75)
		v285.stroke.Thickness = 1.5
		local v289 = v285.btn
		v289.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	end
end
if Fluent_1.ThemeChanged then
	Fluent_1.ThemeChanged:Connect(function()
		local v285, v286, v287 = pairs(v130)
		for k, v in v285, v286, v287 do
			v134(k)
		end
	end)
end
do
	local SHORT_KEYS = {
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightShift = "RShift",
		LeftShift = "LShift",
		Space = "Space",
		Backspace = "Back",
		Return = "Enter",
		Insert = "Ins",
		Delete = "Del",
		PageUp = "PgUp",
		PageDown = "PgDn",
		CapsLock = "Caps",
		Semicolon = ";",
		Quote = "'",
		Comma = ",",
		Period = ".",
		Slash = "/",
		BackSlash = "\\",
		Minus = "-",
		Equals = "=",
		LeftBracket = "[",
		RightBracket = "]",
		Backquote = "`",
		Zero = "0",
		One = "1",
		Two = "2",
		Three = "3",
		Four = "4",
		Five = "5",
		Six = "6",
		Seven = "7",
		Eight = "8",
		Nine = "9",
	}
	MOPSI.formatKeyName = function(keyName)
		if type(keyName) ~= "string" or keyName == "" then
			return "Key"
		end
		if SHORT_KEYS[keyName] then
			return SHORT_KEYS[keyName]
		end
		local kp = keyName:match("^Keypad(.+)$")
		if kp then
			return "N" .. kp
		end
		return keyName
	end
	MOPSI.cancelKeyCapture = function()
		if MOPSI._activeKeyCaptureCancel then
			local fn = MOPSI._activeKeyCaptureCancel
			MOPSI._activeKeyCaptureCancel = nil
			fn()
		end
	end
	MOPSI.startKeyCapture = function(onDone, onCancel)
		MOPSI.cancelKeyCapture()
		local finished = false
		local conn = nil
		local cancelSelf = nil
		local function cleanup(callCancel)
			if finished then
				return
			end
			finished = true
			MOPSI.capturingKeybind = false
			if MOPSI._activeKeyCaptureCancel == cancelSelf then
				MOPSI._activeKeyCaptureCancel = nil
			end
			if conn then
				pcall(function()
					conn:Disconnect()
				end)
				conn = nil
			end
			if callCancel and onCancel then
				pcall(onCancel)
			end
		end
		cancelSelf = function()
			cleanup(true)
		end
		MOPSI._activeKeyCaptureCancel = cancelSelf
		MOPSI.capturingKeybind = true
		conn = UserInputService.InputBegan:Connect(function(inp)
			if finished or MOPSI.unloaded then
				cleanup(true)
				return
			end
			if inp.UserInputState ~= Enum.UserInputState.Begin or inp.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local kc = inp.KeyCode
			if not kc or kc == Enum.KeyCode.Unknown then
				return
			end
			if kc == Enum.KeyCode.Escape then
				cleanup(true)
				return
			end
			cleanup(false)
			if onDone then
				pcall(onDone, kc.Name)
			end
		end)
		return cancelSelf
	end
	MOPSI.addCleanup(function()
		MOPSI.cancelKeyCapture()
	end)
	MOPSI.trackConn(UserInputService.InputBegan:Connect(function(inp, gameProcessed)
		if MOPSI.unloaded or MOPSI.capturingKeybind then
			return
		end
		if inp.UserInputState ~= Enum.UserInputState.Begin or inp.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		local kc = inp.KeyCode
		if not kc or kc == Enum.KeyCode.Unknown then
			return
		end
		local keyName = kc.Name
		if Settings.MenuKeybind and Settings.MenuKeybind ~= "" and keyName == Settings.MenuKeybind then
			if Window and type(Window.Minimize) == "function" then
				pcall(Window.Minimize, Window)
			elseif Window and Window.Root then
				Window.Minimized = not Window.Minimized
				Window.Root.Visible = not Window.Minimized
			end
			return
		end
		if not gameProcessed and type(Settings.Keybinds) == "table" then
			for id, boundKey in pairs(Settings.Keybinds) do
				if boundKey == keyName then
					local entry = v128[id]
					if entry and entry.favUi then
						if entry.kind == "Toggle" and entry.toggle then
							entry.toggle()
							v134(entry.id)
							task.defer(v134, entry.id)
						elseif entry.kind == "Button" and entry.trigger then
							entry.trigger()
						elseif entry.kind == "Dropdown" then
							Fluent_1._OpenMobileDropdown(entry.title, entry.getOptions, entry.getValue, function(val)
								if entry.setFromFav then
									entry.setFromFav(val)
								end
							end, entry.cfg and entry.cfg.FavKey and { favKey = entry.cfg.FavKey } or nil)
						end
					end
				end
			end
		end
	end))
end
local function v135(p1)
	local v285 = v130[p1]
	if v285 then
		if v285.conns then
			local v287, v288, v289 = ipairs(v285.conns)
			for k, v in v287, v288, v289 do
				pcall(function()
					v:Disconnect()
				end)
			end
		end
		if v285.btn then
			v285.btn:Destroy()
		end
		local v286 = nil
		v130[p1] = v286
	end
end
local function v136(p1)
	if not p1 or v130[p1.id] then
		return
	end
	if p1.kind ~= "Toggle" and ((p1.kind ~= "Button" and ((p1.kind ~= "Slider" and ((p1.kind ~= "Input" and p1.kind ~= "Dropdown")))))) then
		return
	end
	local v285 = v133()
	if not v285 then
		return
	end
	local v286 = p1.kind == "Slider" or (p1.kind == "Input" or p1.kind == "Dropdown")
	local v287 = v286 and 156 or 74
	local v288 = v286 and 64 or 74
	local v289 = v286 and 110 or 48
	local v290 = v286 and 50 or 48
	local v291 = v286 and 280 or 200
	local v292 = v286 and 150 or 180
	local v293 = Settings.Hotkeys and Settings.Hotkeys[p1.id]
	local v294 = 0
	local v295, v296, v297 = pairs(v130)
	for k in v295, v296, v297 do
		v294 = v294 + 1
	end
	local cam2 = Workspace.CurrentCamera
	local v298 = cam2 and cam2.ViewportSize or Vector2.new(800, 600)
	local v299 = math.clamp
	local v300 = v299(type(v293) == "table" and tonumber(v293.w) or v287, v289, v291)
	local v301 = math.clamp
	local v302 = v301(type(v293) == "table" and tonumber(v293.h) or v288, v290, v292)
	local v303 = math.clamp
	local v304 = v303(18 + (v294 % 4) * 86, 8, math.max(8, (v298.X - v300) - 8))
	local v305 = math.clamp
	local v306 = 84 + math.floor(v294 / 4) * 82
	local v307 = v305(v306, 8, math.max(8, (v298.Y - v302) - 8))
	local v308 = type(v293) == "table" and tonumber(v293.x) or v304
	local v309 = type(v293) == "table" and tonumber(v293.y) or v307
	local v310 = math.clamp
	v308 = v310(v308, 4, math.max(4, (v298.X - v300) - 4))
	local v311 = math.clamp
	v309 = v311(v309, 4, math.max(4, (v298.Y - v302) - 4))
	local btn = Instance.new("TextButton")
	btn.Name = "Hotkey_" .. p1.id
	local v312 = btn
	v312.Size = UDim2.fromOffset(v300, v302)
	local v313 = btn
	v313.Position = UDim2.fromOffset(v308, v309)
	local v314 = btn
	v314.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	btn.BackgroundTransparency = .18
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 20
	btn.Parent = v285
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.fromRGB(75, 75, 75)
	stroke.Thickness = 1.5
	stroke.Parent = btn
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamSemibold
	label.TextWrapped = true
	label.TextTruncate = Enum.TextTruncate.AtEnd
	local v315 = label
	v315.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.ZIndex = 21
	label.Parent = btn
	local v316 = { btn = btn, stroke = stroke, conns = {} }
	if p1.kind == "Toggle" then
		local frame3 = Instance.new("Frame")
		frame3.Name = "StatusDot"
		frame3.Size = UDim2.fromOffset(7, 7)
		frame3.Position = UDim2.new(1, -6, 0, 6)
		frame3.AnchorPoint = Vector2.new(1, 0)
		frame3.BackgroundColor3 = Color3.fromRGB(85, 85, 85)
		frame3.BorderSizePixel = 0
		frame3.ZIndex = 24
		frame3.Parent = btn
		local corner2 = Instance.new("UICorner")
		corner2.CornerRadius = UDim.new(1, 0)
		corner2.Parent = frame3
		v316.dot = frame3
	end
	v130[p1.id] = v316
	local function v317()
		Settings.Hotkeys = Settings.Hotkeys or {}
		Settings.Hotkeys[p1.id] = {
				x = btn.Position.X.Offset,
				y = btn.Position.Y.Offset,
				w = btn.Size.X.Offset,
				h = btn.Size.Y.Offset,
			}
		UpdateFile()
	end
	local function v318(p12, p2)
		if not v286 then
			local v339 = label
			local v340 = math.clamp
			local v341 = math.floor
			v339.TextSize = v340(v341(math.min(p12, p2) * .155), 10, 17)
		else
			local v339 = label
			local v340 = math.clamp
			v339.TextSize = v340(math.floor(p2 * .175), 10, 14)
		end
	end
	if not v286 then
		local v339 = label
		v339.Size = UDim2.new(1, -10, 1, -10)
		local v340 = label
		v340.Position = UDim2.fromScale(.5, .5)
		local v341 = label
		v341.AnchorPoint = Vector2.new(.5, .5)
		local v342 = label
		v342.Text = T(p1.title)
		v316.refreshLang = function()
				local v343 = label
				v343.Text = T(p1.title)
			end
		v318(v300, v302)
	elseif p1.kind == "Slider" then
		local v339 = label
		v339.Size = UDim2.new(1, -14, 0, 18)
		local v340 = label
		v340.Position = UDim2.fromOffset(7, 5)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextWrapped = false
		v318(v300, v302)
		local frame3 = Instance.new("Frame")
		local v341 = frame3
		local isHueHotkey = p1.cfg and p1.cfg.IsHue == true
		v341.Size = UDim2.new(1, -24, 0, isHueHotkey and 8 or 6)
		local v342 = frame3
		v342.Position = UDim2.new(0, 10, 1, -20)
		local v343 = frame3
		v343.BackgroundColor3 = isHueHotkey and Color3.new(1, 1, 1) or Color3.fromRGB(55, 55, 55)
		frame3.BorderSizePixel = 0
		frame3.ZIndex = 22
		frame3.Parent = btn
		if isHueHotkey then
			MOPSI.attachRainbowGradient(frame3)
		end
		local corner2 = Instance.new("UICorner")
		corner2.CornerRadius = UDim.new(1, 0)
		corner2.Parent = frame3
		local frame4 = Instance.new("Frame")
		local v344 = frame4
		v344.Size = UDim2.fromScale(0, 1)
		local v345 = frame4
		v345.BackgroundColor3 = v132()
		frame4.BorderSizePixel = 0
		frame4.Visible = not isHueHotkey
		frame4.ZIndex = 23
		frame4.Parent = frame3
		local corner3 = Instance.new("UICorner")
		corner3.CornerRadius = UDim.new(1, 0)
		corner3.Parent = frame4
		local frame5 = Instance.new("Frame")
		local v346 = frame5
		v346.Size = UDim2.fromOffset(14, 14)
		local v347 = frame5
		v347.AnchorPoint = Vector2.new(.5, .5)
		local v348 = frame5
		v348.Position = UDim2.fromScale(0, .5)
		local v349 = frame5
		v349.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
		frame5.BorderSizePixel = 0
		frame5.ZIndex = 24
		frame5.Parent = frame3
		local corner4 = Instance.new("UICorner")
		corner4.CornerRadius = UDim.new(1, 0)
		corner4.Parent = frame5
		local v350 = p1.cfg.Range and p1.cfg.Range[1] or 0
		local v351 = p1.cfg.Range and p1.cfg.Range[2] or 100
		local v352 = p1.cfg.Increment or 1
		v316.syncSlider = function()
				local v360 = tonumber(p1.getValue and p1.getValue()) or v350
				local v361 = v351 > v350 and math.clamp(((v360 - v350)) / ((v351 - v350)), 0, 1) or 0
				local v362 = frame4
				v362.Size = UDim2.fromScale(v361, 1)
				local v363 = frame4
				v363.BackgroundColor3 = v132()
				local v364 = frame5
				v364.Position = UDim2.fromScale(v361, .5)
				if isHueHotkey then
					frame5.BackgroundColor3 = Color3.fromHSV(v361, 1, 1)
				end
				local v365 = label
				local v366 = tostring
				local v367 = v366(T(p1.title))
				v365.Text = v367  .. (": " .. tostring(v360))
			end
		v316.syncSlider()
		local btn3 = Instance.new("TextButton")
		btn3.Size = UDim2.new(1, 8, 0, 28)
		btn3.Position = UDim2.fromScale(.5, .5)
		btn3.AnchorPoint = Vector2.new(.5, .5)
		btn3.BackgroundTransparency = 1
		btn3.Text = ""
		btn3.AutoButtonColor = false
		btn3.ZIndex = 25
		btn3.Parent = frame3
		local v353 = false
		local v354 = nil
		local function v355(p2)
			local v360 = frame3.AbsoluteSize.X
			if v360 <= 0 then
				return
			end
			local v361 = math.clamp(((p2 - frame3.AbsolutePosition.X)) / v360, 0, 1)
			local v362 = math.round(v350 + ((v351 - v350)) * v361)
			if v352 > 1 then
				local v363 = math.clamp
				v362 = v363(math.round(v362 / v352) * v352, v350, v351)
			end
			if p1.setFromHotkey then
				p1.setFromHotkey(v362)
			end
			v316.syncSlider()
		end
		btn3.InputBegan:Connect(function(p12)
			if p12.UserInputState ~= Enum.UserInputState.Begin then
				return
			end
			if p12.UserInputType == Enum.UserInputType.Touch or p12.UserInputType == Enum.UserInputType.MouseButton1 then
				v353 = true
				v354 = p12
				v355(p12.Position.X)
			end
		end)
		local v356 = table.insert
		local v357 = v316.conns
		v356(v357, UserInputService.InputChanged:Connect(function(p12)
			if v353 and ((p12 == v354 or v354 and ((v354.UserInputType == Enum.UserInputType.MouseButton1 and p12.UserInputType == Enum.UserInputType.MouseMovement)))) then
				v355(p12.Position.X)
			end
		end))
		local v358 = table.insert
		local v359 = v316.conns
		v358(v359, UserInputService.InputEnded:Connect(function(p12)
			if v353 and ((p12 == v354 or v354 and ((v354.UserInputType == Enum.UserInputType.MouseButton1 and p12.UserInputType == Enum.UserInputType.MouseButton1)))) then
				v353 = false
				local v360 = nil
				v354 = v360
			end
		end))
	elseif p1.kind == "Input" then
		local v339 = label
		v339.Size = UDim2.new(1, -14, 0, 18)
		local v340 = label
		v340.Position = UDim2.fromOffset(7, 4)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextWrapped = false
		local v341 = label
		v341.Text = T(p1.title)
		v318(v300, v302)
		local frame3 = Instance.new("Frame")
		frame3.Size = UDim2.new(1, -24, 0, 26)
		frame3.Position = UDim2.new(0, 8, 1, -8)
		frame3.AnchorPoint = Vector2.new(0, 1)
		frame3.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
		frame3.BorderSizePixel = 0
		frame3.ZIndex = 23
		frame3.Parent = btn
		local corner2 = Instance.new("UICorner")
		corner2.CornerRadius = UDim.new(0, 6)
		corner2.Parent = frame3
		local stroke2 = Instance.new("UIStroke")
		stroke2.Color = Color3.fromRGB(80, 80, 80)
		stroke2.Thickness = 1
		stroke2.Parent = frame3
		local inputBox = Instance.new("TextBox")
		local v342 = inputBox
		v342.Size = UDim2.new(1, -10, 1, 0)
		local v343 = inputBox
		v343.Position = UDim2.fromOffset(5, 0)
		inputBox.BackgroundTransparency = 1
		inputBox.Font = Enum.Font.Gotham
		inputBox.TextSize = 12
		local v344 = inputBox
		v344.TextColor3 = Color3.fromRGB(240, 240, 240)
		local v345 = inputBox
		v345.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
		local v346 = inputBox
		v346.PlaceholderText = T(p1.cfg and p1.cfg.PlaceholderText or "Ввод...")
		inputBox.Text = p1.cfg and p1.cfg.Default or ""
		inputBox.ClearTextOnFocus = false
		inputBox.TextXAlignment = Enum.TextXAlignment.Left
		inputBox.ZIndex = 24
		inputBox.Parent = frame3
		v316.refreshLang = function()
				local v347 = label
				v347.Text = T(p1.title)
				local v348 = inputBox
				v348.PlaceholderText = T(p1.cfg and p1.cfg.PlaceholderText or "Ввод...")
			end
		inputBox.FocusLost:Connect(function()
			local v347 = inputBox.Text
			if v347 ~= "" and p1.submitInput then
				p1.submitInput(v347)
			end
			if p1.cfg and p1.cfg.RemoveTextAfterFocusLost then
				inputBox.Text = ""
			end
		end)
	elseif p1.kind == "Dropdown" then
		local v339 = label
		v339.Size = UDim2.new(1, -14, 0, 18)
		local v340 = label
		v340.Position = UDim2.fromOffset(7, 4)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextWrapped = false
		local v341 = label
		v341.Text = T(p1.title)
		v318(v300, v302)
		local frame3 = Instance.new("Frame")
		frame3.Size = UDim2.new(1, -24, 0, 26)
		frame3.Position = UDim2.new(0, 8, 1, -8)
		frame3.AnchorPoint = Vector2.new(0, 1)
		frame3.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
		frame3.BorderSizePixel = 0
		frame3.ZIndex = 23
		frame3.Parent = btn
		local corner2 = Instance.new("UICorner")
		corner2.CornerRadius = UDim.new(0, 6)
		corner2.Parent = frame3
		local stroke2 = Instance.new("UIStroke")
		stroke2.Color = Color3.fromRGB(80, 80, 80)
		stroke2.Thickness = 1
		stroke2.Parent = frame3
		local label2 = Instance.new("TextLabel")
		local v342 = label2
		v342.Size = UDim2.new(1, -22, 1, 0)
		local v343 = label2
		v343.Position = UDim2.fromOffset(6, 0)
		label2.BackgroundTransparency = 1
		label2.Font = Enum.Font.Gotham
		label2.TextSize = 11
		label2.TextTruncate = Enum.TextTruncate.AtEnd
		label2.TextXAlignment = Enum.TextXAlignment.Left
		label2.ZIndex = 24
		label2.Parent = frame3
		local frame4 = Instance.new("Frame")
		frame4.Size = UDim2.fromOffset(14, 14)
		frame4.Position = UDim2.new(1, -5, .5, 0)
		frame4.AnchorPoint = Vector2.new(1, .5)
		frame4.BackgroundTransparency = 1
		frame4.ZIndex = 24
		frame4.Parent = frame3
		local v344, v345, v346 = ipairs({ { -2.5, 45 }, { 2.5, -45 } })
		for k, v in v344, v345, v346 do
			local frame5 = Instance.new("Frame")
			frame5.Size = UDim2.fromOffset(7, 2)
			frame5.Position = UDim2.new(.5, v[1], .5, 1)
			frame5.AnchorPoint = Vector2.new(.5, .5)
			frame5.Rotation = v[2]
			frame5.BackgroundColor3 = Color3.fromRGB(165, 165, 165)
			frame5.BorderSizePixel = 0
			frame5.ZIndex = 25
			frame5.Parent = frame4
			local corner3 = Instance.new("UICorner")
			corner3.CornerRadius = UDim.new(1, 0)
			corner3.Parent = frame5
		end
		v316.syncDropdown = function()
				local v347 = p1.getValue and p1.getValue()
				local v348 = nil
				local v349 = v347 ~= v348
				if v349 then
					v348 = ""
					v349 = v347 ~= v348
				end
				if v349 then
					local v350 = label2
					v348 = v347
					v350.Text = tostring(v348)
					local v351 = label2
					v351.TextColor3 = Color3.fromRGB(240, 240, 240)
				else
					v349 = label2
					v348 = "Выбрать..."
					v349.Text = T(v348)
					local v350 = label2
					v350.TextColor3 = Color3.fromRGB(150, 150, 150)
				end
			end
		v316.refreshLang = function()
				local v347 = label
				v347.Text = T(p1.title)
			end
		v316.syncDropdown()
	end
	local btn2 = Instance.new("TextButton")
	btn2.Name = "ResizeHandle"
	btn2.Size = UDim2.fromOffset(20, 20)
	btn2.Position = UDim2.fromScale(1, 1)
	btn2.AnchorPoint = Vector2.new(1, 1)
	btn2.BackgroundTransparency = 1
	btn2.Text = ""
	btn2.AutoButtonColor = false
	btn2.ZIndex = 28
	btn2.Parent = btn
	local v319, v320, v321 = ipairs({ { 11, -6, -6 }, { 6, -4, -4 } })
	for k, v in v319, v320, v321 do
		local frame3 = Instance.new("Frame")
		frame3.Size = UDim2.fromOffset(v[1], 1.5)
		frame3.Position = UDim2.new(1, v[2], 1, v[3])
		frame3.AnchorPoint = Vector2.new(.5, .5)
		frame3.Rotation = -45
		frame3.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
		frame3.BorderSizePixel = 0
		frame3.ZIndex = 29
		frame3.Parent = btn2
	end
	local v322 = false
	local v323 = nil
	local v324 = Vector3.zero
	local v325 = v300
	local v326 = v302
	local v327 = false
	local v328 = nil
	local v329 = Vector3.zero
	local pos = btn.Position
	local v330 = 0
	btn2.InputBegan:Connect(function(p12)
		if p12.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		if p12.UserInputType == Enum.UserInputType.Touch or p12.UserInputType == Enum.UserInputType.MouseButton1 then
			v327 = false
			v328 = nil
			v322 = true
			v323 = p12
			v324 = p12.Position
			v325 = btn.Size.X.Offset
			v326 = btn.Size.Y.Offset
		end
	end)
	local v331 = table.insert
	local v332 = v316.conns
	v331(v332, UserInputService.InputChanged:Connect(function(p12)
		if not v322 then
			return
		end
		if p12 == v323 or v323 and ((v323.UserInputType == Enum.UserInputType.MouseButton1 and p12.UserInputType == Enum.UserInputType.MouseMovement)) then
			local v339 = p12.Position - v324
			local cam3 = Workspace.CurrentCamera
			local v340 = cam3 and cam3.ViewportSize or Vector2.new(800, 600)
			local v341 = math.clamp
			local v342 = v341(math.floor(v325 + v339.X), v289, v291)
			local v343 = math.clamp
			local v344 = v343(math.floor(v326 + v339.Y), v290, v292)
			local v345 = math.min
			v342 = v345(v342, math.max(v289, (v340.X - btn.Position.X.Offset) - 4))
			local v346 = math.min
			v344 = v346(v344, math.max(v290, (v340.Y - btn.Position.Y.Offset) - 4))
			local v347 = btn
			v347.Size = UDim2.fromOffset(v342, v344)
			v318(v342, v344)
		end
	end))
	local v333 = table.insert
	local v334 = v316.conns
	v333(v334, UserInputService.InputEnded:Connect(function(p12)
		if not v322 then
			return
		end
		if p12 == v323 or v323 and ((v323.UserInputType == Enum.UserInputType.MouseButton1 and p12.UserInputType == Enum.UserInputType.MouseButton1)) then
			v322 = false
			v323 = nil
			v317()
		end
	end))
	v134(p1.id)
	btn.InputBegan:Connect(function(p12)
		if v322 or p12.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		if p12.UserInputType == Enum.UserInputType.Touch or p12.UserInputType == Enum.UserInputType.MouseButton1 then
			v327 = true
			v328 = p12
			v329 = p12.Position
			pos = btn.Position
			v330 = 0
		end
	end)
	local v335 = table.insert
	local v336 = v316.conns
	v335(v336, UserInputService.InputChanged:Connect(function(p12)
		if not v327 or v322 then
			return
		end
		if p12 == v328 or v328 and ((v328.UserInputType == Enum.UserInputType.MouseButton1 and p12.UserInputType == Enum.UserInputType.MouseMovement)) then
			local v339 = p12.Position - v329
			if v339.Magnitude > v330 then
				v330 = v339.Magnitude
			end
			if v330 > 10 then
				local cam3 = Workspace.CurrentCamera
				local v340 = cam3 and cam3.ViewportSize or Vector2.new(800, 600)
				local v341 = btn.Size.Y.Offset
				local v342 = math.clamp
				local v343 = pos.X.Offset + v339.X
				local v344 = v342(v343, 4, math.max(4, (v340.X - btn.Size.X.Offset) - 4))
				local v345 = math.clamp
				local v346 = pos.Y.Offset + v339.Y
				local v347 = btn
				v347.Position = UDim2.fromOffset(v344, v345(v346, 4, math.max(4, (v340.Y - v341) - 4)))
			end
		end
	end))
	local v337 = table.insert
	local v338 = v316.conns
	v337(v338, UserInputService.InputEnded:Connect(function(p2)
		if not v327 then
			return
		end
		if p2 == v328 or v328 and ((v328.UserInputType == Enum.UserInputType.MouseButton1 and p2.UserInputType == Enum.UserInputType.MouseButton1)) then
			v327 = false
			v328 = nil
			if v330 <= 10 then
				if p1.kind == "Toggle" and p1.toggle then
					p1.toggle()
					v134(p1.id)
					task.defer(v134, p1.id)
				elseif p1.kind == "Button" and p1.trigger then
					btn.BackgroundTransparency = .02
					task.delay(.1, function()
						if btn and btn.Parent then
							btn.BackgroundTransparency = .18
						end
					end)
					p1.trigger()
				elseif p1.kind == "Dropdown" then
					Fluent_1._OpenMobileDropdown(p1.title, p1.getOptions, p1.getValue, function(p22)
						if p1.setFromFav then
							p1.setFromFav(p22)
						end
					end, p1.cfg and p1.cfg.FavKey and { favKey = p1.cfg.FavKey } or nil)
				end
			else
				v317()
			end
		end
	end))
end
local function v137(p1, p2)
	local v285 = tostring(p1)
	local v286 = v285  .. ("::" .. tostring(p2))
	if not v129[v286] then
		v129[v286] = 1
		local v288 = v286
		return v288
	end
	v129[v286] = v129[v286] + 1
	local v287 = v286  .. ("#" .. tostring(v129[v286]))
	return v287
end
local function v138(p1)
	Settings.Favorites = Settings.Favorites or {}
	local v285 = nil
	local v286 = table.find(Settings.Favorites, p1) ~= v285
	return v286
end
local function v139()
	if not v127 or (not v127.Instance or not v127.Instance.Frame) then
		return
	end
	local v285 = false
	local v286, v287, v288 = pairs(v128)
	for k, v in v286, v287, v288 do
		local v289 = nil
		if v.favUi ~= v289 then
			v285 = true
			break
		end
	end
	v127.Instance.Frame.Visible = not v285
end
local function v140(p1, p2, p3, p4)
	if not p1 or (not p1.Frame or not p1.TitleLabel) then
		local v294 = nil
		return v294
	end
	local v285 = p1.Frame
	local v286 = p1.TitleLabel
	if p1.LabelHolder then
		local v294 = p1.LabelHolder
		v294.Size = UDim2.new(1, -((p2 + 26)), 0, 0)
	end
	local btn = Instance.new("TextButton")
	btn.Name = "FavoriteStarBtn"
	local v287 = btn
	v287.Size = UDim2.fromOffset(22, 22)
	local v288 = btn
	v288.AnchorPoint = Vector2.new(0, .5)
	btn.BackgroundTransparency = 1
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.Text = ""
	btn.ZIndex = 25
	btn.Parent = v285
	local v289 = Fluent_1.Utilities and ((Fluent_1.Utilities.GetIcon and Fluent_1.Utilities:GetIcon("star")))
	local v290 = nil
	if v289 then
		v290 = Instance.new("ImageLabel")
		local v294 = v290
		v294.Size = UDim2.fromOffset(16, 16)
		local v295 = v290
		v295.Position = UDim2.fromScale(.5, .5)
		local v296 = v290
		v296.AnchorPoint = Vector2.new(.5, .5)
		v290.BackgroundTransparency = 1
		v290.Image = v289.Image
		v290.ImageRectOffset = v289.ImageRectOffset
		v290.ImageRectSize = v289.ImageRectSize
		v290.ZIndex = 26
		v290.Parent = btn
	else
		btn.Text = "*"
	end
	local function v291()
		local v294 = v138(p3) and Color3.fromRGB(255, 205, 55) or Color3.fromRGB(130, 130, 130)
		if v290 then
			v290.ImageColor3 = v294
		else
			btn.TextColor3 = v294
		end
	end
	local v292 = function()
			if not v285.Parent or not v286.Parent then
				return
			end
			local v294 = v285.AbsoluteSize.X
			if v294 <= 0 then
				return
			end
			local v295 = math.max(14, (v294 - p2) - 24)
			local v296 = math.clamp(((v286.AbsolutePosition.X - v285.AbsolutePosition.X) + v286.TextBounds.X) + 5, 14, v295)
			local v297 = (v286.AbsolutePosition.Y - v285.AbsolutePosition.Y) + v286.AbsoluteSize.Y / 2
			if v297 <= 0 then
				v297 = 20
			end
			local v298 = btn
			v298.Position = UDim2.fromOffset(v296, v297)
		end;
	(v286:GetPropertyChangedSignal("TextBounds")):Connect(v292);
	(v285:GetPropertyChangedSignal("AbsoluteSize")):Connect(v292)
	task.defer(v292)
	v291()
	btn.MouseButton1Click:Connect(p4)
	local v293 = v291
	return v293
end
local function v141(p1, p2, p3, p4)
	if not p1 or not p1.Frame then
		return
	end
	local showKeyField = UserInputService.KeyboardEnabled and (p2.kind == "Toggle" or p2.kind == "Button" or p2.kind == "Dropdown")
	local btn = Instance.new("TextButton")
	btn.Name = "HotkeyAssignBtn"
	local v285 = btn
	v285.Size = UDim2.fromOffset(58, 20)
	if p4 then
		local v288 = btn
		v288.Position = UDim2.new(0, 10, 1, -6)
		local v289 = btn
		v289.AnchorPoint = Vector2.new(0, 1)
		if p1.LabelHolder then
			local uIPadding = p1.LabelHolder:FindFirstChildOfClass("UIPadding")
			if uIPadding then
				uIPadding.PaddingBottom = UDim.new(0, 32)
			end
		end
	else
		local v288 = btn
		v288.Position = UDim2.new(1, -(showKeyField and (p3 + 82) or p3), .5, 0)
		local v289 = btn
		v289.AnchorPoint = Vector2.new(1, .5)
	end
	local v286 = btn
	v286.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
	btn.BackgroundTransparency = .25
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.AutoButtonColor = true
	btn.ZIndex = 25
	btn.Parent = p1.Frame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = btn
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 1
	stroke.Parent = btn
	local function v287()
		local v288 = Settings.Hotkeys
		if v288 then
			local v290 = nil
			v288 = Settings.Hotkeys[p2.id] ~= v290
		end
		local v289 = v288
		btn.Text = v289 and "Hotkey ON" or "Hotkey"
		btn.TextColor3 = v289 and Color3.fromRGB(255, 220, 90) or Color3.fromRGB(190, 190, 190)
		stroke.Color = v289 and Color3.fromRGB(255, 205, 55) or Color3.fromRGB(80, 80, 80)
	end
	v287()
	btn.MouseButton1Click:Connect(function()
		Settings.Hotkeys = Settings.Hotkeys or {}
		local v288 = nil
		if Settings.Hotkeys[p2.id] ~= v288 then
			v288 = Settings.Hotkeys
			v288[p2.id] = nil
			v135(p2.id)
		else
			v136(p2)
			v288 = "id"
			local v289 = v130[p2[v288]]
			if v289 and v289.btn then
				Settings.Hotkeys[p2.id] = {
						x = v289.btn.Position.X.Offset,
						y = v289.btn.Position.Y.Offset,
						w = v289.btn.Size.X.Offset,
						h = v289.btn.Size.Y.Offset,
					}
			end
		end
		v288 = UpdateFile
		v288()
		v287()
	end)
	if showKeyField then
		local keyBtn = Instance.new("TextButton")
		keyBtn.Name = "KeybindAssignBtn"
		keyBtn.Size = UDim2.fromOffset(54, 20)
		if p4 then
			keyBtn.Position = UDim2.new(0, 74, 1, -6)
			keyBtn.AnchorPoint = Vector2.new(0, 1)
		else
			keyBtn.Position = UDim2.new(1, -(p3 + 23), .5, 0)
			keyBtn.AnchorPoint = Vector2.new(1, .5)
		end
		keyBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
		keyBtn.BackgroundTransparency = .25
		keyBtn.BorderSizePixel = 0
		keyBtn.Font = Enum.Font.GothamSemibold
		keyBtn.TextSize = 11
		keyBtn.TextTruncate = Enum.TextTruncate.AtEnd
		keyBtn.AutoButtonColor = true
		keyBtn.ZIndex = 25
		keyBtn.Parent = p1.Frame
		local kCorner = Instance.new("UICorner")
		kCorner.CornerRadius = UDim.new(0, 6)
		kCorner.Parent = keyBtn
		local kStroke = Instance.new("UIStroke")
		kStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		kStroke.Thickness = 1
		kStroke.Parent = keyBtn

		local clearBtn = Instance.new("TextButton")
		clearBtn.Name = "KeybindClearBtn"
		clearBtn.Size = UDim2.fromOffset(20, 20)
		if p4 then
			clearBtn.Position = UDim2.new(0, 131, 1, -6)
			clearBtn.AnchorPoint = Vector2.new(0, 1)
		else
			clearBtn.Position = UDim2.new(1, -p3, .5, 0)
			clearBtn.AnchorPoint = Vector2.new(1, .5)
		end
		clearBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
		clearBtn.BackgroundTransparency = .25
		clearBtn.BorderSizePixel = 0
		clearBtn.Font = Enum.Font.GothamBold
		clearBtn.Text = "×"
		clearBtn.TextSize = 13
		clearBtn.AutoButtonColor = true
		clearBtn.ZIndex = 25
		clearBtn.Parent = p1.Frame
		local cCorner = Instance.new("UICorner")
		cCorner.CornerRadius = UDim.new(0, 6)
		cCorner.Parent = clearBtn
		local cStroke = Instance.new("UIStroke")
		cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		cStroke.Thickness = 1
		cStroke.Parent = clearBtn

		local function syncKeyUi(waiting)
			if not keyBtn.Parent then
				return
			end
			if waiting then
				keyBtn.Text = "..."
				keyBtn.TextColor3 = Color3.fromRGB(96, 205, 255)
				kStroke.Color = Color3.fromRGB(96, 205, 255)
				clearBtn.TextColor3 = Color3.fromRGB(235, 110, 110)
				cStroke.Color = Color3.fromRGB(160, 75, 75)
			else
				local cur = Settings.Keybinds and Settings.Keybinds[p2.id]
				local has = type(cur) == "string" and cur ~= ""
				keyBtn.Text = has and MOPSI.formatKeyName(cur) or "Key"
				keyBtn.TextColor3 = has and Color3.fromRGB(255, 220, 90) or Color3.fromRGB(190, 190, 190)
				kStroke.Color = has and Color3.fromRGB(255, 205, 55) or Color3.fromRGB(80, 80, 80)
				clearBtn.TextColor3 = has and Color3.fromRGB(235, 110, 110) or Color3.fromRGB(120, 120, 120)
				cStroke.Color = has and Color3.fromRGB(160, 75, 75) or Color3.fromRGB(65, 65, 65)
			end
		end
		syncKeyUi(false)

		keyBtn.MouseButton1Click:Connect(function()
			syncKeyUi(true)
			MOPSI.startKeyCapture(function(keyName)
				Settings.Keybinds = Settings.Keybinds or {}
				Settings.Keybinds[p2.id] = keyName
				UpdateFile()
				syncKeyUi(false)
			end, function()
				syncKeyUi(false)
			end)
		end)

		clearBtn.MouseButton1Click:Connect(function()
			MOPSI.cancelKeyCapture()
			if Settings.Keybinds then
				Settings.Keybinds[p2.id] = nil
			end
			UpdateFile()
			syncKeyUi(false)
		end)
	end
end
local v142 = nil
local function v143(p1)
	if p1.favUi then
		pcall(function()
			p1.favUi:Destroy()
		end)
		local v286 = nil
		p1.favUi = v286
	end
	local v285 = nil
	p1.favSyncControl = v285
	v139()
end
local function v144(p1)
	if not v126 or p1.favUi then
		return
	end
	local v285 = p1.cfg
	if p1.kind == "Toggle" then
		local v286 = false
		local v287 = v126
		local v288 = v126.CreateToggle
		local v289 = v121("fav_tgl")
		local v290 = v288(v287, v289, {
				Title = T(p1.title),
				Description = T(v285.Description or ""),
				Default = p1.getValue(),
				Callback = function(p2)
					if not v286 or p1.syncing then
						return
					end
					p1.setFromFav(p2)
				end,
			})
		v286 = true
		local toggleMargin = UserInputService.KeyboardEnabled and 202 or 118
		v122(v290.Instance, toggleMargin)
		v140(v290.Instance, toggleMargin, p1.id, function()
			v142(p1.id)
		end)
		v141(v290.Instance, p1, 54)
		p1.favUi = v290
		p1.favSyncControl = function(p2)
				p1.syncing = true
				v290:SetValue(p2)
				p1.syncing = false
			end
	elseif p1.kind == "Button" then
		local v286 = v126
		local v287 = v126.CreateButton
		local v288 = v287(v286, { Title = T(p1.title), Description = T(v285.Description or ""), Callback = function()
					if p1.trigger then
						p1.trigger()
					end
				end })
		local btnMargin = UserInputService.KeyboardEnabled and 180 or 96
		v122(v288, btnMargin)
		v140(v288, btnMargin, p1.id, function()
			v142(p1.id)
		end)
		v141(v288, p1, 32)
		p1.favUi = v288
	elseif p1.kind == "Slider" then
		local v286 = v285.Range and v285.Range[1] or 0
		local v287 = v285.Range and v285.Range[2] or 100
		local v288 = v285.Increment or 1
		local v289 = false
		local v290 = v126
		local v291 = v126.CreateSlider
		local v292 = v121("fav_sld")
		local v293 = math.clamp
		local v294 = tonumber
		local v295 = v291(v290, v292, {
				Title = T(p1.title),
				Description = T(v285.Description or ""),
				Min = v286,
				Max = v287,
				Rounding = 0,
				Default = v293(v294(p1.getValue()) or v286, v286, v287),
				Callback = function(p2)
					if not v289 or p1.syncing then
						return
					end
					if v288 > 1 then
						local v298 = math.clamp
						p2 = v298(math.round(p2 / v288) * v288, v286, v287)
					end
					p1.setFromFav(p2)
				end,
			})
		v289 = true
		if v295.Instance and ((v295.Instance.Frame and v93 < 520)) then
			local uISizeConstraint = v295.Instance.Frame:FindFirstChildWhichIsA("UISizeConstraint", true)
			if uISizeConstraint then
				uISizeConstraint.MaxSize = Vector2.new(105, math.huge)
			end
		end
		local v296 = nil
		if p1.attachSliderTouch then
			v296 = p1.attachSliderTouch(v295, v126)
		end
		local v297 = v93 < 520 and 150 or 195
		v122(v295.Instance, v297)
		v140(v295.Instance, v297, p1.id, function()
			v142(p1.id)
		end)
		v141(v295.Instance, p1, 0, true)
		p1.favUi = v295
		p1.favSyncControl = function(p2)
				local v298 = tonumber(p2)
				if not v298 then
					return
				end
				p1.syncing = true
				local v299 = v295
				local v300 = v295.SetValue
				v300(v299, math.clamp(v298, v286, v287))
				if v296 and ((v298 > v287 or v298 < v286)) then
					local v301 = v296
					v301.Text = tostring(v298)
				end
				p1.syncing = false
			end
	elseif p1.kind == "Input" then
		local v286 = v285.RemoveTextAfterFocusLost == true
		local v287 = v126
		local v288 = v126.CreateInput
		local v289 = v121("fav_inp")
		local v290 = v288(v287, v289, {
				Title = T(p1.title),
				Description = T(v285.Description or ""),
				Default = v285.Default or "",
				Placeholder = T(v285.PlaceholderText or ""),
				Numeric = false,
				Finished = true,
				ClearOnFocusLost = v286,
				Callback = function(p12)
					if v285.Callback then
						v285.Callback(p12)
					end
				end,
			})
		v122(v290.Instance, v98 + 24)
		v140(v290.Instance, v98 + 24, p1.id, function()
			v142(p1.id)
		end)
		v141(v290.Instance, p1, 0, true)
		if v290.Instance and v290.Instance.Frame then
			local textBox = v290.Instance.Frame:FindFirstChildWhichIsA("TextBox", true)
			if textBox then
				textBox.ClearTextOnFocus = false
				if textBox.Parent and ((textBox.Parent.Parent and textBox.Parent.Parent:IsA("Frame"))) then
					local parent = textBox.Parent.Parent
					parent.Size = UDim2.fromOffset(v98, 30)
				end
				textBox.FocusLost:Connect(function(p12)
					if not p12 then
						local v291 = textBox.Text
						if v291 ~= "" then
							v290:SetValue(v291)
						end
						if v286 then
							textBox.Text = ""
						end
					end
				end)
			end
		end
		p1.favUi = v290
	elseif p1.kind == "Dropdown" then
		local v286 = v126
		local v287 = v126.CreateDropdown
		local v288 = v121("fav_dd")
		local v289 = v287(v286, v288, {
				Title = T(p1.title),
				Description = T(v285.Description or ""),
				Values = {},
				Multi = false,
				Default = nil,
				Searchable = false,
				AllowNull = true,
				Displayer = function(p12)
					local v291 = tostring
					local v292 = p12
					return v291(v292)
				end,
				Callback = function()
 
				end,
			})
		v122(v289.Instance, v98 + 24)
		v140(v289.Instance, v98 + 24, p1.id, function()
			v142(p1.id)
		end)
		v141(v289.Instance, p1, 0, true)
		local v290 = nil
		if v289.Instance and v289.Instance.Frame then
			local textButton = v289.Instance.Frame:FindFirstChildWhichIsA("TextButton")
			if textButton then
				textButton.Size = UDim2.fromOffset(v98, 30)
				textButton.Active = false
				v290 = textButton:FindFirstChildWhichIsA("TextLabel")
				local v291 = p1.getValue()
				local v292 = v290
				if v292 then
					local v295 = nil
					local v296 = v291 ~= v295
					if v296 then
						v295 = ""
						v296 = v291 ~= v295
					end
					v292 = v296
				end
				if v292 then
					local v295 = v290
					v295.Text = tostring(v291)
				end
				v292 = "new"
				local v293 = Instance[v292]("TextButton")
				v293.Name = "MobileDropdownTrigger"
				v293.Size = textButton.Size
				v293.Position = textButton.Position
				v293.AnchorPoint = textButton.AnchorPoint
				v293.BackgroundTransparency = 1
				v293.Text = ""
				v293.AutoButtonColor = false
				v293.ZIndex = 20
				v293.Parent = v289.Instance.Frame
				local v294 = function()
						Fluent_1._OpenMobileDropdown(p1.title, p1.getOptions, p1.getValue, function(p2)
							p1.setFromFav(p2)
						end, v285 and v285.FavKey and { favKey = v285.FavKey } or nil)
					end
				v293.MouseButton1Click:Connect(v294)
				v289.Instance.Frame.MouseButton1Click:Connect(v294)
			end
		end
		p1.favUi = v289
		p1.favSyncControl = function(p12)
				if v290 then
					local v291 = nil
					local v292 = p12 ~= v291
					if v292 then
						v291 = ""
						v292 = p12 ~= v291
					end
					local v293 = v292
					if v293 then
						v291 = tostring(p12)
						v293 = v291
					end
					v291 = v293 or "--"
					v290.Text = v291
				end
			end
	end
	v139()
end
v142 = function(p1)
		local v285 = v128[p1]
		if not v285 then
			return
		end
		Settings.Favorites = Settings.Favorites or {}
		local v286 = table.find(Settings.Favorites, p1)
		if v286 then
			table.remove(Settings.Favorites, v286)
			v143(v285)
		else
			table.insert(Settings.Favorites, p1)
			v144(v285)
		end
		if v285.refreshStar then
			v285.refreshStar()
		end
		UpdateFile()
	end
local function v145(p1)
	v128[p1.id] = p1
	if v138(p1.id) then
		v144(p1)
	end
	local v285 = Settings.Hotkeys
	if v285 then
		local v286 = nil
		v285 = Settings.Hotkeys[p1.id] ~= v286
	end
	if v285 then
		v136(p1)
	end
end
WindowAPI.CreateTab = function(p1, p2)
		local v285 = Window
		local v286 = Window.CreateTab
		local v287 = v286(v285, { Title = T(p2), Icon = v119[p2] or "circle" })
		local v288 = v287
		local v289 = { _raw = v287 }
		v289.CreateSection = function(p12, p22)
				local v291 = v287
				local v292 = v287.AddSection
				v288 = v292(v291, T(p22))
				local v293 = v288
				return v293
			end
		v289.CreateParagraph = function(p12, p22)
				local v291 = p22.Title or ""
				local v292 = p22.Content or ""
				local v293 = v288
				local v294 = v288.CreateParagraph
				local v295 = v121("para")
				local v296 = v294(v293, v295, { Title = T(v291), Content = T(v292) })
				local function v297()
					if v296.Instance and v296.Instance.SetTitle then
						local v301 = v296.Instance
						local v302 = v296.Instance.SetTitle
						v302(v301, T(v291))
					end
					local v299 = v296
					local v300 = v296.SetValue
					v300(v299, T(v292))
				end
				refreshUI(v297)
				local v298 = { Set = function(p13, p23)
							local v299 = nil
							if p23.Title ~= v299 then
								v299 = p23.Title
								v291 = v299
							end
							v299 = p23
							local v300 = nil
							if v299.Content ~= v300 then
								v300 = p23.Content
								v292 = v300
							end
							v300 = v297
							v300()
						end }
				return v298
			end
		v289.CreateButton = function(p12, p3)
				local v291 = p3.Name or (p3.Title or "Button")
				local v292 = v137(p2, v291)
				local v293 = p3.Callback or function()
 
					end
				local v294 = v288
				local v295 = v288.CreateButton
				local v296 = v295(v294, { Title = T(v291), Description = T(p3.Description or ""), Callback = v293 })
				v122(v296, 36)
				local v297 = v140(v296, 36, v292, function()
						v142(v292)
					end)
				v145({
					id = v292,
					kind = "Button",
					title = v291,
					cfg = p3,
					refreshStar = v297,
					trigger = v293,
				})
				local v298 = v296
				return v298
			end
		v289.CreateToggle = function(p12, p3)
				local v291 = p3.Name or (p3.Title or "Toggle")
				local v292 = v137(p2, v291)
				local v293 = false
				local v294 = p3.CurrentValue == true
				local v295 = false
				local v296 = nil
				local v297 = v288
				local v298 = v288.CreateToggle
				local v299 = v121("tgl")
				local v300 = v298(v297, v299, {
						Title = T(v291),
						Description = T(p3.Description or ""),
						Default = p3.CurrentValue == true,
						Callback = function(p13)
							if not v293 then
								return
							end
							v295 = true
							v294 = p13 == true
							if v296 and ((v296.favSyncControl and not v296.syncing)) then
								v296.favSyncControl(v294)
							end
							v134(v292)
							if p3.Callback then
								local v306, v307 = pcall(p3.Callback, v294)
								local v308 = v306
								local v309 = v307
								if not v308 then
									local v310 = warn
									local v311 = tostring(v291)
									v310("[MOPSI-Hub] Toggle callback error (" .. (v311  .. ("): " .. tostring(v309))))
								end
							end
							v134(v292)
						end,
					})
				local v301 = nil
				if v300.Value ~= v301 then
					v301 = v300.Value
					v294 = v301 == true
				end
				v293 = true
				v301 = v300
				v122(v301.Instance, 56)
				local v302 = v140(v300.Instance, 56, v292, function()
						v142(v292)
					end)
				local function v303(p13)
					local v306 = p13 == true
					v294 = v306
					v134(v292)
					v295 = false
					pcall(function()
						v300:SetValue(v306)
					end)
					if not v295 then
						v294 = v306
						if v296 and ((v296.favSyncControl and not v296.syncing)) then
							v296.favSyncControl(v294)
						end
						v134(v292)
						if p3.Callback then
							local v307, v308 = pcall(p3.Callback, v294)
							local v309 = v307
							local v310 = v308
							if not v309 then
								local v311 = warn
								local v312 = tostring(v291)
								v311("[MOPSI-Hub] Toggle callback error (" .. (v312  .. ("): " .. tostring(v310))))
							end
						end
					end
					v134(v292)
				end
				v296 = {
						id = v292,
						kind = "Toggle",
						title = v291,
						cfg = p3,
						syncing = false,
						refreshStar = v302,
						getValue = function()
							local v306 = v294 == true
							return v306
						end,
						setFromFav = function(p13)
							v303(p13)
						end,
						toggle = function()
							v303(not v294)
						end,
					}
				local v304 = { get = function()
							local v306 = v294 == true
							return v306
						end, set = function(p13)
							v303(p13)
						end }
				table.insert(MOPSI.toggles, v304)
				v145(v296)
				local v305 = v300
				return v305
			end
		v289.CreateSlider = function(p12, p3)
				local v291 = p3.Name or (p3.Title or "Slider")
				local v292 = v137(p2, v291)
				local v293 = p3.Range and p3.Range[1] or 0
				local v294 = p3.Range and p3.Range[2] or 100
				local v295 = p3.Increment or 1
				local v296 = math.clamp
				local v297 = v296(tonumber(p3.CurrentValue) or v293, v293, v294)
				local v298 = false
				local v299 = false
				local v300 = v297
				local v301 = nil
				local v302 = v288
				local v303 = v288.CreateSlider
				local v304 = v121("sld")
				local hueUpdaters = {}
				local function syncHueColors(val)
					if not p3.IsHue then
						return
					end
					local frac = v294 > v293 and math.clamp((val - v293) / (v294 - v293), 0, 1) or 0
					for _, fn in ipairs(hueUpdaters) do
						pcall(fn, frac)
					end
				end
				local v305 = v303(v302, v304, {
						Title = T(v291),
						Description = T(p3.Description or ""),
						Min = v293,
						Max = v294,
						Rounding = 0,
						Default = v297,
						Callback = function(p13)
							if not v298 or v299 then
								return
							end
							if v295 > 1 then
								local v311 = math.clamp
								p13 = v311(math.round(p13 / v295) * v295, v293, v294)
							end
							v300 = p13
							syncHueColors(p13)
							if p3.Callback then
								p3.Callback(p13)
							end
							if v301 and ((v301.favSyncControl and not v301.syncing)) then
								v301.favSyncControl(p13)
							end
							v134(v292)
						end,
					})
				v298 = true
				local v306 = function(p13, p22)
						if not p13.Instance or not p13.Instance.Frame then
							local v319 = nil
							return v319
						end
						local v311 = nil
						local v312 = nil
						local v313 = nil
						local v314 = ipairs
						local v315, v316, v317 = v314(p13.Instance.Frame:GetChildren())
						for k, v in v315, v316, v317 do
							if v:IsA("Frame") then
								local textBox = v:FindFirstChildWhichIsA("TextBox")
								if textBox then
									v312 = v
									v311 = textBox
									break
								end
							end
						end
						if v312 then
							v312.Size = UDim2.new(1, 0, 0, p3.IsHue and 10 or 6)
							local v319 = ipairs
							local v320, v321, v322 = v319(v312:GetChildren())
							for k, v in v320, v321, v322 do
								if v:IsA("Frame") and v:FindFirstChildWhichIsA("ImageLabel") then
									v313 = v
									break
								end
							end
							if v313 then
								local imageLabel = v313:FindFirstChildWhichIsA("ImageLabel")
								if imageLabel then
									imageLabel.Size = UDim2.fromOffset(18, 18)
									imageLabel.Position = UDim2.new(imageLabel.Position.X.Scale, -9, .5, 0)
									if p3.IsHue then
										imageLabel.ZIndex = math.max(imageLabel.ZIndex, v313.ZIndex + 4)
									end
								end
								if p3.IsHue then
									v312.BackgroundTransparency = 1
									for _, ch in ipairs(v312:GetDescendants()) do
										if ch:IsA("Frame") and ch ~= v313 and ch.Name ~= "MOPSI_HueTrack" and ch.Name ~= "MOPSI_HueSwatch" and not ch:FindFirstChildWhichIsA("TextBox", true) and not ch:FindFirstChildWhichIsA("ImageLabel", true) then
											ch.BackgroundTransparency = 1
										elseif ch:IsA("UIStroke") and (ch.Parent == v312 or ch.Parent == v313) then
											ch.Transparency = 1
										end
									end
									local hueTrack = v313:FindFirstChild("MOPSI_HueTrack")
									if not hueTrack then
										hueTrack = Instance.new("Frame")
										hueTrack.Name = "MOPSI_HueTrack"
										hueTrack.Size = UDim2.new(1, 14, 1, 0)
										hueTrack.Position = UDim2.new(.5, 0, .5, 0)
										hueTrack.AnchorPoint = Vector2.new(.5, .5)
										hueTrack.BackgroundColor3 = Color3.new(1, 1, 1)
										hueTrack.BorderSizePixel = 0
										hueTrack.ZIndex = math.max(v313.ZIndex + 2, 10)
										hueTrack.Parent = v313
										local hc = Instance.new("UICorner")
										hc.CornerRadius = UDim.new(1, 0)
										hc.Parent = hueTrack
										MOPSI.attachRainbowGradient(hueTrack)
									end
									if imageLabel then
										imageLabel.ZIndex = math.max(imageLabel.ZIndex, hueTrack.ZIndex + 3)
									end
									local swatch = Instance.new("Frame")
									swatch.Name = "MOPSI_HueSwatch"
									swatch.Size = UDim2.fromOffset(14, 14)
									swatch.Position = UDim2.new(0, -27, .5, 0)
									swatch.AnchorPoint = Vector2.new(0, .5)
									swatch.BorderSizePixel = 0
									swatch.ZIndex = hueTrack.ZIndex + 2
									swatch.Parent = v313
									local sc = Instance.new("UICorner")
									sc.CornerRadius = UDim.new(1, 0)
									sc.Parent = swatch
									local ss = Instance.new("UIStroke")
									ss.Color = Color3.fromRGB(240, 240, 240)
									ss.Thickness = 1.2
									ss.Parent = swatch
									local function updateVisual(frac)
										local col = Color3.fromHSV(frac, 1, 1)
										if swatch and swatch.Parent then
											swatch.BackgroundColor3 = col
										end
										if imageLabel and imageLabel.Parent then
											imageLabel.ImageColor3 = col
										end
									end
									table.insert(hueUpdaters, updateVisual)
									local initFrac = v294 > v293 and math.clamp((v300 - v293) / (v294 - v293), 0, 1) or 0
									updateVisual(initFrac)
								end
								local btn = Instance.new("TextButton")
								btn.Name = "MobileTouchHitbox"
								btn.Size = UDim2.new(1, 14, 0, 38)
								btn.Position = UDim2.new(.5, 4, .5, 0)
								btn.AnchorPoint = Vector2.new(.5, .5)
								btn.BackgroundTransparency = 1
								btn.Text = ""
								btn.AutoButtonColor = false
								btn.ZIndex = 20
								btn.Parent = v312
								local v323 = false
								local v324 = nil
								local v325 = p22 and p22.ScrollFrame
								local function v326(p23)
									local v327 = v313.AbsoluteSize.X
									if v327 <= 0 then
										return
									end
									p13:SetValue(v293 + ((v294 - v293)) * math.clamp(((p23 - v313.AbsolutePosition.X)) / v327, 0, 1))
								end
								btn.InputBegan:Connect(function(p14)
									if p14.UserInputState ~= Enum.UserInputState.Begin then
										return
									end
									if p14.UserInputType == Enum.UserInputType.Touch or p14.UserInputType == Enum.UserInputType.MouseButton1 then
										v323 = true
										v324 = p14
										if v325 then
											v325.ScrollingEnabled = false
										end
										v326(p14.Position.X)
									end
								end)
								UserInputService.InputChanged:Connect(function(p14)
									if v323 and ((p14 == v324 or v324 and ((v324.UserInputType == Enum.UserInputType.MouseButton1 and p14.UserInputType == Enum.UserInputType.MouseMovement)))) then
										v326(p14.Position.X)
									end
								end)
								UserInputService.InputEnded:Connect(function(p14)
									if v323 and ((p14 == v324 or v324 and ((v324.UserInputType == Enum.UserInputType.MouseButton1 and p14.UserInputType == Enum.UserInputType.MouseButton1)))) then
										v323 = false
										v324 = nil
										if v325 then
											v325.ScrollingEnabled = true
										end
									end
								end)
							end
						end
						local v318 = v311
						return v318
					end
				if v305.Instance and ((v305.Instance.Frame and v93 < 520)) then
					local uISizeConstraint = v305.Instance.Frame:FindFirstChildWhichIsA("UISizeConstraint", true)
					if uISizeConstraint then
						uISizeConstraint.MaxSize = Vector2.new(105, math.huge)
					end
				end
				local v307 = v306(v305, v287)
				local v308 = v93 < 520 and 150 or 195
				v122(v305.Instance, v308)
				local v309 = v140(v305.Instance, v308, v292, function()
						v142(v292)
					end)
				v301 = {
						id = v292,
						kind = "Slider",
						title = v291,
						cfg = p3,
						syncing = false,
						refreshStar = v309,
						attachSliderTouch = v306,
						getValue = function()
							local v311 = v300
							return v311
						end,
						setFromFav = function(p13)
							v300 = p13
							syncHueColors(p13)
							v299 = false
							local v311 = v305
							local v312 = v305.SetValue
							v312(v311, math.clamp(p13, v293, v294))
						end,
						setFromHotkey = function(p13)
							v300 = p13
							syncHueColors(p13)
							v299 = false
							local v311 = v305
							local v312 = v305.SetValue
							v312(v311, math.clamp(p13, v293, v294))
						end,
					}
				v145(v301)
				local v310 = { Set = function(p13, p22)
							local v311 = tonumber(p22)
							if not v311 then
								return
							end
							v300 = v311
							syncHueColors(v311)
							v299 = true
							local v312 = v305
							local v313 = v305.SetValue
							v313(v312, math.clamp(v311, v293, v294))
							if v307 and ((v311 > v294 or v311 < v293)) then
								local v314 = v307
								v314.Text = tostring(v311)
							end
							v299 = false
							if v301 and v301.favSyncControl then
								v301.favSyncControl(v311)
							end
							v134(v292)
						end }
				return v310
			end
		v289.CreateInput = function(p12, p3)
				local v291 = p3.Name or (p3.Title or "Input")
				local v292 = v137(p2, v291)
				local v293 = p3.RemoveTextAfterFocusLost == true
				local v294 = v288
				local v295 = v288.CreateInput
				local v296 = v121("inp")
				local v297 = v295(v294, v296, {
						Title = T(v291),
						Description = T(p3.Description or ""),
						Default = p3.Default or "",
						Placeholder = T(p3.PlaceholderText or ""),
						Numeric = false,
						Finished = true,
						ClearOnFocusLost = v293,
						Callback = function(p13)
							if p3.Callback then
								p3.Callback(p13)
							end
						end,
					})
				v122(v297.Instance, v98 + 24)
				local v298 = v140(v297.Instance, v98 + 24, v292, function()
						v142(v292)
					end)
				if v297.Instance and v297.Instance.Frame then
					local textBox = v297.Instance.Frame:FindFirstChildWhichIsA("TextBox", true)
					if textBox then
						textBox.ClearTextOnFocus = false
						if textBox.Parent and ((textBox.Parent.Parent and textBox.Parent.Parent:IsA("Frame"))) then
							local parent = textBox.Parent.Parent
							parent.Size = UDim2.fromOffset(v98, 30)
						end
						textBox.FocusLost:Connect(function(p13)
							if not p13 then
								local v300 = textBox.Text
								if v300 ~= "" then
									v297:SetValue(v300)
								end
								if v293 then
									textBox.Text = ""
								end
							end
						end)
					end
				end
				v145({
					id = v292,
					kind = "Input",
					title = v291,
					cfg = p3,
					refreshStar = v298,
					submitInput = function(p13)
						if p3.Callback then
							p3.Callback(p13)
						end
					end,
				})
				local v299 = v297
				return v299
			end
		v289.CreateDropdown = function(p12, p3)
				local v291 = p3.Name or (p3.Title or "Dropdown")
				local v292 = v137(p2, v291)
				local v293 = p3.Options or {}
				local v294 = p3.Default
				local v295 = nil
				local v296 = nil
				local v297 = v288
				local v298 = v288.CreateDropdown
				local v299 = v121("dd")
				local v300 = v298(v297, v299, {
						Title = T(v291),
						Description = T(p3.Description or ""),
						Values = {},
						Multi = false,
						Default = nil,
						Searchable = false,
						AllowNull = true,
						Displayer = function(p13)
							local v305 = tostring
							local v306 = p13
							return v305(v306)
						end,
						Callback = function()
 
						end,
					})
				v122(v300.Instance, v98 + 24)
				local v301 = v140(v300.Instance, v98 + 24, v292, function()
						v142(v292)
					end)
				local v302 = nil
				local function v303(p13)
					v294 = p13
					if v302 then
						local v307 = nil
						local v308 = p13 ~= v307
						if v308 then
							v307 = ""
							v308 = p13 ~= v307
						end
						local v309 = v308
						if v309 then
							v307 = tostring(p13)
							v309 = v307
						end
						v307 = v309 or "--"
						v302.Text = v307
					end
					if v296 and v296.favSyncControl then
						v296.favSyncControl(p13)
					end
					v134(v292)
					local v305 = nil
					local v306 = p13 ~= v305
					if v306 then
						v305 = ""
						v306 = p13 ~= v305 and p3.Callback
					end
					if v306 then
						p3.Callback({ p13 })
					end
				end
				if v300.Instance and v300.Instance.Frame then
					local textButton = v300.Instance.Frame:FindFirstChildWhichIsA("TextButton")
					if textButton then
						textButton.Size = UDim2.fromOffset(v98, 30)
						textButton.Active = false
						v302 = textButton:FindFirstChildWhichIsA("TextLabel")
						local v305 = v302
						if v305 then
							local v308 = nil
							local v309 = v294 ~= v308
							if v309 then
								v308 = ""
								v309 = v294 ~= v308
							end
							v305 = v309
						end
						if v305 then
							local v308 = v302
							v308.Text = tostring(v294)
						end
						v305 = "new"
						local v306 = Instance[v305]("TextButton")
						v306.Name = "MobileDropdownTrigger"
						v306.Size = textButton.Size
						v306.Position = textButton.Position
						v306.AnchorPoint = textButton.AnchorPoint
						v306.BackgroundTransparency = 1
						v306.Text = ""
						v306.AutoButtonColor = false
						v306.ZIndex = 20
						v306.Parent = v300.Instance.Frame
						local v307 = function()
								v295 = Fluent_1._OpenMobileDropdown(v291, function()
										local v308 = v293
										return v308
									end, function()
										local v308 = v294
										return v308
									end, function(p13)
										v295 = nil
										v303(p13)
									end, p3.FavKey and { favKey = p3.FavKey } or nil)
							end
						v306.MouseButton1Click:Connect(v307)
						v300.Instance.Frame.MouseButton1Click:Connect(v307)
					end
				end
				v296 = {
						id = v292,
						kind = "Dropdown",
						title = v291,
						cfg = p3,
						refreshStar = v301,
						getOptions = function()
							local v305 = v293
							return v305
						end,
						getValue = function()
							local v305 = v294
							return v305
						end,
						setFromFav = function(p13)
							v303(p13)
						end,
					}
				v145(v296)
				local v304 = { Refresh = function(p13, p22)
							v293 = p22 or {}
							if v295 then
								pcall(v295)
							end
						end, SetValue = function(p13, p22)
							v303(p22)
						end, _raw = v300 }
				return v304
			end
		local v290 = v289
		return v290
	end
WindowAPI._initFavoritesTab = function()
		local v285 = Window
		local v286 = Window.CreateTab
		v126 = v286(v285, { Title = T("Избранное"), Icon = v119["Избранное"] })
		local favHotkeyBtn = nil
		local function syncFavHotkeyBtn()
			local hidden = Settings.HideHotkeys == true
			if v131 and v131.Parent then
				v131.Enabled = not hidden
			end
			if favHotkeyBtn then
				local titleText = T(hidden and "Показать хоткеи" or "Скрыть хоткеи")
				if favHotkeyBtn.SetTitle then
					pcall(favHotkeyBtn.SetTitle, favHotkeyBtn, titleText)
				end
				if favHotkeyBtn.TitleLabel then
					favHotkeyBtn.TitleLabel.Text = titleText
				end
			end
		end
		favHotkeyBtn = v126:CreateButton({
			Title = T(Settings.HideHotkeys == true and "Показать хоткеи" or "Скрыть хоткеи"),
			Description = "",
			Callback = function()
				Settings.HideHotkeys = not (Settings.HideHotkeys == true)
				syncFavHotkeyBtn()
				UpdateFile()
			end,
		})
		if favHotkeyBtn and favHotkeyBtn.Frame then
			favHotkeyBtn.Frame.LayoutOrder = -10
		end
		syncFavHotkeyBtn()
		local v287 = v126
		local v288 = v126.CreateParagraph
		v127 = v288(v287, "fav_empty_hint", { Title = T("Избранное пусто"), Content = T("Нажмите на звёздочку рядом с любой функцией, чтобы добавить её сюда.") })
		refreshUI(function()
			syncFavHotkeyBtn()
			if v127 and ((v127.Instance and v127.Instance.SetTitle)) then
				local v292 = v127.Instance
				local v293 = v127.Instance.SetTitle
				v293(v292, T("Избранное пусто"))
			end
			if v127 then
				local v292 = v127
				local v293 = v127.SetValue
				v293(v292, T("Нажмите на звёздочку рядом с любой функцией, чтобы добавить её сюда."))
			end
			local v289, v290, v291 = pairs(v130)
			for k, v in v289, v290, v291 do
				v134(k)
			end
		end)
		v139()
	end
-- ============================================================
-- Вкладка: Главная
-- ============================================================

local HomeTab = WindowAPI:CreateTab("Главная")
WindowAPI._initFavoritesTab()
HomeTab:CreateParagraph({ Title = "Кодером скрипта является @FAUSTssg", Content = "Скрипт ПОЛНОСТЬЮ БЕСПЛАТНЫЙ, если вы у кого-то его купили, то вы Еблан." })
HomeTab:CreateSection("Следите за обновлениями!")
HomeTab:CreateButton({ Name = "Telegram: @mopsihub (t.me/mopsihub)", Callback = function()
		if setclipboard then
			setclipboard("https://t.me/mopsihub")
			notifySuccess("Успех", "Ссылка на Telegram скопирована в буфер обмена!")
		else
			notifyError("Ошибка", "Ваш исполнитель не поддерживает копирование в буфер обмена")
		end
	end })
local v146 = HomeTab._raw and HomeTab._raw.Container
if v146 then
	local frame3 = Instance.new("Frame")
	frame3.Name = "MOPSI_HomeImageCard"
	local v285 = frame3
	v285.Size = UDim2.new(1, 0, 0, 180)
	frame3.BackgroundTransparency = 1
	frame3.LayoutOrder = 10
	frame3.Visible = false
	frame3.Parent = v146
	local img = Instance.new("ImageLabel")
	img.Name = "MopsImage"
	local v286 = img
	v286.AnchorPoint = Vector2.new(.5, .5)
	local v287 = img
	v287.Position = UDim2.fromScale(.5, .5)
	local v288 = img
	v288.Size = UDim2.fromOffset(160, 160)
	img.BackgroundTransparency = 1
	img.ScaleType = Enum.ScaleType.Fit
	img.Parent = frame3
	local uIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
	uIAspectRatioConstraint.AspectRatio = 1
	uIAspectRatioConstraint.Parent = img
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = img
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 70, 70)
	stroke.Transparency = .4
	stroke.Thickness = 1
	stroke.Parent = img
	local function v289()
		local v290 = v146.AbsoluteSize.X
		if v290 <= 0 then
			v290 = (v93 - v97) - 40
		end
		local v291 = math.clamp
		local v292 = v291(math.floor(v290 * .56), 140, 360)
		local v293 = img
		v293.Size = UDim2.fromOffset(v292, v292)
		local v294 = frame3
		v294.Size = UDim2.new(1, 0, 0, v292 + 16)
	end;
	(v146:GetPropertyChangedSignal("AbsoluteSize")):Connect(v289)
	v107(function(p1)
		img.Image = p1
		frame3.Visible = true
		v289()
	end)
end
Window:SelectTab(1)
local v147 = MOPSI.trackConn
v147((game:GetService("Players")).LocalPlayer.OnTeleport:Connect(function(p1)
	if MOPSI.unloaded then
		return
	end
	if p1 == Enum.TeleportState.Started and queue_on_teleport then
		queue_on_teleport("repeat task.wait() until game:IsLoaded() getgenv().Teleported = true")
	end
end))
-- ============================================================
-- Вкладка: Троллинг
-- ============================================================

local TrollTab = WindowAPI:CreateTab("Троллинг")
TrollTab:CreateSection("Выбор цели")
local v148 = TrollTab.CreateDropdown
local v149 = v148(TrollTab, {
		Name = "Выберите игрока",
		Options = v36(),
		CurrentOption = { "" },
		MultipleOptions = false,
		Flag = "PlayerDropdown",
		Callback = function(p1)
			local v285 = Settings
			v285.Player = v40(p1[1])
		end,
	})
table.insert(v35, v149)
TrollTab:CreateButton({ Name = "Обновить список игроков", Callback = function()
		local v285 = v149
		local v286 = v149.Refresh
		v286(v285, v36(), true)
	end })
TrollTab:CreateToggle({ Name = "Подсветка цели", CurrentValue = Settings.TargetHighlight ~= false, Callback = function(p1)
		Settings.TargetHighlight = p1
		MOPSI.setTargetHighlight(Settings.Player)
		UpdateFile()
	end })
TrollTab:CreateSlider({
	Name = "Цвет подсветки цели (HUE)",
	Range = { 0, 100 },
	CurrentValue = math.floor(((Settings.TargetHighlightHue or (1 / 6)) * 100) + .5),
	Increment = 1,
	IsHue = true,
	Callback = function(p1)
		Settings.TargetHighlightHue = p1 / 100
		MOPSI.updateTargetHighlightColor()
		UpdateFile()
	end,
})
TrollTab:CreateSection("Действия и слежка")
TrollTab:CreateButton({ Name = "Телепорт", Callback = function()
		local v285 = Settings.Player
		if not v285 or not v285.Parent then
			local v290 = notifyError
			local v291 = "Ошибка"
			local v292 = "Игрок не выбран"
			return v290(v291, v292)
		end
		local v286 = v285.Character and v285.Character:FindFirstChild("HumanoidRootPart")
		local activeChar = MOPSI.getActiveCharacter()
		local v287 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
		if not v286 or not v287 then
			local v290 = notifyError
			local v291 = "Ошибка!"
			local v292 = "Игрок не найден! Выберите игрока в выпадающем списке выше."
			return v290(v291, v292)
		end
		v287.CFrame = v286.CFrame
		local v288 = Fluent_1
		local v289 = Fluent_1.Notify
		v289(v288, { Title = T("MOPSI-Hub - Успех"), Content = T("Телепортирован к " .. (v285.DisplayName .. (" @" .. v285.Name))), Duration = 3 })
	end })
TrollTab:CreateButton({ Name = "Осмотреть", Callback = function()
		local v285 = Settings.Player
		if not v285 or not v285.Parent then
			local v288 = notifyError
			local v289 = "Ошибка"
			local v290 = "Игрок не выбран"
			return v288(v289, v290)
		end
		local v286 = Fluent_1
		local v287 = Fluent_1.Notify
		v287(v286, { Title = T("MOPSI-Hub - Успех"), Content = T("Осмотр " .. (v285.DisplayName .. (" @" .. v285.Name))), Duration = 3 })
		pcall(function()
			(game:GetService("GuiService")):CloseInspectMenu();
			(game:GetService("GuiService")):InspectPlayerFromUserId(v285.UserId)
		end)
	end })
local v150 = false
local v151 = ""
local v152 = nil
local function v153(p1)
	v150 = false
	if v152 then
		v152:Disconnect()
		local v287 = nil
		v152 = v287
	end
	local v285 = Workspace:FindFirstChild("ViewNIG") or (game:GetService("Lighting")):FindFirstChild("ViewNIG")
	if v285 then
		v285:Destroy()
	end
	local cam2 = Workspace.CurrentCamera
	local v286 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if cam2 and ((v286 or LP.Character)) then
		cam2.CameraSubject = v286 or LP.Character
	end
	if not p1 and v151 ~= "" then
		local v287 = Fluent_1
		local v288 = Fluent_1.Notify
		v288(v287, { Title = T("MOPSI-Hub - Успех"), Content = T("Прекращено наблюдение за " .. v151), Duration = 3 })
	end
	v151 = ""
end
MOPSI.addCleanup(function()
	v153(true)
end)
TrollTab:CreateToggle({ Name = "Наблюдать", CurrentValue = false, Callback = function(p1)
		if p1 then
			local v285 = Settings.Player
			if not v285 or (not v285.Parent or not v285.Character) then
				notifyError("Ошибка!", "Игрок не найден! Выберите игрока в выпадающем списке выше.")
				return
			end
			v153(true)
			v150 = true
			v151 = v285.DisplayName .. (" @" .. v285.Name)
			local part = Instance.new("Part", Workspace)
			part.Name = "ViewNIG"
			local hum = v285.Character:FindFirstChildOfClass("Humanoid")
			if Workspace.CurrentCamera then
				Workspace.CurrentCamera.CameraSubject = hum or v285.Character
			end
			v152 = RunService.Heartbeat:Connect(function()
					if not v150 or MOPSI.unloaded then
						v153(true)
						return
					end
					if not v285 or not v285.Parent then
						v153(false)
						return
					end
					if v285.Character and Workspace.CurrentCamera then
						local v288 = v285.Character:FindFirstChildOfClass("Humanoid") or v285.Character
						if Workspace.CurrentCamera.CameraSubject ~= v288 then
							Workspace.CurrentCamera.CameraSubject = v288
						end
					end
				end)
			local v286 = Fluent_1
			local v287 = Fluent_1.Notify
			v287(v286, { Title = T("MOPSI-Hub - Успех"), Content = T("Наблюдение за " .. v151), Duration = 3 })
		else
			v153(false)
		end
	end })
local v154 = 0
TrollTab:CreateToggle({ Name = "Следовать", CurrentValue = false, Callback = function(p1)
		LoopGoTo = p1
		v154 = v154 + 1
		local v285 = v154
		if p1 then
			task.spawn(function()
				while LoopGoTo and ((v154 == v285 and not MOPSI.unloaded)) do
					local v286 = Settings.Player
					local v287 = v286 and ((v286.Parent and ((v286.Character and v286.Character:FindFirstChild("HumanoidRootPart")))))
					local activeChar = MOPSI.getActiveCharacter()
					local v288 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
					if v287 and v288 then
						v288.CFrame = v287.CFrame
					end
					task.wait()
				end
			end)
		end
	end })
TrollTab:CreateSection("Fling")
TrollTab:CreateButton({ Name = "Fling (Выбранный)", Callback = function()
		if Settings.Player and Settings.Player.Parent then
			task.spawn(function()
				flingPlayer(Settings.Player, false)
			end)
		else
			notifyError("Ошибка", "Игрок не выбран")
		end
	end })
local v155 = false
TrollTab:CreateButton({ Name = "Fling All", Callback = function()
		if v155 then
			return
		end
		v155 = true
		task.spawn(function()
			local v285 = ipairs
			local v286, v287, v288 = v285(game.Players:GetPlayers())
			for k, v in v286, v287, v288 do
				if MOPSI.unloaded then
					break
				end
				if v ~= LP and ((v.Parent and ((v.Character and v.Character:FindFirstChild("HumanoidRootPart"))))) then
					local hum = v.Character:FindFirstChildOfClass("Humanoid")
					if hum and ((hum.Health > 0 and not hum.Sit)) then
						flingPlayer(v, true)
					end
				end
			end
			v155 = false
		end)
	end })
TrollTab:CreateToggle({ Name = "Loop Fling All", CurrentValue = false, Callback = function(p1)
		(getgenv()).LoopFlingAll = p1
		if p1 then
			task.spawn(function()
				while (getgenv()).LoopFlingAll and not MOPSI.unloaded do
					local v285 = ipairs
					local v286, v287, v288 = v285(game.Players:GetPlayers())
					for k, v in v286, v287, v288 do
						if not (getgenv()).LoopFlingAll or MOPSI.unloaded then
							break
						end
						if v ~= LP and ((v.Parent and ((v.Character and v.Character:FindFirstChild("HumanoidRootPart"))))) then
							local hum = v.Character:FindFirstChildOfClass("Humanoid")
							if hum and ((hum.Health > 0 and not hum.Sit)) then
								flingPlayer(v, true)
							end
						end
					end
					task.wait(.5)
				end
			end)
		end
	end })
local v156 = 0
local v157 = nil
local v158 = nil
local function v159()
	local v285 = Workspace.FallenPartsDestroyHeight
	local v286 = ((type(v285) == "number" and ((v285 == v285 and v285)) or -500)) + 15
	return v286
end
local function v160(p1)
	if not p1 then
		return
	end
	local v285 = ipairs
	local v286, v287, v288 = v285(p1:GetDescendants())
	for k, v in v286, v287, v288 do
		if v:IsA("BasePart") then
			pcall(function()
				v.AssemblyLinearVelocity = Vector3.zero
				v.AssemblyAngularVelocity = Vector3.zero
				v.Velocity = Vector3.zero
				v.RotVelocity = Vector3.zero
			end)
		end
	end
end
local function v161(p1)
	if not p1 or not v157 then
		return
	end
	local pos = p1.Position
	local v285 = v159()
	if pos ~= pos or (pos.Y <= v285 or (math.abs(pos.Y) >= 50000 or ((pos - v157.Position)).Magnitude > 250)) then
		p1.CFrame = v157
	end
end
local function v162(p1)
	if v158 then
		v158:Disconnect()
		local v288 = nil
		v158 = v288
	end
	local char = game.Players.LocalPlayer.Character
	local v285 = char and char:FindFirstChild("HumanoidRootPart")
	local v286 = char and char:FindFirstChildOfClass("Humanoid")
	v160(char)
	v161(v285)
	if v286 then
		v286.PlatformStand = false
		local v288 = v286:GetState()
		if v288 == Enum.HumanoidStateType.StrafingNoPhysics or v288 == Enum.HumanoidStateType.Physics then
			v286:ChangeState(Enum.HumanoidStateType.Running)
		end
	end
	local v287 = 3
	v158 = RunService.Stepped:Connect(function()
			if Settings.WalkFling or (p1 and v156 ~= p1 or v287 <= 0) then
				if v158 then
					v158:Disconnect()
					local v290 = nil
					v158 = v290
				end
				return
			end
			v287 = v287 - 1
			local char2 = game.Players.LocalPlayer.Character
			local v288 = char2 and char2:FindFirstChild("HumanoidRootPart")
			local v289 = char2 and char2:FindFirstChildOfClass("Humanoid")
			if not char2 or (not v288 or (not v289 or v289.Health <= 0)) then
				if v158 then
					v158:Disconnect()
					local v290 = nil
					v158 = v290
				end
				return
			end
			v160(char2)
			v161(v288)
		end)
end
Settings.WalkFling = false
TrollTab:CreateToggle({ Name = "Walk-Fling", CurrentValue = false, Callback = function(p1)
		Settings.WalkFling = p1
		v156 = v156 + 1
		local v285 = v156
		if p1 then
			if v158 then
				v158:Disconnect()
				local v287 = nil
				v158 = v287
			end
			local char = game.Players.LocalPlayer.Character
			local v286 = char and char:FindFirstChild("HumanoidRootPart")
			if v286 then
				v157 = v286.CFrame
			end
			task.spawn(function()
				local v287 = .1
				while Settings.WalkFling and v156 == v285 do
					RunService.Heartbeat:Wait()
					if not Settings.WalkFling or v156 ~= v285 then
						break
					end
					local char2 = game.Players.LocalPlayer.Character
					local v288 = char2 and char2:FindFirstChild("HumanoidRootPart")
					local v289 = char2 and char2:FindFirstChildOfClass("Humanoid")
					if v288 and ((v289 and v289.Health > 0)) then
						local v290 = v288.AssemblyLinearVelocity or v288.Velocity
						if v290 ~= v290 or v290.Magnitude > 150 then
							v290 = Vector3.zero
						end
						local v291 = v290 * 10000
						local v292 = v291 + Vector3.new(0, 10000, 0)
						v288.Velocity = v292
						pcall(function()
							v288.AssemblyLinearVelocity = v292
						end)
						RunService.RenderStepped:Wait()
						if not Settings.WalkFling or v156 ~= v285 then
							v160(char2)
							break
						end
						if v288 and v288.Parent then
							v288.Velocity = v290
							pcall(function()
								v288.AssemblyLinearVelocity = v290
							end)
							local pos = v288.Position
							local v293 = v159()
							if pos == pos and ((pos.Y > v293 and ((math.abs(pos.Y) < 50000 and v290.Magnitude < 120)))) then
								v157 = v288.CFrame
							end
						end
						RunService.Stepped:Wait()
						if not Settings.WalkFling or v156 ~= v285 then
							v160(char2)
							break
						end
						if v288 and ((v288.Parent and ((v289 and v289.Parent)))) then
							if v289.FloorMaterial ~= Enum.Material.Air and math.abs(v288.Velocity.Y) < 2 then
								local v293 = v290
								local v294 = v293 + Vector3.new(0, v287, 0)
								v288.Velocity = v294
								pcall(function()
									v288.AssemblyLinearVelocity = v294
								end)
								v287 = -v287
							end
						end
					end
				end
				if not Settings.WalkFling and v156 == v285 then
					v162(v285)
				end
			end)
		else
			v162(v285)
		end
		UpdateFile()
	end })
TrollTab:CreateSection("Орбита")
local v163 = 0
TrollTab:CreateToggle({ Name = "Орбита", CurrentValue = false, Callback = function(p1)
		Settings.Orbit = p1
		v163 = v163 + 1
		local v285 = v163
		if p1 then
			task.spawn(function()
				local v286 = 0
				while Settings.Orbit and ((v163 == v285 and not MOPSI.unloaded)) do
					local v287 = task.wait()
					local v288 = Settings.Player
					local v289 = v288 and ((v288.Parent and ((v288.Character and v288.Character:FindFirstChild("HumanoidRootPart")))))
					local activeChar = MOPSI.getActiveCharacter()
					local v290 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
					if v289 and v290 then
						v286 = v286 + (((Settings.OrbitSpeed or 5)) * .6) * v287
						local v291 = Settings.OrbitRadius or 5
						local v292 = Vector3.new
						local v293 = math.cos(v286) * v291
						v290.CFrame = CFrame.new(v289.Position + v292(v293, 0, math.sin(v286) * v291), v289.Position)
					end
				end
			end)
		end
	end })
local slider = TrollTab:CreateSlider({
		Name = "Радиус орбиты",
		Range = { 1, 50 },
		Increment = 1,
		CurrentValue = 5,
		Flag = "OrbitRadius",
		Callback = function(p1)
			Settings.OrbitRadius = p1
		end,
	})
TrollTab:CreateInput({
	Name = "Ввести радиус",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.OrbitRadius = v285
			slider:Set(v285)
		end
	end,
})
local slider2 = TrollTab:CreateSlider({
		Name = "Скорость орбиты",
		Range = { 0, 50 },
		Increment = 1,
		CurrentValue = 5,
		Flag = "OrbitSpeed",
		Callback = function(p1)
			Settings.OrbitSpeed = p1
		end,
	})
TrollTab:CreateInput({
	Name = "Ввести скорость",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.OrbitSpeed = v285
			slider2:Set(v285)
		end
	end,
})
if v83() == "R15" then
	TrollTab:CreateSection("Взаимодействие (R15)")
	local v285 = 0
	TrollTab:CreateToggle({ Name = "Раздражать", CurrentValue = false, Callback = function(p1)
			Settings.Annoy = p1
			v285 = v285 + 1
			local v286 = v285
			local Lighting2 = game:GetService("Lighting")
			if p1 then
				local v287 = Lighting2:FindFirstChild("niggaAnnoy") or Instance.new("Part", Lighting2)
				v287.Name = "niggaAnnoy"
				Settings.PlayAlways = true
				local v288 = v86("Clap")
				v79()
				v84(v288)
				if _G.LoadAnim then
					_G.LoadAnim:AdjustSpeed(100)
				end
				task.spawn(function()
					while Settings.Annoy and ((v285 == v286 and not MOPSI.unloaded)) do
						local v289 = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
						local v290 = Settings.Player and ((Settings.Player.Parent and ((Settings.Player.Character and Settings.Player.Character:FindFirstChild("HumanoidRootPart")))))
						if v289 and v290 then
							v289.CFrame = v290.CFrame
						end
						task.wait()
					end
				end)
			else
				local niggaAnnoy = Lighting2:FindFirstChild("niggaAnnoy")
				if niggaAnnoy then
					niggaAnnoy:Destroy()
				end
				Settings.PlayAlways = false
				v78()
				v79()
			end
		end })
end
if v83() == "R15" then
	local v285 = 0
	local v286 = nil
	local function v287()
		if v286 then
			pcall(function()
				v286:Destroy()
			end)
			local v293 = nil
			v286 = v293
		end
	end
	MOPSI.addCleanup(v287)
	local function v288(p1, p2, p3)
		local v293 = _G.LoadAnim
		if not v293 then
			return
		end
		pcall(function()
			local v294 = nil
			local v295 = p2 ~= v294
			if v295 then
				v294 = "Length"
				v295 = v293[v294]
			end
			if v295 then
				v294 = 100
				v293.TimePosition = (p2 / v294) * v293.Length
			else
				v295 = nil
				if p1 ~= v295 then
					v295 = p1
					v293.TimePosition = v295
				end
			end
			local v296 = nil
			v295 = p3 ~= v296
			if v295 then
				v296 = v293.AdjustSpeed
				v296(v293, p3)
			end
		end)
	end
	local v289 = {
			{
				name = "Надругаться",
				emote = "Gem",
				tp = 8,
				spd = 0,
				marker = "What",
				frames = { { 0, 0, 1 }, { 0, 0, 2 }, { 0, 0, 3 } },
			},
			{
				name = "Надругаться 3",
				emote = "Dolphin Dance",
				pct = 26,
				marker = "What2",
				frames = { { 0, -1, 1 }, { 0, -1, 2 } },
				endPct = 26,
			},
			{
				name = "Надругаться 4",
				emote = "AOK - Tai Verdes",
				pct = 5,
				marker = "What3",
				frames = { { 0, 0, 1 }, { 0, 0, 2 } },
				endPct = 15,
			},
			{
				name = "Быть надруганным",
				emote = "Sleep",
				marker = "What4",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
			},
			{
				name = "Быть надруганным 2",
				emote = "Gem",
				tp = 8,
				spd = 0,
				marker = "What5",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
			},
			{
				name = "Быть надруганным 3",
				emote = "Scorpion",
				marker = "What6",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
				stepTP = { 83, 84, 84 },
			},
			{
				name = "Быть надруганным 4",
				emote = "BURBERRY LOLA  ATTITUDE - GEM",
				tp = 60,
				spd = 0,
				marker = "What7",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
			},
			{
				name = "Быть надруганным 5",
				emote = "BURBERRY LOLA  ATTITUDE - GEM",
				tp = 38,
				spd = 0,
				marker = "What8",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
			},
			{
				name = "Быть надруганным 6",
				emote = "Alo Yoga Pose - Warrior II",
				waitInit = .15,
				pct = 10,
				spd = 0,
				marker = "What9",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
			},
			{
				name = "Быть надруганным 7",
				emote = "Break Dance",
				waitInit = .15,
				pct = 53,
				spd = 0,
				marker = "What10",
				rotY = math.pi,
				frames = { { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 2 } },
			},
			{
				name = "Быть надруганным 8",
				emote = "Team USA Breaking Emote",
				waitInit = .15,
				pct = 15,
				spd = 0,
				marker = "WhatNigga",
				rotY = -math.pi / 2,
				frames = { { -2, 0, 0 }, { -3, 0, 1 }, { -4, 0, 2 } },
			},
			{
				name = "Быть надруганным 9",
				emote = "Olympic Dismount",
				waitInit = .15,
				pct = 15,
				spd = 0,
				marker = "WhatNigga4",
				rotY = math.pi,
				frames = { { 0, 0, 0 }, { 0, 0, 1 }, { 0, 0, 2 } },
			},
			{
				name = "Быть надруганным 10",
				emote = "Olympic Dismount",
				waitInit = .15,
				pct = 28,
				spd = 0,
				marker = "WhatNigga5",
				rotY = math.pi,
				frames = { { 0, 0, 1 }, { 0, 0, 2 }, { 0, 0, 3 } },
			},
			{
				name = "Быть надруганным 11",
				emote = "Olympic Dismount",
				waitInit = .15,
				pct = 27,
				spd = 0,
				marker = "WhatNigga6",
				rotY = math.pi,
				frames = { { 0, -1, 1 }, { 0, -1, 2 }, { 0, -1, 3 } },
			},
			{
				name = "Быть надруганным 12",
				emote = "TMNT Dance",
				waitInit = .15,
				pct = 70,
				spd = 0,
				marker = "WhatNigga7",
				frames = { { 0, 0, -1 }, { 0, 0, -2 }, { 0, 0, -3 } },
			},
			{
				name = "Быть надруганным 13",
				emote = "Team USA Breaking Emote",
				waitInit = .15,
				pct = 45,
				spd = 0,
				marker = "WhatNigga3",
				rotY = math.pi,
				frames = { { 1, 0, 1 }, { 1, 0, 2 }, { 1, 0, 3 } },
			},
			{
				name = "Шлепнуть по заднице",
				emote = "Beauty Touchdown",
				tp = -1,
				marker = "What11",
				frames = { { -2, 0, 2 }, { -2, 0, 3 }, { -2, 0, 4 } },
				stepTP = { nil, -1, nil },
			},
			{
				name = "Минет",
				emote = "Gem",
				tp = 8,
				spd = 0,
				marker = "What12",
				rotY = math.pi,
				frames = { { 0, 0, 2 }, { 0, 0, 3 }, { 0, 0, 4 } },
			},
			{
				name = "Преследовать",
				emote = "Gem",
				tp = 8,
				spd = 0,
				marker = "What45",
				stalk = true,
			},
		}
	local v290, v291, v292 = ipairs(v289)
	for k, v in v290, v291, v292 do
		TrollTab:CreateToggle({ Name = v.name, CurrentValue = false, Callback = function(p1)
				Settings.RapePlayer = p1
				v285 = v285 + 1
				local v293 = v285
				local Lighting2 = game:GetService("Lighting")
				if p1 then
					if not Settings.Player or (not Settings.Player.Parent or not Settings.Player.Character) then
						notifyError("Ошибка!", "Игрок не найден! Выберите игрока в списке выше.")
					end
					Settings.PlayAlways = true
					Settings.Time = true
					local v294 = v86(v.emote)
					v79()
					v84(v294)
					if v.waitInit then
						task.wait(v.waitInit)
					end
					if not Settings.RapePlayer or (v285 ~= v293 or MOPSI.unloaded) then
						return
					end
					v288(v.tp, v.pct, v.spd)
					local _lhs139 = Lighting2:FindFirstChild(v.marker) or Instance.new("Part", Lighting2)
					_lhs139.Name = v.marker
					local v295 = v.rotY and CFrame.Angles(0, v.rotY, 0) or CFrame.new()
					task.spawn(function()
						while Settings.RapePlayer and ((v285 == v293 and not MOPSI.unloaded)) do
							local char = LP.Character
							local v296 = char and char:FindFirstChildOfClass("Humanoid")
							if v296 and v296.Sit then
								v296.Sit = false
							end
							local v297 = Settings.Player
							local v298 = v297 and ((v297.Parent and v297.Character))
							local v299 = char and char:FindFirstChild("HumanoidRootPart")
							local v300 = v298 and v298:FindFirstChild("HumanoidRootPart")
							if v299 and v300 then
								if v299.Position.Y < v300.Position.Y then
									if not v286 or not v286.Parent then
										v286 = Instance.new("Part")
										local v302 = v286
										v302.Size = Vector3.new(5, .1, 5)
										v286.Transparency = 1
										v286.Anchored = true
										v286.Parent = Workspace
									end
									local v301 = v286
									local pos = v300.Position
									v301.Position = pos + Vector3.new(0, 2, 0)
								else
									v287()
								end
								if v.stalk then
									local v301 = v299.Position - v300.Position
									local v302 = v301.Magnitude > .01 and v301.Unit or Vector3.new(0, 0, 1)
									v299.CFrame = CFrame.new(v300.Position + v302 * 3, v300.Position)
								else
									local v301, v302, v303 = ipairs(v.frames)
									for k2, v304 in v301, v302, v303 do
										if not Settings.RapePlayer or (v285 ~= v293 or MOPSI.unloaded) then
											break
										end
										if not v299.Parent or not v300.Parent then
											break
										end
										local v305 = v.stepTP
										if v305 then
											local v307 = nil
											v305 = v.stepTP[k2] ~= v307
										end
										if v305 then
											local v307 = nil
											local v308 = nil
											v288(v.stepTP[k2], v307, v308)
										end
										v305 = v299
										local v306 = v300.CFrame * v295
										v305.CFrame = v306 * CFrame.new(v304[1], v304[2], v304[3])
										if k2 < #v.frames then
											task.wait(.15)
										end
									end
									if v.endPct then
										local v304 = nil
										local v305 = nil
										v288(v304, v.endPct, v305)
									end
								end
							else
								v287()
							end
							task.wait(v.stalk and .01 or .01)
						end
						if v285 == v293 then
							v287()
						end
					end)
				else
					v287()
					local v294 = Lighting2:FindFirstChild(v.marker)
					if v294 then
						v294:Destroy()
					end
					Settings.PlayAlways = false
					v78()
					v79()
				end
			end })
	end
end
-- ============================================================
-- Вкладка: Визуал
-- ============================================================

local VisualTab = WindowAPI:CreateTab("Визуал")
local MovementTab = WindowAPI:CreateTab("Движение")
local AnimTab = WindowAPI:CreateTab("Анимации")
VisualTab:CreateSection("ESP и хитбоксы")
VisualTab:CreateToggle({ Name = "Включить ESP", CurrentValue = Settings.ESP, Callback = function(p1)
		Settings.ESP = p1
		UpdateFile()
	end })
VisualTab:CreateToggle({ Name = "Включить ESP2 (Хитбоксы)", CurrentValue = Settings.ESP2, Callback = function(p1)
		Settings.ESP2 = p1
		if not p1 then
			MOPSI.restoreESP2()
		end
		UpdateFile()
	end })
VisualTab:CreateToggle({ Name = "Отображать имена", CurrentValue = Settings.ESP_Names, Callback = function(p1)
		Settings.ESP_Names = p1
		UpdateFile()
	end })
VisualTab:CreateToggle({ Name = "Отображать здоровье", CurrentValue = Settings.ESP_Health, Callback = function(p1)
		Settings.ESP_Health = p1
		UpdateFile()
	end })
VisualTab:CreateSlider({
	Name = "Цвет ESP (HUE)",
	Range = { 0, 100 },
	CurrentValue = ((Settings.ESPHue or 0)) * 100,
	Increment = 1,
	IsHue = true,
	Callback = function(p1)
		Settings.ESPHue = p1 / 100
		UpdateFile()
	end,
})
VisualTab:CreateSection("Прицел (Crosshair)")
VisualTab:CreateToggle({ Name = "Включить Crosshair", CurrentValue = Settings.Crosshair, Callback = function(p1)
		Settings.Crosshair = p1
		v28()
		UpdateFile()
	end })
VisualTab:CreateSlider({
	Name = "Цвет Crosshair (HUE)",
	Range = { 0, 100 },
	CurrentValue = ((Settings.CrosshairHue or 0)) * 100,
	Increment = 1,
	IsHue = true,
	Callback = function(p1)
		Settings.CrosshairHue = p1 / 100
		v28()
		UpdateFile()
	end,
})
local slider3 = VisualTab:CreateSlider({
		Name = "Размер Crosshair",
		Range = { 1, 100 },
		CurrentValue = Settings.CrosshairSize or 10,
		Increment = 1,
		Callback = function(p1)
			Settings.CrosshairSize = p1
			v28()
			UpdateFile()
		end,
	})
VisualTab:CreateInput({
	Name = "Ввести размер Crosshair",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.CrosshairSize = v285
			v28()
			UpdateFile()
			slider3:Set(v285)
		end
	end,
})
VisualTab:CreateSection("Камера и графика")
local v164 = VisualTab.CreateSlider
local v165 = v164(VisualTab, {
		Name = "Угол обзора (FOV)",
		Range = { 1, 120 },
		Increment = 1,
		CurrentValue = (game:GetService("Workspace")).CurrentCamera.FieldOfView,
		Callback = function(p1)
			MOPSI.desiredFOV = p1
			Workspace.CurrentCamera.FieldOfView = p1
		end,
	})
VisualTab:CreateInput({
	Name = "Ввести FOV",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			MOPSI.desiredFOV = v285
			Workspace.CurrentCamera.FieldOfView = v285
			v165:Set(v285)
		end
	end,
})
if game.Players.LocalPlayer then
	MOPSI.zoomLevel = 0
	MOPSI.zoomConn = nil
	MOPSI.zoomBaseFOV = nil
	MOPSI.zoomActiveFP = false
	MOPSI.isFirstPerson = function()
		local cam = Workspace.CurrentCamera
		if not cam or cam.CameraType == Enum.CameraType.Scriptable then
			return false
		end
		if (cam.CFrame.Position - cam.Focus.Position).Magnitude <= 1.2 then
			return true
		end
		if LP.CameraMode == Enum.CameraMode.LockFirstPerson then
			return true
		end
		local char = MOPSI.getActiveCharacter()
		local head = char and char:FindFirstChild("Head")
		if head and (cam.CFrame.Position - head.Position).Magnitude <= 1.4 and head.LocalTransparencyModifier >= .5 then
			return true
		end
		return false
	end
	MOPSI.stopZoom = function()
		if MOPSI.zoomConn then
			MOPSI.zoomConn:Disconnect()
			MOPSI.zoomConn = nil
		end
		local cam = Workspace.CurrentCamera
		if cam and MOPSI.zoomActiveFP then
			cam.FieldOfView = MOPSI.desiredFOV or MOPSI.zoomBaseFOV or MOPSI.orig.FOV or 70
		end
		MOPSI.zoomActiveFP = false
		MOPSI.zoomBaseFOV = nil
	end
	MOPSI.applyZoomLevel = function(lvl)
		local z = math.clamp(tonumber(lvl) or 0, 0, 100)
		MOPSI.zoomLevel = z
		if z <= 0 then
			MOPSI.stopZoom()
			return
		end
		local cam0 = Workspace.CurrentCamera
		if not MOPSI.zoomBaseFOV and cam0 and not MOPSI.zoomActiveFP then
			MOPSI.zoomBaseFOV = MOPSI.desiredFOV or MOPSI.flyBaseFOV or cam0.FieldOfView or MOPSI.orig.FOV or 70
		end
		if not MOPSI.zoomConn then
			MOPSI.zoomConn = RunService.RenderStepped:Connect(function(dt)
				if MOPSI.unloaded or (MOPSI.zoomLevel or 0) <= 0 then
					MOPSI.stopZoom()
					return
				end
				local cam = Workspace.CurrentCamera
				if not cam then
					return
				end
				local baseFOV = MOPSI.desiredFOV or MOPSI.zoomBaseFOV or MOPSI.orig.FOV or 70
				if MOPSI.isFirstPerson() then
					local targetFOV = math.clamp(baseFOV - (baseFOV - 6) * (MOPSI.zoomLevel / 100), 4, 120)
					cam.FieldOfView = cam.FieldOfView + (targetFOV - cam.FieldOfView) * math.clamp((dt or .016) * 14, 0, 1)
					MOPSI.zoomActiveFP = true
				elseif MOPSI.zoomActiveFP then
					cam.FieldOfView = baseFOV
					MOPSI.zoomActiveFP = false
				end
			end)
		end
	end
	MOPSI.addCleanup(MOPSI.stopZoom)
	local slider13 = VisualTab:CreateSlider({
			Name = "Зум",
			Range = { 0, 100 },
			Increment = 1,
			CurrentValue = 0,
			Callback = function(p1)
				MOPSI.applyZoomLevel(p1)
			end,
		})
	VisualTab:CreateInput({
		Name = "Ввести Зум",
		PlaceholderText = "Число",
		RemoveTextAfterFocusLost = true,
		Callback = function(p1)
			local v285 = tonumber(p1)
			if v285 then
				local clamped = math.clamp(v285, 0, 100)
				MOPSI.applyZoomLevel(clamped)
				slider13:Set(clamped)
			end
		end,
	})
end
if setfpscap then
	local slider13 = VisualTab:CreateSlider({
			Name = "FPS",
			Range = { 0, 240 },
			Increment = 1,
			CurrentValue = 60,
			Callback = function(p1)
				setfpscap(p1)
			end,
		})
	VisualTab:CreateInput({
		Name = "Ввести FPS",
		PlaceholderText = "Число",
		RemoveTextAfterFocusLost = true,
		Callback = function(p1)
			local v285 = tonumber(p1)
			if v285 then
				setfpscap(v285)
				slider13:Set(v285)
			end
		end,
	})
end
local v166 = nil
local function v167(p1)
	if v166 then
		v166:Disconnect()
		local v285 = nil
		v166 = v285
	end
	local nigga = game.Lighting:FindFirstChild("nigga")
	if nigga then
		nigga:Destroy()
	end
	if p1 then
		game.Lighting.ClockTime = MOPSI.orig.ClockTime or 14
	end
end
local function v168()
	v167(false)
	local _lhs38 = game.Lighting:FindFirstChild("nigga") or Instance.new("Part", game.Lighting)
	_lhs38.Name = "nigga"
	game.Lighting.ClockTime = 0
	v166 = (game.Lighting:GetPropertyChangedSignal("ClockTime")):Connect(function()
			if Settings.Day and ((not MOPSI.unloaded and game.Lighting.ClockTime ~= 0)) then
				game.Lighting.ClockTime = 0
			end
		end)
end
VisualTab:CreateToggle({ Name = "День/Ночь", CurrentValue = Settings.Day or false, Callback = function(p1)
		Settings.Day = p1
		if p1 then
			v168()
		else
			v167(true)
		end
		UpdateFile()
	end })
if Settings.Day then
	v168()
end
MOPSI.addCleanup(function()
	v167(false)
end)
VisualTab:CreateToggle({ Name = "Full Bright (Яркий свет)", CurrentValue = false, Callback = function(p1)
		if p1 then
			(getgenv()).FullBright = true
			task.spawn(function()
				while (getgenv()).FullBright and not MOPSI.unloaded do
					local v285 = game.Lighting
					v285.Ambient = Color3.fromRGB(255, 255, 255)
					local v286 = game.Lighting
					v286.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
					game.Lighting.Brightness = 2
					game.Lighting.FogEnd = 9000000000
					task.wait(1)
				end
			end)
		else
			(getgenv()).FullBright = false
			game.Lighting.Ambient = MOPSI.orig.Ambient or Color3.fromRGB(127, 127, 127)
			game.Lighting.OutdoorAmbient = MOPSI.orig.OutdoorAmbient or Color3.fromRGB(127, 127, 127)
			game.Lighting.Brightness = MOPSI.orig.Brightness or 1
			game.Lighting.FogEnd = MOPSI.orig.FogEnd or 100000
		end
	end })
local v169 = nil
local function v170(p1)
	if p1:IsA("BasePart") and not ((p1.Parent and p1.Parent:FindFirstChild("Humanoid"))) then
		local v285 = nil
		if MOPSI.xraySaved[p1] == v285 then
			v285 = MOPSI.xraySaved
			v285[p1] = p1.LocalTransparencyModifier
		end
		v285 = "LocalTransparencyModifier"
		p1[v285] = .5
	end
end
local function v171()
	if v169 then
		v169:Disconnect()
		local v285 = nil
		v169 = v285
	end
	MOPSI.restoreXray()
end
local function v172()
	v171()
	local v285 = ipairs
	local v286, v287, v288 = v285(Workspace:GetDescendants())
	for k, v in v286, v287, v288 do
		v170(v)
	end
	v169 = Workspace.DescendantAdded:Connect(function(p1)
			if Settings.Xray and not MOPSI.unloaded then
				v170(p1)
			end
		end)
end
VisualTab:CreateToggle({ Name = "X-ray", CurrentValue = Settings.Xray, Callback = function(p1)
		Settings.Xray = p1
		if p1 then
			v172()
		else
			v171()
		end
		UpdateFile()
	end })
if Settings.Xray then
	v172()
end
MOPSI.addCleanup(v171)
VisualTab:CreateSection("Гироскоп (BETA)")
VisualTab:CreateToggle({ Name = "Включить гироскоп (BETA)", CurrentValue = Settings.Gyroscope or false, Callback = function(p1)
		Settings.Gyroscope = p1
		if p1 and not (game:GetService("UserInputService")).GyroscopeEnabled then
			notifyError("Гироскоп", "Датчик гироскопа недоступен на этом устройстве")
		end
		UpdateFile()
	end })
local slider4 = VisualTab:CreateSlider({
		Name = "Чувствительность гироскопа",
		Range = { 1, 100 },
		Increment = 1,
		CurrentValue = Settings.GyroSensitivity or 15,
		Callback = function(p1)
			Settings.GyroSensitivity = p1
			UpdateFile()
		end,
	})
VisualTab:CreateInput({
	Name = "Ввести чувствительность гироскопа",
	PlaceholderText = "Число (1-100)",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.GyroSensitivity = v285
			UpdateFile()
			slider4:Set(v285)
		end
	end,
})
VisualTab:CreateToggle({ Name = "Инвертировать ось X (горизонт)", CurrentValue = Settings.GyroInvertX or false, Callback = function(p1)
		Settings.GyroInvertX = p1
		UpdateFile()
	end })
VisualTab:CreateToggle({ Name = "Инвертировать ось Y (вертикаль)", CurrentValue = Settings.GyroInvertY or false, Callback = function(p1)
		Settings.GyroInvertY = p1
		UpdateFile()
	end })
VisualTab:CreateSection("Выдача предметов")
local v173 = ""
local dropdown = VisualTab:CreateDropdown({ Name = "Список предметов", Options = {}, Callback = function(p1)
			v41(v42[p1[1]])
		end })
VisualTab:CreateInput({ Name = "Поиск предмета", PlaceholderText = "Название предмета", Callback = function(p1)
		v173 = p1
		local v285 = dropdown
		local v286 = dropdown.Refresh
		v286(v285, v43(v173), true)
	end })
VisualTab:CreateButton({ Name = "Обновить список предметов", Callback = function()
		local v285 = dropdown
		local v286 = dropdown.Refresh
		v286(v285, v43(v173), true)
	end })
VisualTab:CreateButton({ Name = "Выдать всё (ReplicatedStorage)", Callback = function()
		local v285 = pairs
		local v286, v287, v288 = v285(game.ReplicatedStorage:GetDescendants())
		for k, v in v286, v287, v288 do
			if v:IsA("Tool") or v:IsA("HopperBin") then
				v41(v)
			end
		end
	end })
VisualTab:CreateSection("Спам в чат")
local function v174(p1)
	if (game:GetService("TextChatService")).ChatVersion == Enum.ChatVersion.TextChatService then
		local rBXGeneral = (game:GetService("TextChatService")):FindFirstChild("RBXGeneral", true)
		if rBXGeneral and rBXGeneral:IsA("TextChannel") then
			rBXGeneral:SendAsync(p1)
		end
	else
		local defaultChatSystemChatEvents = (game:GetService("ReplicatedStorage")):FindFirstChild("DefaultChatSystemChatEvents")
		if defaultChatSystemChatEvents and defaultChatSystemChatEvents:FindFirstChild("SayMessageRequest") then
			defaultChatSystemChatEvents.SayMessageRequest:FireServer(p1, "All")
		end
	end
end
local v175 = 0
local function v176()
	v175 = v175 + 1
	local v285 = v175
	task.spawn(function()
		while Settings.ChatSpam and ((v175 == v285 and not MOPSI.unloaded)) do
			pcall(v174, Settings.SpamMessage or "MOPSI-Hub")
			local v286 = math.max(0, ((Settings.SpamDelay or 1000)) / 1000)
			if v286 <= .25 then
				task.wait(v286)
			else
				local v287 = 0
				while Settings.ChatSpam and ((v175 == v285 and ((not MOPSI.unloaded and v287 < v286)))) do
					v287 = v287 + task.wait(.2)
				end
			end
		end
	end)
end
VisualTab:CreateToggle({ Name = "Включить спам", CurrentValue = Settings.ChatSpam, Callback = function(p1)
		Settings.ChatSpam = p1
		v175 = v175 + 1
		if p1 then
			v176()
		end
		UpdateFile()
	end })
if Settings.ChatSpam then
	v176()
end
VisualTab:CreateInput({ Name = "Сообщение для спама", PlaceholderText = "Текст для спама", Callback = function(p1)
		Settings.SpamMessage = p1
		UpdateFile()
	end })
local slider5 = VisualTab:CreateSlider({
		Name = "Задержка (Мс)",
		Range = { 0, 10000 },
		Increment = 100,
		CurrentValue = Settings.SpamDelay or 1000,
		Callback = function(p1)
			Settings.SpamDelay = p1
			UpdateFile()
		end,
	})
VisualTab:CreateInput({
	Name = "Ввести задержку (Мс)",
	PlaceholderText = "Любое число (мс)",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 and v285 >= 0 then
			Settings.SpamDelay = v285
			UpdateFile()
			slider5:Set(v285)
			local v286 = notifySuccess
			v286("Задержка спама", "Установлено: " .. (tostring(v285) .. " мс"))
		end
	end,
})
MovementTab:CreateSection("Параметры персонажа")
local slider6 = MovementTab:CreateSlider({
		Name = "Скорость ходьбы",
		Range = { 0, 200 },
		Increment = 1,
		CurrentValue = Settings.WalkSpeed or 16,
		Callback = function(p1)
			Settings.WalkSpeed = p1
			local char = MOPSI.getActiveCharacter()
			if char and char:FindFirstChildOfClass("Humanoid") then
				char:FindFirstChildOfClass("Humanoid").WalkSpeed = p1
			end
			UpdateFile()
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести скорость ходьбы",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.WalkSpeed = v285
			local char = MOPSI.getActiveCharacter()
			if char and char:FindFirstChildOfClass("Humanoid") then
				char:FindFirstChildOfClass("Humanoid").WalkSpeed = v285
			end
			UpdateFile()
			slider6:Set(v285)
		end
	end,
})
local slider7 = MovementTab:CreateSlider({
		Name = "Сила прыжка",
		Range = { 0, 250 },
		Increment = 1,
		CurrentValue = Settings.JumpPower or 50,
		Callback = function(p1)
			Settings.JumpPower = p1
			local char = MOPSI.getActiveCharacter()
			if char and char:FindFirstChildOfClass("Humanoid") then
				char:FindFirstChildOfClass("Humanoid").JumpPower = p1
			end
			UpdateFile()
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести силу прыжка",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.JumpPower = v285
			local char = MOPSI.getActiveCharacter()
			if char and char:FindFirstChildOfClass("Humanoid") then
				char:FindFirstChildOfClass("Humanoid").JumpPower = v285
			end
			UpdateFile()
			slider7:Set(v285)
		end
	end,
})
local v177 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
if v177 then
	if Settings.WalkSpeed then
		v177.WalkSpeed = Settings.WalkSpeed
	end
	if Settings.JumpPower then
		v177.JumpPower = Settings.JumpPower
	end
end
local slider8 = MovementTab:CreateSlider({
		Name = "Гравитация",
		Range = { 0, 300 },
		Increment = 1,
		CurrentValue = 196,
		Callback = function(p1)
			local val = p1 > 196 and -p1 or p1
			MOPSI.desiredGravity = val
			Workspace.Gravity = val
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести гравитацию",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			local val = v285 > 196 and -v285 or v285
			MOPSI.desiredGravity = val
			Workspace.Gravity = val
			slider8:Set(v285)
		end
	end,
})
local v178 = MovementTab.CreateSlider
local v179 = v178(MovementTab, {
		Name = "Высота бедер",
		Range = { 0, 50 },
		Increment = 1,
		CurrentValue = (game:GetService("Players")).LocalPlayer.Character and (((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and (game:GetService("Players")).LocalPlayer.Character.Humanoid.HipHeight)) or 0,
		Callback = function(p1)
			MOPSI.desiredHipHeight = p1
			local char = MOPSI.getActiveCharacter()
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.HipHeight = p1
			end
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести высоту бедер",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			MOPSI.desiredHipHeight = v285
			local char = MOPSI.getActiveCharacter()
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.HipHeight = v285
			end
			v179:Set(v285)
		end
	end,
})
MovementTab:CreateToggle({ Name = "Sit", CurrentValue = false, Callback = function(p1)
		MOPSI.desiredSit = p1
		local char = MOPSI.getActiveCharacter()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Sit = p1
		end
	end })
MovementTab:CreateButton({ Name = "Reset", Callback = function()
		local char = LP.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local head = char:FindFirstChild("Head")
		if hum then
			hum.Health = 0
		elseif head then
			local v285 = nil
			head.Parent = v285
		end
	end })
MovementTab:CreateSection("Полёт и коллизия")
local v180 = nil
local v181 = nil
local v182 = nil
local v183 = nil
local v184 = nil
local v185 = false
local v186 = nil
local v187 = nil
local function v188()
	if v182 then
		v182:Destroy()
		local v285 = nil
		v182 = v285
	end
	if v183 then
		v183:Destroy()
		local v285 = nil
		v183 = v285
	end
	if v187 then
		v187:Disconnect()
		local v285 = nil
		v187 = v285
	end
	if v186 then
		v186:Disconnect()
		local v285 = nil
		v186 = v285
	end
end
local v189 = function()
		v185 = false
		if v181 and v181.Parent then
			v181.PlatformStand = false
		end
		v188()
		local cam = Workspace.CurrentCamera
		if cam and MOPSI.flyBaseFOV then
			cam.FieldOfView = MOPSI.desiredFOV or MOPSI.flyBaseFOV
		end
		MOPSI.flyBaseFOV = nil
		local char = MOPSI.getActiveCharacter()
		local v285 = char and char:FindFirstChildOfClass("Humanoid")
		if v285 then
			v285.PlatformStand = false
		end
		local realChar = LP.Character
		local realHum = realChar and realChar:FindFirstChildOfClass("Humanoid")
		if realHum then
			realHum.PlatformStand = false
		end
		v180 = nil
		v181 = nil
		local niggaFly = (game:GetService("Lighting")):FindFirstChild("NiggaFly")
		if niggaFly then
			niggaFly:Destroy()
		end
	end
MOPSI.addCleanup(v189)
local v190 = function()
		local char = MOPSI.getActiveCharacter()
		if not char or v185 then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or (not hrp or hum.Health <= 0) then
			return
		end
		v188()
		v180 = char
		v181 = hum
		v181.PlatformStand = true
		v184 = Workspace.CurrentCamera
		MOPSI.flyBaseFOV = (v184 and v184.FieldOfView) or MOPSI.desiredFOV or MOPSI.orig.FOV or 70
		v182 = Instance.new("BodyVelocity")
		local v285 = v182
		v285.Velocity = Vector3.new(0, 0, 0)
		local v286 = v182
		v286.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		v182.P = 1250
		v182.Parent = hrp
		v183 = Instance.new("BodyAngularVelocity")
		local v287 = v183
		v287.AngularVelocity = Vector3.new(0, 0, 0)
		local v288 = v183
		v288.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		v183.P = 1250
		v183.Parent = hrp
		v185 = true
		local smoothVel = Vector3.zero
		local smoothRot = hrp.CFrame.Rotation
		local lastCamYaw = nil
		local smoothTurnRoll = 0
		local currentFOV = MOPSI.flyBaseFOV
		local flyElapsed = 0
		v186 = v181.Died:Connect(function()
				v189()
			end)
		v187 = (game:GetService("RunService")).Heartbeat:Connect(function(dt)
				if not v185 or (not v180 or (not v180.Parent or (not v181 or (v181.Health <= 0 or (not v182 or not v182.Parent))))) then
					return
				end
				local step = math.clamp(dt or .016, .001, .1)
				flyElapsed = flyElapsed + step
				local hrp2 = v180:FindFirstChild("HumanoidRootPart")
				local cam = Workspace.CurrentCamera or v184
				if not hrp2 or not cam then
					return
				end
				local cf = cam.CFrame
				local moveDir = v181.MoveDirection
				if moveDir.Magnitude == 0 and MOPSI.getInvisClone() and LP.Character then
					local realHum = LP.Character:FindFirstChildOfClass("Humanoid")
					if realHum then
						moveDir = realHum.MoveDirection
					end
				end
				local flySpeed = tonumber(Settings.FlySpeed) or 50
				local desiredVel = Vector3.zero
				if moveDir.Magnitude > .01 then
					local localInput = cf:VectorToObjectSpace(moveDir)
					local moveVec = cf.LookVector * (-localInput.Z) + cf.RightVector * localInput.X
					if moveVec.Magnitude > .001 then
						desiredVel = moveVec.Unit * (flySpeed * math.min(moveDir.Magnitude, 1))
					end
				end
				local accelRate = desiredVel.Magnitude > 1 and 10 or 7
				smoothVel = smoothVel:Lerp(desiredVel, math.clamp(step * accelRate, 0, 1))
				local idleFactor = 1 - math.clamp(smoothVel.Magnitude / math.max(flySpeed * .35, 1), 0, 1)
				local hoverBob = Vector3.new(0, math.sin(flyElapsed * 2.2) * 1.15 * idleFactor + .08, 0)
				v182.Velocity = smoothVel + hoverBob
				local _, camYaw, _ = cf:ToEulerAnglesYXZ()
				local rawTurnDelta = 0
				if lastCamYaw then
					rawTurnDelta = ((camYaw - lastCamYaw + math.pi) % (math.pi * 2)) - math.pi
				end
				lastCamYaw = camYaw
				local targetTurnRoll = math.clamp((rawTurnDelta / step) * .055, -math.rad(16), math.rad(16))
				smoothTurnRoll = smoothTurnRoll + (targetTurnRoll - smoothTurnRoll) * math.clamp(step * 8, 0, 1)
				if not Settings.Spin then
					local localVel = cf:VectorToObjectSpace(smoothVel)
					local normSpeed = math.max(flySpeed, 1)
					local fwdFrac = math.clamp(-localVel.Z / normSpeed, -1.2, 1.2)
					local sideFrac = math.clamp(localVel.X / normSpeed, -1.2, 1.2)
					local speedBonus = math.clamp(smoothVel.Magnitude / 90, 0, 1)
					local tiltPitch = -fwdFrac * math.rad(18 + 16 * speedBonus)
					local tiltRoll = -sideFrac * math.rad(20 + 10 * speedBonus) + smoothTurnRoll
					local swayPitch = math.sin(flyElapsed * 1.8) * math.rad(2.5) * (.35 + .65 * idleFactor)
					local swayRoll = math.cos(flyElapsed * 1.35) * math.rad(3.2) * (.35 + .65 * idleFactor)
					local swayYaw = math.sin(flyElapsed * .95) * math.rad(1.4) * idleFactor
					local targetRot = cf.Rotation * CFrame.Angles(tiltPitch + swayPitch, swayYaw, tiltRoll + swayRoll)
					smoothRot = smoothRot:Lerp(targetRot, math.clamp(step * 10, 0, 1))
					hrp2.CFrame = CFrame.new(hrp2.Position) * smoothRot
				end
				local baseFOV = MOPSI.desiredFOV or MOPSI.flyBaseFOV or 70
				local fovBoost = math.clamp(smoothVel.Magnitude * .13, 0, 18)
				local targetFOV = math.clamp(baseFOV + fovBoost, 1, 120)
				currentFOV = currentFOV + (targetFOV - currentFOV) * math.clamp(step * 6.5, 0, 1)
				if not ((MOPSI.zoomLevel or 0) > 0 and MOPSI.isFirstPerson and MOPSI.isFirstPerson()) then
					cam.FieldOfView = currentFOV
				end
			end)
	end
MOPSI.refreshFly = function()
	if Fly and not MOPSI.unloaded then
		v189()
		local char = MOPSI.getActiveCharacter()
		local head = char and char:FindFirstChild("Head")
		if head and getconnections then
			pcall(function()
				for _, conn in ipairs(getconnections(head.ChildAdded)) do
					conn:Disable()
				end
			end)
		end
		local nf = Instance.new("Part", game:GetService("Lighting"))
		nf.Name = "NiggaFly"
		v190()
	end
end
local v191 = function(p1)
		local v285 = p1 * ((((Settings.FlySpeed or 50)) / p1.Magnitude))
		return v285
	end
MovementTab:CreateToggle({ Name = "Fly", CurrentValue = false, Callback = function(p1)
		Fly = p1
		if Fly == true then
			local v285 = Instance.new
			local v286 = v285("Part", game:GetService("Lighting"))
			v286.Name = "NiggaFly"
			local char = MOPSI.getActiveCharacter()
			local v287 = char and char:FindFirstChild("Head")
			if v287 and getconnections then
				pcall(function()
					local v288 = next
					local v289, v290 = getconnections(v287.ChildAdded)
					for k, v in v288, v289, v290 do
						v:Disable()
					end
				end)
			end
			v190()
		else
			v189()
		end
	end })
local slider9 = MovementTab:CreateSlider({
		Name = "Скорость полета",
		Range = { 0, 300 },
		Increment = 1,
		CurrentValue = 50,
		Callback = function(p1)
			Settings.FlySpeed = p1
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести скорость полета",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.FlySpeed = v285
			slider9:Set(v285)
		end
	end,
})
local v192 = nil
local function v193()
	local niggANOclip = (game:GetService("Lighting")):FindFirstChild("niggANOclip")
	if niggANOclip then
		niggANOclip:Destroy()
	end
	if v192 then
		v192:Disconnect()
		local v285 = nil
		v192 = v285
	end
	for _, targetChar in ipairs({ LP.Character, MOPSI.getInvisClone() }) do
		if targetChar then
			for _, v in ipairs(targetChar:GetChildren()) do
				if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
					v.CanCollide = true
				end
			end
		end
	end
end
local function v194()
	v193()
	local v285 = Instance.new;
	(v285("Part", game:GetService("Lighting"))).Name = "niggANOclip"
	v192 = RunService.Stepped:Connect(function()
			if not Settings.Noclip or MOPSI.unloaded then
				return
			end
			local char = MOPSI.getActiveCharacter()
			if char then
				local v286 = ipairs
				local v287, v288, v289 = v286(char:GetChildren())
				for k, v in v287, v288, v289 do
					if v:IsA("BasePart") and v.CanCollide then
						v.CanCollide = false
					end
				end
			end
		end)
end
MovementTab:CreateToggle({ Name = "Noclip", CurrentValue = Settings.Noclip or false, Callback = function(p1)
		Settings.Noclip = p1
		if p1 then
			v194()
		else
			v193()
		end
		UpdateFile()
	end })
if Settings.Noclip then
	v194()
end
MOPSI.addCleanup(v193)
local v195 = nil
local v196 = nil
local v197 = nil
local function v198()
	if v196 then
		v196:Disconnect()
		local v286 = nil
		v196 = v286
	end
	if v195 then
		pcall(function()
			v195:Destroy()
		end)
		local v286 = nil
		v195 = v286
	end
	local v285 = nil
	v197 = v285
end
local function v199()
	v198()
	local char = MOPSI.getActiveCharacter()
	local v285 = char and char:FindFirstChild("HumanoidRootPart")
	v195 = Instance.new("Part")
	v195.Transparency = 1
	v195.Name = "MOPSI_Platform"
	v195.Material = Enum.Material.Plastic
	local v286 = v195
	v286.Size = Vector3.new(300, 1, 300)
	v195.Anchored = true
	v195.CanCollide = true
	v195.Parent = Workspace
	if v285 then
		v197 = (v285.Position.Y - v285.Size.Y / 2) - v195.Size.Y / 2
		local v287 = v195
		v287.Position = Vector3.new(v285.Position.X, v197, v285.Position.Z)
	end
	v196 = RunService.Heartbeat:Connect(function()
			if not Settings.Platform or (MOPSI.unloaded or (not v195 or not v195.Parent)) then
				v198()
				return
			end
			local activeChar = MOPSI.getActiveCharacter()
			local v287 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
			if v287 then
				local v288 = nil
				if v197 == v288 then
					v288 = v287.Position
					v197 = (v288.Y - v287.Size.Y / 2) - v195.Size.Y / 2
				end
				v288 = v195
				v288.Position = Vector3.new(v287.Position.X, v197, v287.Position.Z)
			end
		end)
end
MovementTab:CreateToggle({ Name = "Platform", CurrentValue = Settings.Platform or false, Callback = function(p1)
		Settings.Platform = p1
		if p1 then
			v199()
		else
			v198()
		end
		UpdateFile()
	end })
if Settings.Platform then
	v199()
end
MOPSI.addCleanup(v198)
MovementTab:CreateSection("Свободная камера (FreeCam)")
local v200 = false
local v201 = nil
local v202 = 0
local v203 = 0
local v204 = nil
local v205 = nil
local v206 = nil
local v207 = nil
local v208 = nil
local v209 = nil
local v210 = nil
local v211 = nil
local function v212()
	v200 = false
	pcall(function()
		RunService:UnbindFromRenderStep("MOPSI_FreeCam")
	end)
	if v209 then
		v209:Disconnect()
		local v288 = nil
		v209 = v288
	end
	if v210 then
		v210:Disconnect()
		local v288 = nil
		v210 = v288
	end
	if v211 then
		v211:Disconnect()
		local v288 = nil
		v211 = v288
	end
	v204 = nil
	local char = LP.Character
	local v285 = char and char:FindFirstChildOfClass("Humanoid")
	local v286 = char and char:FindFirstChild("HumanoidRootPart")
	if v286 then
		v286.Anchored = v207 == true
	end
	if v285 then
		v285.WalkSpeed = Settings.WalkSpeed or (v205 or 16)
		v285.JumpPower = Settings.JumpPower or (v206 or 50)
	end
	local cam2 = Workspace.CurrentCamera
	if cam2 then
		cam2.CameraType = v208 or Enum.CameraType.Custom
		if v285 then
			cam2.CameraSubject = v285
		end
	end
	v205 = nil
	v206 = nil
	v207 = nil
	local v287 = nil
	v208 = v287
end
MOPSI.addCleanup(v212)
local function v213()
	local cam2 = Workspace.CurrentCamera
	if not cam2 then
		return
	end
	v200 = true
	v208 = cam2.CameraType
	v201 = cam2.CFrame
	local v285, v286 = v201:ToEulerAnglesYXZ()
	v203 = v286
	v202 = v285
	local char = LP.Character
	local v287 = char and char:FindFirstChildOfClass("Humanoid")
	local v288 = char and char:FindFirstChild("HumanoidRootPart")
	if v287 then
		v205 = v287.WalkSpeed
		v206 = v287.JumpPower
		v287.WalkSpeed = 0
		v287.JumpPower = 0
	end
	if v288 then
		v207 = v288.Anchored
		v288.Anchored = true
		pcall(function()
			v288.AssemblyLinearVelocity = Vector3.zero
			v288.AssemblyAngularVelocity = Vector3.zero
		end)
	end
	cam2.CameraType = Enum.CameraType.Scriptable
	v209 = UserInputService.InputBegan:Connect(function(p1, p2)
			if p2 or not v200 then
				return
			end
			if p1.UserInputType == Enum.UserInputType.Touch or p1.UserInputType == Enum.UserInputType.MouseButton2 then
				v204 = p1
			end
		end)
	v210 = UserInputService.InputChanged:Connect(function(p1)
			if not v200 then
				return
			end
			local v289 = p1 == v204
			if not v289 then
				local v290 = nil
				local v291 = v204 ~= v290
				if not v291 then
					v290 = "MouseBehavior"
					v291 = UserInputService[v290] == Enum.MouseBehavior.LockCenter
				end
				local v292 = v291
				if v292 then
					v290 = p1.UserInputType
					v292 = v290 == Enum.UserInputType.MouseMovement
				end
				v289 = v292
			end
			if v289 then
				local v290 = p1.Delta
				v203 = v203 - v290.X * .0045
				local v291 = math.clamp
				local v292 = v202 - v290.Y * .0045
				local v293 = -math.rad(85)
				v202 = v291(v292, v293, math.rad(85))
			end
		end)
	v211 = UserInputService.InputEnded:Connect(function(p1)
			if p1 == v204 then
				local v289 = nil
				v204 = v289
			end
		end)
	RunService:BindToRenderStep("MOPSI_FreeCam", Enum.RenderPriority.Camera.Value + 2, function(p1)
		if not v200 then
			return
		end
		local cam3 = Workspace.CurrentCamera
		if not cam3 then
			return
		end
		cam3.CameraType = Enum.CameraType.Scriptable
		local v289 = CFrame.fromEulerAnglesYXZ(v202, v203, 0)
		local v290 = Vector3.zero
		if not UserInputService:GetFocusedTextBox() then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then
				v290 = v290 + v289.LookVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then
				v290 = v290 - v289.LookVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then
				v290 = v290 + v289.RightVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then
				v290 = v290 - v289.RightVector
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then
				v290 = v290 + Vector3.new(0, 1, 0)
			end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
				v290 = v290 - Vector3.new(0, 1, 0)
			end
		end
		local v291 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if v291 and ((v291.MoveDirection.Magnitude > .01 and v290.Magnitude < .01)) then
			local v292 = (CFrame.Angles(0, v203, 0)):VectorToObjectSpace(v291.MoveDirection)
			v290 = (v290 + v289.RightVector * v292.X) + v289.LookVector * -v292.Z
		end
		if v290.Magnitude > 1 then
			v290 = v290.Unit
		end
		v201 = CFrame.new(v201.Position + (v290 * ((Settings.FreeCamSpeed or 60))) * p1) * v289
		cam3.CFrame = v201
	end)
end
MovementTab:CreateToggle({ Name = "FreeCam (Свободная камера)", CurrentValue = false, Callback = function(p1)
		if p1 then
			v213()
		else
			v212()
		end
	end })
local slider10 = MovementTab:CreateSlider({
		Name = "Скорость FreeCam",
		Range = { 5, 300 },
		Increment = 1,
		CurrentValue = Settings.FreeCamSpeed or 60,
		Callback = function(p1)
			Settings.FreeCamSpeed = p1
			UpdateFile()
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести скорость FreeCam",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 and v285 > 0 then
			Settings.FreeCamSpeed = v285
			UpdateFile()
			slider10:Set(v285)
		end
	end,
})
MovementTab:CreateSection("Защита и телепорт")
local v214 = nil
local v215 = 0
local v216 = nil
local function v217()
	if v216 then
		v216:Disconnect()
	end
	v216 = RunService.Heartbeat:Connect(function()
			if not Settings.AntiVoid or Settings.Invisible then
				return
			end
			local char = LP.Character
			local v285 = char and char:FindFirstChildOfClass("Humanoid")
			local v286 = char and char:FindFirstChild("HumanoidRootPart")
			if not char or (not v285 or (not v286 or v285.Health <= 0)) then
				return
			end
			local v287 = v286.AssemblyLinearVelocity and v286.AssemblyLinearVelocity.Magnitude or v286.Velocity.Magnitude
			local v288 = v286.AssemblyAngularVelocity and v286.AssemblyAngularVelocity.Magnitude or v286.RotVelocity.Magnitude
			local v289 = Workspace.FallenPartsDestroyHeight
			local v290 = ((type(v289) == "number" and ((v289 == v289 and v289)) or -500)) + 15
			if v285.FloorMaterial ~= Enum.Material.Air and ((v286.Position.Y > v290 + 10 and ((v287 < 90 and v288 < 25)))) then
				v214 = v286.CFrame
			end
			local v291 = math.max(165, ((Settings.WalkSpeed or 16)) * 2 + 50)
			local v292 = v286.Position.Y <= v290
			local v293 = not v185 and (((not Settings.WalkFling and ((not (getgenv()).LoopFlingAll and not Settings.AutoFarm)))) and ((v287 > v291 or not Settings.Spin and v288 > 45)))
			if ((v292 or v293)) and ((v214 and os.clock() - v215 > .35)) then
				v215 = os.clock()
				pcall(function()
					v286.AssemblyLinearVelocity = Vector3.zero
					v286.AssemblyAngularVelocity = Vector3.zero
					v286.Velocity = Vector3.zero
					v286.RotVelocity = Vector3.zero
				end)
				local v294 = v286
				local v295 = v214
				v294.CFrame = v295 + Vector3.new(0, 2, 0)
			end
		end)
end
MovementTab:CreateToggle({ Name = "Anti-Void (BETA)", CurrentValue = Settings.AntiVoid or false, Callback = function(p1)
		Settings.AntiVoid = p1
		if p1 then
			local char = LP.Character
			local v285 = char and char:FindFirstChild("HumanoidRootPart")
			local v286 = char and char:FindFirstChildOfClass("Humanoid")
			if v285 and ((v286 and v286.FloorMaterial ~= Enum.Material.Air)) then
				v214 = v285.CFrame
			end
			v217()
		elseif v216 then
			v216:Disconnect()
			local v285 = nil
			v216 = v285
		end
		UpdateFile()
	end })
if Settings.AntiVoid then
	v217()
end
MOPSI.addCleanup(function()
	if v216 then
		v216:Disconnect()
		local v285 = nil
		v216 = v285
	end
end)
local v218 = nil
local v219 = {}
local v220 = {}
local v221 = false
local function v222()
	local v285, v286, v287 = ipairs(v220)
	for k, v in v285, v286, v287 do
		if v then
			v:Disconnect()
		end
	end
	table.clear(v220)
	table.clear(v219)
end
local function v223(p1)
	if not p1 or v219[p1] then
		local v297 = v219[p1]
		return v297
	end
	local v285 = {}
	v219[p1] = v285
	local v286 = ipairs
	local v287, v288, v289 = v286(p1:GetDescendants())
	for k, v in v287, v288, v289 do
		if v:IsA("BasePart") then
			table.insert(v285, v)
		end
	end
	local v290 = table.insert
	local v291 = v220
	v290(v291, p1.DescendantAdded:Connect(function(p2)
		if p2:IsA("BasePart") and v219[p1] == v285 then
			table.insert(v285, p2)
		end
	end))
	local v292 = table.insert
	local v293 = v220
	v292(v293, p1.DescendantRemoving:Connect(function(p2)
		if v219[p1] == v285 then
			local v298 = #v285
			local v299 = 1
			local v300 = -1
			for i = v298, v299, v300 do
				if v285[i] == p2 then
					table.remove(v285, i)
					break
				end
			end
		end
		local v297 = nil
		MOPSI.antiFlingSaved[p2] = v297
	end))
	local v294 = table.insert
	local v295 = v220
	v294(v295, p1.AncestryChanged:Connect(function(p2, p3)
		if not p3 then
			local v297 = nil
			v219[p1] = v297
		end
	end))
	local v296 = v285
	return v296
end
local function v224(p1)
	local v285 = p1 and v219[p1]
	if not v285 then
		return
	end
	local v286 = 1
	local v287 = #v285
	local v288 = 1
	for i = v286, v287, v288 do
		local v289 = v285[i]
		local v290 = MOPSI.antiFlingSaved[v289]
		local v291 = nil
		if v290 ~= v291 then
			local v292 = v289
			if v292 then
				v291 = "Parent"
				v292 = v289[v291]
			end
			if v292 then
				pcall(function()
					v289.CanCollide = v290
				end)
			end
			v292 = MOPSI
			local v293 = nil
			v292.antiFlingSaved[v289] = v293
		end
	end
end
local function v225()
	if v218 then
		v218:Disconnect()
		local v285 = nil
		v218 = v285
	end
	v221 = false
	v222()
	MOPSI.restoreAntiFling()
end
local function v226()
	v225()
	local Players2 = game:GetService("Players")
	local v285 = table.insert
	local v286 = v220
	v285(v286, Players2.PlayerRemoving:Connect(function(p1)
		if p1.Character then
			v224(p1.Character)
			local v287 = nil
			v219[p1.Character] = v287
		end
	end))
	v218 = RunService.Stepped:Connect(function()
			if MOPSI.unloaded or not Settings.AntiFling then
				return
			end
			if Settings.WalkFling or (getgenv()).LoopFlingAll then
				if not v221 then
					v221 = true
					MOPSI.restoreAntiFling()
				end
				return
			end
			v221 = false
			local v287 = ipairs
			local v288, v289, v290 = v287(Players2:GetPlayers())
			for k, v in v288, v289, v290 do
				if v ~= LP and v.Character then
					if MOPSI.activeFlingTarget == v then
						v224(v.Character)
					else
						local v291 = v223(v.Character)
						local v292 = #v291
						local v293 = 1
						local v294 = -1
						for i = v292, v293, v294 do
							local v295 = v291[i]
							if not v295 or not v295.Parent then
								MOPSI.antiFlingSaved[v295] = nil
								table.remove(v291, i)
							else
								local v296 = nil
								if MOPSI.antiFlingSaved[v295] == v296 then
									v296 = MOPSI.antiFlingSaved
									v296[v295] = v295.CanCollide
								end
								v296 = "CanCollide"
								v295[v296] = false
								v295.Velocity = Vector3.zero
								v295.RotVelocity = Vector3.zero
								pcall(function()
									v295.AssemblyLinearVelocity = Vector3.zero
									v295.AssemblyAngularVelocity = Vector3.zero
								end)
							end
						end
					end
				end
			end
		end)
end
MovementTab:CreateToggle({ Name = "Anti-Fling (Анти-Флинг) (BETA)", CurrentValue = Settings.AntiFling, Callback = function(p1)
		Settings.AntiFling = p1
		if p1 then
			v226()
		else
			v225()
		end
		UpdateFile()
	end })
if Settings.AntiFling then
	v226()
end
MOPSI.addCleanup(v225)
local v227 = nil
MOPSI.antiKillConns = {}
MOPSI.antiKillGuarded = {}
MOPSI.antiKillGen = 0
MOPSI.watchAntiKillPart = function(part)
	if not part or MOPSI.antiKillGuarded[part] or not part:IsA("BasePart") then
		return
	end
	MOPSI.antiKillGuarded[part] = true
	table.insert(MOPSI.antiKillConns, part:GetPropertyChangedSignal("CanTouch"):Connect(function()
		if Settings.AntiKill and not MOPSI.unloaded and part.Parent and part.CanTouch then
			if MOPSI.antiKillSaved[part] == nil then
				MOPSI.antiKillSaved[part] = true
			end
			pcall(function()
				part.CanTouch = false
			end)
		end
	end))
end
local function v228(p1)
	if not p1 then
		return
	end
	if p1:IsA("BasePart") then
		if MOPSI.antiKillSaved[p1] == nil then
			MOPSI.antiKillSaved[p1] = p1.CanTouch
		end
		if p1.CanTouch then
			pcall(function()
				p1.CanTouch = false
			end)
		end
	elseif p1:IsA("TouchTransmitter") and p1.Parent and p1.Parent:IsA("BasePart") then
		local par = p1.Parent
		if MOPSI.antiKillSaved[par] == nil then
			MOPSI.antiKillSaved[par] = par.CanTouch
		end
		if par.CanTouch then
			pcall(function()
				par.CanTouch = false
			end)
		end
		MOPSI.watchAntiKillPart(par)
	end
end
local function v229()
	MOPSI.antiKillGen = (MOPSI.antiKillGen or 0) + 1
	if v227 then
		v227:Disconnect()
		local v285 = nil
		v227 = v285
	end
	for _, c in ipairs(MOPSI.antiKillConns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(MOPSI.antiKillConns)
	table.clear(MOPSI.antiKillGuarded)
	MOPSI.restoreAntiKill()
end
MOPSI.applyAntiKillToCharacter = function(char)
	if not char or not Settings.AntiKill or MOPSI.unloaded then
		return
	end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then
			v228(d)
			MOPSI.watchAntiKillPart(d)
		end
	end
	table.insert(MOPSI.antiKillConns, char.DescendantAdded:Connect(function(d)
		if Settings.AntiKill and not MOPSI.unloaded and d:IsA("BasePart") then
			v228(d)
			MOPSI.watchAntiKillPart(d)
		end
	end))
	task.delay(.25, function()
		if Settings.AntiKill and not MOPSI.unloaded and char.Parent then
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") and d.CanTouch then
					v228(d)
					MOPSI.watchAntiKillPart(d)
				end
			end
		end
	end)
end
local function v230()
	v229()
	local myGen = MOPSI.antiKillGen
	if LP.Character then
		MOPSI.applyAntiKillToCharacter(LP.Character)
	end
	table.insert(MOPSI.antiKillConns, LP.CharacterAdded:Connect(function(newChar)
		if Settings.AntiKill and not MOPSI.unloaded then
			MOPSI.applyAntiKillToCharacter(newChar)
		end
	end))
	table.insert(MOPSI.antiKillConns, RunService.Stepped:Connect(function()
		if not Settings.AntiKill or MOPSI.unloaded then
			return
		end
		local activeChar = MOPSI.getActiveCharacter()
		if activeChar then
			for _, d in ipairs(activeChar:GetChildren()) do
				if d:IsA("BasePart") and d.CanTouch then
					v228(d)
				end
			end
		end
	end))
	v227 = Workspace.DescendantAdded:Connect(function(p1)
			if Settings.AntiKill and not MOPSI.unloaded and p1:IsA("TouchTransmitter") then
				v228(p1)
				task.defer(function()
					if Settings.AntiKill and not MOPSI.unloaded and p1.Parent then
						v228(p1)
					end
				end)
			end
		end)
	task.spawn(function()
		local all = Workspace:GetDescendants()
		for i, v in ipairs(all) do
			if not Settings.AntiKill or MOPSI.antiKillGen ~= myGen or MOPSI.unloaded then
				return
			end
			if v:IsA("TouchTransmitter") then
				v228(v)
			end
			if i % 600 == 0 then
				task.wait()
			end
		end
	end)
end
MovementTab:CreateToggle({ Name = "AntiKill Parts", CurrentValue = Settings.AntiKill, Callback = function(p1)
		Settings.AntiKill = p1
		if p1 then
			v230()
		else
			v229()
		end
		UpdateFile()
	end })
if Settings.AntiKill then
	v230()
end
MOPSI.addCleanup(v229)
MovementTab:CreateToggle({ Name = "Click Teleport", CurrentValue = false, Callback = function(p1)
		Settings.ClickTeleport = p1
		if Settings.ClickTeleport then
			local v285 = Fluent_1
			local v286 = Fluent_1.Notify
			v286(v285, { Title = T("MOPSI-Hub - Успех"), Content = T("Клик-телепорт включен; CTRL + Клик (или тап на телефоне)"), Duration = 10 })
		end
	end })
MovementTab:CreateToggle({ Name = "Refresh", CurrentValue = Settings.Refresh or false, Callback = function(p1)
		Settings.Refresh = p1
		if Settings.Refresh then
			notifySuccess("When you reset your character, you'll respawn in the same position you", "died in.")
			local v285 = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			if v285 then
				Settings.DeathPosition = v285.CFrame
			end
		end
		UpdateFile()
	end })
MovementTab:CreateButton({ Name = "Skydive", Callback = function()
		local v285 = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if v285 then
			local cf = v285.CFrame
			v285.CFrame = cf + Vector3.new(0, 500, 0)
		end
	end })
MovementTab:CreateSection("Точки телепорта")
local v231 = tostring(game.PlaceId)
Settings.Waypoints = Settings.Waypoints or {}
Settings.Waypoints[v231] = Settings.Waypoints[v231] or {}
local v232 = Settings.Waypoints[v231]
local function v233()
	local v285 = {}
	local v286, v287, v288 = pairs(v232)
	for k, v in v286, v287, v288 do
		table.insert(v285, k)
	end
	table.sort(v285)
	local v289 = v285
	return v289
end
local function v234(p1)
	local v285 = p1 and v232[p1]
	if type(v285) ~= "table" or #v285 < 12 then
		notifyError("Ошибка", "Точка не найдена")
		return
	end
	local activeChar = MOPSI.getActiveCharacter()
	local v286 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
	if v286 then
		local v287 = CFrame.new
		v286.CFrame = v287(table.unpack(v285, 1, 12))
		local v288 = notifySuccess
		v288("Телепорт", "Перемещён к точке: " .. tostring(p1))
	end
end
local v235 = ""
local v236 = nil
MovementTab:CreateInput({ Name = "Название точки", PlaceholderText = "Пусто = авто (Точка 1...)", Callback = function(p1)
		v235 = p1 or ""
	end })
local v237 = MovementTab.CreateDropdown
local v238 = v237(MovementTab, { Name = "Сохранённые точки (Телепорт)", Options = v233(), Callback = function(p1)
			local v285 = p1[1]
			if v285 and v232[v285] then
				v236 = v285
				v234(v285)
			end
		end })
MovementTab:CreateButton({ Name = "Сохранить текущую позицию", Callback = function()
		local activeChar = MOPSI.getActiveCharacter()
		local v285 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
		if not v285 then
			notifyError("Ошибка", "Персонаж не найден")
			return
		end
		local v286 = v235:match("^%s*(.-)%s*$")
		if not v286 or v286 == "" then
			local v290 = T("Точка ")
			local v291 = 1
			while v232[v290  .. v291] do
				v291 = v291 + 1
			end
			v286 = v290  .. v291
		end
		local v287 = v232
		v287[v286] = { v285.CFrame:GetComponents() }
		v236 = v286
		UpdateFile()
		local v288 = v238
		local v289 = v238.Refresh
		v289(v288, v233())
		notifySuccess("Точка сохранена", v286)
	end })
MovementTab:CreateButton({ Name = "Телепортироваться к выбранной", Callback = function()
		if not v236 or not v232[v236] then
			notifyError("Ошибка", "Сначала выберите точку из списка")
			return
		end
		v234(v236)
	end })
MovementTab:CreateButton({ Name = "Удалить выбранную точку", Callback = function()
		if not v236 or not v232[v236] then
			notifyError("Ошибка", "Сначала выберите точку из списка")
			return
		end
		local v285 = v236
		v232[v285] = nil
		v236 = nil
		UpdateFile()
		local v286 = v238
		local v287 = v238.Refresh
		v287(v286, v233())
		notifySuccess("Точка удалена", v285)
	end })
MovementTab:CreateSection("Эффекты и трюки")
MovementTab:CreateToggle({ Name = "Infinite Jump", CurrentValue = false, Callback = function(p1)
		Settings.InfJump = p1
	end })
MovementTab:CreateToggle({ Name = "Frog Jump (Лягушка)", CurrentValue = Settings.FrogJump, Callback = function(p1)
		Settings.FrogJump = p1
		UpdateFile()
	end })
local slider11 = MovementTab:CreateSlider({
		Name = "Сила Лягушки",
		Range = { 0, 250 },
		Increment = 1,
		CurrentValue = Settings.FrogPower or 60,
		Callback = function(p1)
			Settings.FrogPower = p1
			UpdateFile()
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести силу лягушки",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.FrogPower = v285
			UpdateFile()
			slider11:Set(v285)
		end
	end,
})
local v239 = nil
local v240 = nil
local v241 = false
MOPSI.swimBV = nil
local function v242(keepState)
	v241 = false
	if not keepState then
		MOPSI.desiredSwim = false
	end
	if MOPSI.swimBV then
		pcall(function()
			MOPSI.swimBV:Destroy()
		end)
		MOPSI.swimBV = nil
	end
	if v240 then
		v240:Disconnect()
		local v286 = nil
		v240 = v286
	end
	if v239 then
		v239:Disconnect()
		local v286 = nil
		v239 = v286
	end
	local swimaaaaa = Workspace:FindFirstChild("Swimaaaaa")
	if swimaaaaa then
		swimaaaaa:Destroy()
	end
	if MOPSI.desiredGravity ~= nil then
		Workspace.Gravity = MOPSI.desiredGravity
	elseif MOPSI.orig.Gravity then
		Workspace.Gravity = MOPSI.orig.Gravity
	end
	for _, targetChar in ipairs({ LP.Character, MOPSI.getInvisClone() }) do
		local hum = targetChar and targetChar:FindFirstChildWhichIsA("Humanoid")
		local hrp = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
		if hrp then
			local oldBv = hrp:FindFirstChild("MOPSI_SwimBV")
			if oldBv then
				oldBv:Destroy()
			end
			hrp.Velocity = Vector3.zero
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end)
		end
		if hum then
			hum.AutoRotate = true
			local v286 = Enum.HumanoidStateType:GetEnumItems()
			for _, v in ipairs(v286) do
				if v ~= Enum.HumanoidStateType.None then
					pcall(function()
						hum:SetStateEnabled(v, true)
					end)
				end
			end
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end)
		end
	end
end
MOPSI.startAirSwim = function()
	local charInit = MOPSI.getActiveCharacter()
	local v285 = charInit and charInit:FindFirstChildWhichIsA("Humanoid")
	local hrpInit = charInit and charInit:FindFirstChild("HumanoidRootPart")
	if not v285 or not hrpInit or v285.Health <= 0 then
		return false
	end
	v242(true)
	v241 = true
	local part = Instance.new("Part", Workspace)
	part.Name = "Swimaaaaa"
	Workspace.Gravity = 0
	v285.AutoRotate = true
	MOPSI.swimBV = Instance.new("BodyVelocity")
	MOPSI.swimBV.Name = "MOPSI_SwimBV"
	MOPSI.swimBV.Velocity = Vector3.zero
	MOPSI.swimBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	MOPSI.swimBV.P = 1250
	MOPSI.swimBV.Parent = hrpInit
	v240 = v285.Died:Connect(function()
		v242(true)
	end)
	local v286 = Enum.HumanoidStateType:GetEnumItems()
	for _, v in ipairs(v286) do
		if v ~= Enum.HumanoidStateType.None and v ~= Enum.HumanoidStateType.Swimming then
			pcall(function()
				v285:SetStateEnabled(v, false)
			end)
		end
	end
	v285:ChangeState(Enum.HumanoidStateType.Swimming)
	v239 = RunService.Heartbeat:Connect(function()
			if not v241 or MOPSI.unloaded then
				v242(true)
				return
			end
			local char = MOPSI.getActiveCharacter()
			local v290 = char and char:FindFirstChildWhichIsA("Humanoid")
			local v291 = char and char:FindFirstChild("HumanoidRootPart")
			if not v290 or not v291 or v290.Health <= 0 then
				return
			end
			v290.AutoRotate = true
			if MOPSI.swimBV and MOPSI.swimBV.Parent ~= v291 then
				MOPSI.swimBV.Parent = v291
			end
			if v290:GetState() ~= Enum.HumanoidStateType.Swimming then
				pcall(function()
					v290:ChangeState(Enum.HumanoidStateType.Swimming)
				end)
			end
			local moveDir = v290.MoveDirection
			local isJumping = v290.Jump
			if MOPSI.getInvisClone() and LP.Character then
				local realHum = LP.Character:FindFirstChildOfClass("Humanoid")
				if realHum then
					if moveDir.Magnitude == 0 then
						moveDir = realHum.MoveDirection
					end
					isJumping = isJumping or realHum.Jump
				end
			end
			local speed = math.max(tonumber(Settings.WalkSpeed) or 16, v290.WalkSpeed or 16, 16)
			local targetVel = Vector3.zero
			if moveDir.Magnitude > .02 then
				local dir3D = moveDir
				local cam = Workspace.CurrentCamera
				if cam then
					local camLook = cam.CFrame.LookVector
					local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
					if flatLook.Magnitude > .01 then
						flatLook = flatLook.Unit
						local forwardDot = moveDir:Dot(flatLook)
						local verticalPush = camLook.Y * forwardDot
						local combined = Vector3.new(moveDir.X, verticalPush, moveDir.Z)
						if combined.Magnitude > .001 then
							dir3D = combined.Unit * math.min(moveDir.Magnitude, 1)
						end
					end
				end
				targetVel = dir3D * speed
			end
			if isJumping then
				targetVel = targetVel + Vector3.new(0, speed * .75, 0)
			end
			if MOPSI.swimBV and MOPSI.swimBV.Parent then
				MOPSI.swimBV.Velocity = targetVel
			end
			v291.Velocity = targetVel
			pcall(function()
				v291.AssemblyLinearVelocity = targetVel
			end)
		end)
	return true
end
MovementTab:CreateToggle({ Name = "Swim", CurrentValue = false, Callback = function(p1)
		MOPSI.desiredSwim = p1 == true
		if p1 then
			if not MOPSI.startAirSwim() then
				notifyError("Ошибка", "Персонаж не найден")
			end
		else
			v242(false)
		end
	end })
MOPSI.addCleanup(function()
	v242(false)
end)
local v243 = nil
local function v244()
	if v243 then
		v243:Disconnect()
		local v285 = nil
		v243 = v285
	end
end
local function v245()
	v244()
	v243 = RunService.Heartbeat:Connect(function()
			if not Settings.Spin or MOPSI.unloaded then
				return
			end
			local activeChar = MOPSI.getActiveCharacter()
			local v285 = activeChar and activeChar:FindFirstChild("HumanoidRootPart")
			if v285 then
				local cf = v285.CFrame
				local v286 = CFrame.Angles
				v285.CFrame = cf * v286(0, math.rad(Settings.SpinSpeed or 10), 0)
			end
		end)
end
MovementTab:CreateToggle({ Name = "Spin (Вращение)", CurrentValue = Settings.Spin, Callback = function(p1)
		Settings.Spin = p1
		if p1 then
			v245()
		else
			v244()
		end
		UpdateFile()
	end })
if Settings.Spin then
	v245()
end
MOPSI.addCleanup(v244)
local slider12 = MovementTab:CreateSlider({
		Name = "Скорость вращения",
		Range = { 0, 100 },
		Increment = 1,
		CurrentValue = Settings.SpinSpeed or 10,
		Callback = function(p1)
			Settings.SpinSpeed = p1
			UpdateFile()
		end,
	})
MovementTab:CreateInput({
	Name = "Ввести скорость вращения",
	PlaceholderText = "Число",
	RemoveTextAfterFocusLost = true,
	Callback = function(p1)
		local v285 = tonumber(p1)
		if v285 then
			Settings.SpinSpeed = v285
			UpdateFile()
			slider12:Set(v285)
		end
	end,
})
local v246 = false
local v247 = 0
local v248 = nil
local v249 = nil
local v250 = nil
local v251 = nil
local v252 = nil
local v253 = nil
local v254 = false
local v255 = nil
local v256 = nil
local function v257()
	pcall(function()
		RunService:UnbindFromRenderStep("MOPSI_InvisCam")
	end)
end
local function v258()
	local cam2 = Workspace.CurrentCamera
	if not cam2 then
		local v288 = nil
		local v289 = nil
		return v288, v289
	end
	local cf = cam2.CFrame
	local v285 = cam2.CameraType
	cam2.CameraType = Enum.CameraType.Scriptable
	cam2.CFrame = cf
	v257()
	RunService:BindToRenderStep("MOPSI_InvisCam", Enum.RenderPriority.Camera.Value + 5, function()
		local cam3 = Workspace.CurrentCamera
		if cam3 then
			cam3.CameraType = Enum.CameraType.Scriptable
			cam3.CFrame = cf
		end
	end)
	local v286 = cf
	local v287 = v285
	return v286, v287
end
local function v259(p1, p2)
	local v285 = p1 and p1:FindFirstChild("Animate")
	local v286 = p2:FindFirstChildOfClass("Animator") or Instance.new("Animator", p2)
	local v287 = function(p12, p22)
			local v292 = v285 and v285:FindFirstChild(p12)
			local v293 = v292 and v292:FindFirstChildOfClass("Animation")
			if not v293 then
				local v299 = nil
				return v299
			end
			local v294, v295 = pcall(function()
					local anim = Instance.new("Animation")
					anim.AnimationId = v293.AnimationId
					local v299 = v286:LoadAnimation(anim)
					v299.Looped = p22
					local v300 = v299
					return v300
				end)
			local v296 = v294
			local v297 = v295
			local v298 = v296 and v297 or nil
			return v298
		end
	local v288 = v287("idle", true)
	local v289 = v287("run", true) or v287("walk", true)
	local v290 = v287("jump", false)
	local v291 = v287("fall", true)
	if v288 then
		pcall(function()
			v288:Play(.1)
		end)
	end
	p2.Running:Connect(function(p12)
		if p12 > .5 then
			if v288 and v288.IsPlaying then
				pcall(function()
					v288:Stop(.1)
				end)
			end
			if v289 then
				if not v289.IsPlaying then
					pcall(function()
						v289:Play(.1)
					end)
				end
				pcall(function()
					local v292 = v289
					local v293 = v289.AdjustSpeed
					v293(v292, math.clamp(p12 / 16, .4, 3))
				end)
			end
		else
			if v289 and v289.IsPlaying then
				pcall(function()
					v289:Stop(.1)
				end)
			end
			if v288 and not v288.IsPlaying then
				pcall(function()
					v288:Play(.1)
				end)
			end
		end
	end)
	p2.StateChanged:Connect(function(p12, p22)
		if p22 == Enum.HumanoidStateType.Jumping then
			if v290 then
				pcall(function()
					v290:Play(.05)
				end)
			end
		elseif p22 == Enum.HumanoidStateType.Freefall then
			if v291 and not v291.IsPlaying then
				pcall(function()
					v291:Play(.1)
				end)
			end
		elseif v291 and v291.IsPlaying then
			pcall(function()
				v291:Stop(.1)
			end)
		end
	end)
end
local function v260(keepState)
	local v285 = v246
	v246 = false
	Settings.Invisible = false
	if not keepState then
		MOPSI.desiredInvisible = false
	end
	MOPSI.invisModel = nil
	v247 = v247 + 1
	v257()
	if v249 then
		v249:Disconnect()
		local v291 = nil
		v249 = v291
	end
	if v250 then
		v250:Disconnect()
		local v291 = nil
		v250 = v291
	end
	if v251 then
		v251:Disconnect()
		local v291 = nil
		v251 = v291
	end
	if v252 then
		v252:Disconnect()
		local v291 = nil
		v252 = v291
	end
	if v253 then
		v253:Disconnect()
		local v291 = nil
		v253 = v291
	end
	local v286 = v255
	local v287 = v248 and v248:FindFirstChild("HumanoidRootPart")
	if v287 and v287.Parent then
		v286 = v287.CFrame
	end
	local cam2 = Workspace.CurrentCamera
	local v288 = cam2 and cam2.CFrame
	if v248 then
		pcall(function()
			v248:Destroy()
		end)
		local v291 = nil
		v248 = v291
	end
	local mOPSI_InvisGhost = Workspace:FindFirstChild("MOPSI_InvisGhost")
	if mOPSI_InvisGhost then
		mOPSI_InvisGhost:Destroy()
	end
	local char = LP.Character
	local v289 = char and char:FindFirstChild("HumanoidRootPart")
	local v290 = char and char:FindFirstChildOfClass("Humanoid")
	if v289 and v289.Parent then
		v289.Anchored = v254
		pcall(function()
			v289.AssemblyLinearVelocity = Vector3.zero
			v289.AssemblyAngularVelocity = Vector3.zero
			v289.Velocity = Vector3.zero
			v289.RotVelocity = Vector3.zero
		end)
		if v285 and v286 then
			v289.CFrame = v286
		end
	end
	if cam2 then
		cam2.CameraType = Enum.CameraType.Custom
		if v290 and v290.Parent then
			cam2.CameraSubject = v290
		end
		if v288 then
			cam2.CFrame = v288
		end
	end
	v255 = nil
	v256 = nil
	v254 = false
	if v285 and Fly and MOPSI.refreshFly and not MOPSI.unloaded and not keepState then
		MOPSI.refreshFly()
	end
end
MOPSI.addCleanup(function()
	v260(false)
end)
MOPSI.startInvis = function()
		local char = LP.Character
		local v285 = char and char:FindFirstChild("HumanoidRootPart")
		local v286 = char and char:FindFirstChildOfClass("Humanoid")
		if not char or (not v285 or (not v286 or v286.Health <= 0)) then
			return false
		end
		v260(true)
		v246 = true
		Settings.Invisible = true
			v247 = v247 + 1
			local v287 = v247
			v255 = v285.CFrame
			v254 = v285.Anchored
			local v288 = v255
			v256 = v288 + Vector3.new(0, 5000, 0)
			local v289 = char.Archivable
			char.Archivable = true
			local v290, v291 = pcall(function()
					local v302 = char
					return v302:Clone()
				end)
			local v292 = v290
			local v293 = v291
			char.Archivable = v289
			if not v292 or not v293 then
				v260(true)
				notifyError("Ошибка", "Не удалось создать клон персонажа")
				return false
			end
			local v294 = ipairs
			local v295, v296, v297 = v294(v293:GetDescendants())
			for k, v in v295, v296, v297 do
				if v:IsA("Script") or (v:IsA("LocalScript") or (v:IsA("ForceField") or (v:IsA("Highlight") or v:IsA("BillboardGui")))) then
					v:Destroy()
				elseif v:IsA("BasePart") then
					v.Anchored = false
					if v.Name == "HumanoidRootPart" then
						v.Transparency = 1
					else
						v.Transparency = math.max(v.Transparency, .5)
					end
				elseif v:IsA("Decal") or v:IsA("Texture") then
					v.Transparency = math.max(v.Transparency, .5)
				end
			end
			local hum = v293:FindFirstChildOfClass("Humanoid")
			local hrp = v293:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp then
				v293:Destroy()
				v260(true)
				notifyError("Ошибка", "Ошибка клона персонажа")
				return false
			end
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			v293.Name = "MOPSI_InvisGhost"
			v293.Parent = Workspace
			hrp.CFrame = v255
			v248 = v293
			MOPSI.invisModel = v293
			task.spawn(v45, v293)
			v259(char, hum)
			local v298, v299 = v258()
			local v300 = v298
			local v301 = v299
			local cam2 = Workspace.CurrentCamera
			if cam2 then
				cam2.CameraSubject = hum
			end
			v285.CFrame = v256
			pcall(function()
				v285.AssemblyLinearVelocity = Vector3.zero
				v285.AssemblyAngularVelocity = Vector3.zero
				v285.Velocity = Vector3.zero
				v285.RotVelocity = Vector3.zero
			end)
			task.spawn(function()
				task.wait(.08)
				if not v246 or (v247 ~= v287 or (MOPSI.unloaded or (not char.Parent or not v285.Parent))) then
					v257()
					if v247 == v287 then
						v260(true)
					end
					return
				end
				v285.CFrame = v256
				v285.Anchored = true
				pcall(function()
					v285.AssemblyLinearVelocity = Vector3.zero
					v285.AssemblyAngularVelocity = Vector3.zero
					v285.Velocity = Vector3.zero
					v285.RotVelocity = Vector3.zero
				end)
				v257()
				local cam3 = Workspace.CurrentCamera
				if cam3 then
					cam3.CameraType = v301 or Enum.CameraType.Custom
					cam3.CameraSubject = hum
					if v300 then
						cam3.CFrame = v300
					end
				end
				if MOPSI.refreshFly then
					MOPSI.refreshFly()
				end
				v252 = RunService.RenderStepped:Connect(function()
						if not v246 or (v247 ~= v287 or MOPSI.unloaded) then
							return
						end
						if not v248 or (not v248.Parent or (not hum or hum.Health <= 0)) then
							v260(true)
							return
						end
						hum.WalkSpeed = Settings.WalkSpeed or (v286.WalkSpeed or 16)
						hum.JumpPower = Settings.JumpPower or (v286.JumpPower or 50)
						hum:Move(v286.MoveDirection, false)
						if v286.Jump then
							hum.Jump = true
						end
						local cam4 = Workspace.CurrentCamera
						if cam4 and ((cam4.CameraType ~= Enum.CameraType.Scriptable and cam4.CameraSubject ~= hum)) then
							cam4.CameraSubject = hum
						end
					end)
				v253 = (game:GetService("UserInputService")).JumpRequest:Connect(function()
						if not v246 or (v247 ~= v287 or MOPSI.unloaded) then
							return
						end
						if hum and ((hum.Parent and ((Settings.InfJump or hum.FloorMaterial ~= Enum.Material.Air)))) then
							hum:ChangeState(Enum.HumanoidStateType.Jumping)
						end
					end)
				v251 = RunService.Heartbeat:Connect(function()
						if not v246 or (v247 ~= v287 or MOPSI.unloaded) then
							return
						end
						if v285 and ((v285.Parent and v256)) then
							v285.Anchored = true
							v285.CFrame = v256
							pcall(function()
								v285.AssemblyLinearVelocity = Vector3.zero
								v285.AssemblyAngularVelocity = Vector3.zero
								v285.Velocity = Vector3.zero
								v285.RotVelocity = Vector3.zero
							end)
						end
						if Settings.Noclip and v248 then
							local v302 = ipairs
							local v303, v304, v305 = v302(v248:GetChildren())
							for k, v in v303, v304, v305 do
								if v:IsA("BasePart") and v.CanCollide then
									v.CanCollide = false
								end
							end
						end
					end)
				v249 = v286.Died:Connect(function()
						if v247 == v287 then
							v260(true)
						end
					end)
				v250 = LP.CharacterAdded:Connect(function()
						if v247 == v287 then
							v260(true)
						end
					end)
			end)
		return true
end
MovementTab:CreateToggle({ Name = "Невидимка (BETA)", CurrentValue = false, Callback = function(p1)
		MOPSI.desiredInvisible = p1 == true
		if p1 then
			if not MOPSI.startInvis() then
				notifyError("Ошибка", "Персонаж не найден")
			end
		else
			v260(false)
		end
	end })
MovementTab:CreateSection("Запись маршрута")
local paragraph = MovementTab:CreateParagraph({ Title = "Статус записи", Content = "Готово к записи" })
MovementTab:CreateButton({ Name = "Начать запись", Callback = function()
		if v47 then
			return
		end
		v52()
		paragraph:Set({ Title = "Статус записи", Content = "Идёт запись..." })
	end })
MovementTab:CreateButton({ Name = "Остановить запись", Callback = function()
		v53()
		paragraph:Set({ Title = "Статус записи", Content = "Записано кадров: " .. #v48 })
	end })
MovementTab:CreateButton({ Name = "Воспроизвести (Цикл)", Callback = function()
		if #v48 == 0 then
			paragraph:Set({ Title = "Статус записи", Content = "Нет записи!" })
			return
		end
		v54()
		paragraph:Set({ Title = "Статус записи", Content = "Воспроизведение..." })
	end })
MovementTab:CreateButton({ Name = "Остановить воспроизведение", Callback = function()
		v55()
		paragraph:Set({ Title = "Статус записи", Content = "Остановлено" })
	end })
local v261 = MOPSI.trackConn
v261((game:GetService("UserInputService")).JumpRequest:Connect(function()
	if MOPSI.unloaded then
		return
	end
	if Settings.InfJump and not MOPSI.getInvisClone() then
		local v285 = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if v285 then
			v285:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end))
local UserInputService2 = game:GetService("UserInputService")
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local mouse = lp:GetMouse()
local v262 = nil
local v263 = nil
local v264 = 0
local v265 = MOPSI.trackConn
v265(UserInputService2.InputBegan:Connect(function(p1, p2)
	if MOPSI.unloaded or p2 then
		return
	end
	if p1.UserInputType == Enum.UserInputType.MouseButton1 then
		local v285 = UserInputService2:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService2:IsKeyDown(Enum.KeyCode.RightControl)
		local v286 = mouse.Target
		if Settings.ClickToSelect and ((v286 and v286.Parent)) then
			local v287 = Players:GetPlayerFromCharacter(v286.Parent)
			if v287 and v287 ~= lp then
				notifySuccess("Выбран:", v287.DisplayName .. (" (@" .. (v287.Name .. ")")))
				Settings.Player = v287
				Player_Name = v287
				v12(v287)
			end
		end
		if Settings.ClickTeleport and ((v286 and v285)) then
			local activeChar = MOPSI.getActiveCharacter()
			if activeChar and activeChar:FindFirstChild("HumanoidRootPart") then
				activeChar:MoveTo(mouse.Hit.Position)
			end
		end
	elseif p1.UserInputType == Enum.UserInputType.Touch then
		v262 = p1
		v263 = p1.Position
		v264 = os.clock()
	end
end))
local v266 = MOPSI.trackConn
v266(UserInputService2.InputEnded:Connect(function(p1, p2)
	if MOPSI.unloaded then
		return
	end
	if p1.UserInputType == Enum.UserInputType.Touch and p1 == v262 then
		local v285 = v263
		local v286 = v264
		v262 = nil
		v263 = nil
		if p2 or not v285 then
			return
		end
		if ((p1.Position - v285)).Magnitude > 14 or os.clock() - v286 > .35 then
			return
		end
		local v287 = mouse.Target
		if Settings.ClickToSelect and ((v287 and v287.Parent)) then
			local v288 = Players:GetPlayerFromCharacter(v287.Parent)
			if v288 and v288 ~= lp then
				notifySuccess("Выбран:", v288.DisplayName .. (" (@" .. (v288.Name .. ")")))
				Settings.Player = v288
				Player_Name = v288
				v12(v288)
			end
		end
		if Settings.ClickTeleport and v287 then
			local activeChar = MOPSI.getActiveCharacter()
			if activeChar and activeChar:FindFirstChild("HumanoidRootPart") then
				activeChar:MoveTo(mouse.Hit.Position)
			end
		end
	end
end))
GetRandomAnimation = function(p1)
		local v285 = {}
		local v286, v287, v288 = pairs(p1)
		for k, v in v286, v287, v288 do
			table.insert(v285, k)
		end
		local v289 = v285[math.random(1, #v285)]
		local v290 = p1[v289]
		return v290
	end
local v267 = nil
if (game:GetService("Players")).LocalPlayer.Character and (game:GetService("Players")).LocalPlayer.Character:FindFirstChild("UpperTorso") then
	AnimTab:CreateSection("Эмоции и паки (R15)")
	local v285 = AnimTab.CreateParagraph
	local v286 = Settings.SelectedAnimation or ""
	local v287 = tostring(Settings.AnimationSpeed or "")
	v267 = v285(AnimTab, { Title = "Информация об анимации", Content = "Выбранная анимация: " .. (v286  .. (" // Скорость: " .. (v287  .. (" // Заморожено: " .. ((Settings.FreezeAnimation and "Да" or "Нет")))))) })
	AnimTab:CreateDropdown({
		Name = "Эмоции (R15)",
		Options = v74,
		FavKey = "Emotes",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			if v83() ~= "R6" then
				v78()
				Settings.LastEmote = p1[1]
				v84(p1[1])
				UpdateFile()
			end
		end,
	})
	AnimTab:CreateDropdown({
		Name = "Выбрать анимацию",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v298 = p1[1]
			Settings.SelectedAnimation = v298
			UpdateFile()
			v78()
			v80(v69[v298].Idle, v69[v298].Idle2, v69[v298].Idle3, v69[v298].Walk, v69[v298].Run, v69[v298].Jump, v69[v298].Climb, v69[v298].Fall, v69[v298].Swim, v69[v298].SwimIdle, v69[v298].Weight, v69[v298].Weight2)
			v79()
			local v299 = (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") or (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("AnimationController")
			local v300 = v299:GetPlayingAnimationTracks()
			local v301, v302, v303 = pairs(v300)
			for k, v in v301, v302, v303 do
				v:AdjustSpeed(Settings.AnimationSpeed)
			end
			local v304 = v267
			local v305 = v267.Set
			local v306 = Settings.SelectedAnimation
			v305(v304, { Title = "Информация об анимации", Content = "Текущая анимация: " .. (v306  .. (" // Скорость: " .. tostring(Settings.AnimationSpeed))) })
		end,
	})
	AnimTab:CreateInput({ Name = "Играть анимацию (ID)", PlaceholderText = "ID анимации", Callback = function(p1)
			UpdateFile()
			v82(p1)
		end })
	local v288 = 0
	AnimTab:CreateToggle({ Name = "Случайная анимация", CurrentValue = false, Callback = function(p1)
			Settings.RandomAnim = p1
			v288 = v288 + 1
			local v298 = v288
			UpdateFile()
			if p1 then
				task.spawn(function()
					while Settings.RandomAnim and ((v288 == v298 and not MOPSI.unloaded)) do
						local char = LP.Character
						local v299 = char and ((char:FindFirstChildOfClass("Humanoid") or char:FindFirstChildOfClass("AnimationController")))
						if char and v299 then
							local v301 = Settings
							v301.Custom = GetRandomAnimation(v69)
							v78()
							v80(Settings.Custom.Idle, Settings.Custom.Idle2, Settings.Custom.Idle3, Settings.Custom.Walk, Settings.Custom.Run, Settings.Custom.Jump, Settings.Custom.Climb, Settings.Custom.Fall, Settings.Custom.Swim, Settings.Custom.SwimIdle, Settings.Custom.Weight, Settings.Custom.Weight2)
							Settings.SelectedAnimation = "Custom"
							local v302 = ipairs
							local v303, v304, v305 = v302(v299:GetPlayingAnimationTracks())
							for k, v in v303, v304, v305 do
								v:AdjustSpeed(Settings.AnimationSpeed)
							end
							local v306 = v267
							local v307 = v267.Set
							local v308 = Settings.SelectedAnimation
							v307(v306, { Title = "Информация об анимации", Content = "Текущая анимация: " .. (v308  .. (" // Скорость: " .. tostring(Settings.AnimationSpeed))) })
							v79()
						end
						local v300 = 0
						while Settings.RandomAnim and ((v288 == v298 and ((not MOPSI.unloaded and v300 < 6.35)))) do
							v300 = v300 + task.wait(.25)
						end
					end
				end)
			end
		end })
	AnimTab:CreateButton({ Name = "Сбросить анимации", Callback = function()
			v78()
			Settings.SelectedAnimation = ""
			Settings.Custom = {
					Name = nil,
					Idle = nil,
					Idle2 = nil,
					Idle3 = nil,
					Walk = nil,
					Run = nil,
					Jump = nil,
					Climb = nil,
					Fall = nil,
					Swim = nil,
					SwimIdle = nil,
					Wave = 9527883498,
					Laugh = 507770818,
					Cheer = 507770677,
					Point = 507770453,
					Sit = 2506281703,
					Dance = 507771019,
					Dance2 = 507776043,
					Dance3 = 507777268,
					Weight = 9,
					Weight2 = 1,
				}
			UpdateFile()
			local animate = (game:GetService("Players")).LocalPlayer.Character.Animate
			local v298 = animate.idle.Animation1
			v298.AnimationId = (getgenv()).OriginalAnimations[1] or ""
			local v299 = animate.idle.Animation2
			v299.AnimationId = (getgenv()).OriginalAnimations[2] or ""
			if animate:FindFirstChild("pose") then
				local animation8 = (game:GetService("Players")).LocalPlayer.Character.Animate.pose:FindFirstChildOfClass("Animation")
				if animation8 then
					animation8.AnimationId = (getgenv()).OriginalAnimations[3] or ""
				end
			end
			local animation = animate.walk:FindFirstChildOfClass("Animation")
			animation.AnimationId = (getgenv()).OriginalAnimations[4] or ""
			local animation2 = animate.run:FindFirstChildOfClass("Animation")
			animation2.AnimationId = (getgenv()).OriginalAnimations[5] or ""
			local animation3 = animate.jump:FindFirstChildOfClass("Animation")
			animation3.AnimationId = (getgenv()).OriginalAnimations[6] or ""
			local animation4 = animate.climb:FindFirstChildOfClass("Animation")
			animation4.AnimationId = (getgenv()).OriginalAnimations[7] or ""
			local animation5 = animate.fall:FindFirstChildOfClass("Animation")
			animation5.AnimationId = (getgenv()).OriginalAnimations[8] or ""
			local animation6 = animate.swim:FindFirstChildOfClass("Animation")
			animation6.AnimationId = (getgenv()).OriginalAnimations[9] or ""
			local animation7 = animate.swimidle:FindFirstChildOfClass("Animation")
			animation7.AnimationId = (getgenv()).OriginalAnimations[10] or ""
			v79()
		end })
	local slider13 = AnimTab:CreateSlider({
			Name = "Скорость анимации",
			Range = { 0, 20 },
			Increment = 1,
			CurrentValue = 1,
			Callback = function(p1)
				Settings.AnimationSpeed = p1
				local v298 = v267
				local v299 = v267.Set
				local v300 = Settings.SelectedAnimation
				v299(v298, { Title = "Информация об анимации", Content = "Текущая анимация: " .. (v300  .. (" // Скорость: " .. tostring(Settings.AnimationSpeed))) })
			end,
		})
	AnimTab:CreateInput({
		Name = "Ввести скорость анимации",
		PlaceholderText = "Число",
		RemoveTextAfterFocusLost = true,
		Callback = function(p1)
			local v298 = tonumber(p1)
			if v298 then
				Settings.AnimationSpeed = v298
				local v299 = v267
				local v300 = v267.Set
				local v301 = Settings.SelectedAnimation
				v300(v299, { Title = "Информация об анимации", Content = "Текущая анимация: " .. (v301  .. (" // Скорость: " .. tostring(v298))) })
				slider13:Set(v298)
			end
		end,
	})
	AnimTab:CreateSection("Позы и стойки (R15)")
	local v289 = 0
	local v290 = MOPSI.orig.HipHeight or 2.1
	local v291 = false
	local function v292(p1, p2, p3)
		local v298 = _G.LoadAnim
		if not v298 then
			return
		end
		pcall(function()
			local v299 = nil
			local v300 = p2 ~= v299
			if v300 then
				v299 = "Length"
				v300 = v298[v299]
			end
			if v300 then
				v299 = 100
				v298.TimePosition = (p2 / v299) * v298.Length
			else
				v300 = nil
				if p1 ~= v300 then
					v300 = p1
					v298.TimePosition = v300
				end
			end
			local v301 = nil
			v300 = p3 ~= v301
			if v300 then
				v301 = v298.AdjustSpeed
				v301(v298, p3)
			end
		end)
	end
	local function v293()
		if v291 then
			v291 = false
			local v298 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if v298 then
				v298.HipHeight = v290
			end
		end
	end
	MOPSI.addCleanup(v293)
	local v294 = {
			{
				name = "Sit",
				emote = "Lotus",
				flag = "RapePlayer",
				marker = "What13",
				waitInit = .15,
				pct = 45,
				spd = 0,
			},
			{
				name = "Sit 2",
				emote = "Bicycle",
				flag = "RapePlayer",
				marker = "What14",
				waitInit = .15,
				pct = 72,
				spd = 0,
			},
			{
				name = "Sit 3",
				emote = "Quiet Waves",
				flag = "RapePlayer",
				marker = "What16",
				waitInit = .15,
				pct = 12,
				spd = 0,
			},
			{
				name = "Sit 4",
				emote = "Skadoosh",
				flag = "RapePlayer",
				marker = "What17",
				waitInit = .15,
				pct = 77,
				spd = 0,
			},
			{
				name = "Float",
				emote = "Fall Back to Float",
				flag = "RapePlayer",
				marker = "What18",
				hipHeight = 4,
				waitInit = .15,
				pct = 72,
				spd = 0,
			},
			{
				name = "Float 2",
				emote = "Skadoosh",
				flag = "RapePlayer",
				marker = "What19",
				waitInit = .15,
				pct = 43,
				spd = 0,
			},
			{
				name = "Float 3",
				emote = "Cuco - Levitate",
				flag = "RapePlayer",
				marker = "What20",
				waitInit = .15,
				pct = 7,
				loopPct = 7,
				loopInterval = 6,
			},
			{
				name = "Upside Down",
				emote = "Hero Landing",
				flag = "RapePlayer",
				marker = "What21",
				waitInit = .15,
				pct = 24.15,
				spd = 0,
			},
			{
				name = "Upside Down 2",
				emote = "Skadoosh",
				flag = "RapePlayer",
				marker = "What22",
				waitInit = .15,
				pct = 44,
				spd = 0,
			},
			{
				name = "Lay Down",
				emote = "Bicycle",
				flag = "RapePlayer",
				marker = "What23",
				waitInit = .15,
				pct = 57,
				spd = 0,
			},
			{
				name = "Twerk Ass",
				emote = "Scorpion",
				flag = "TwerkAss",
				marker = "What24",
				twerkTP = { 83, 83 },
			},
			{
				name = "Twerk Ass 2",
				emote = "Scorpion",
				flag = "TwerkAss2",
				marker = "What25",
				twerkTP = { 82, 83 },
			},
			{
				name = "Strech",
				emote = "Quiet Waves",
				flag = "RapePlayer",
				marker = "What26",
				waitInit = .15,
				pct = 52,
				spd = 0,
			},
		}
	local v295, v296, v297 = ipairs(v294)
	for k, v in v295, v296, v297 do
		AnimTab:CreateToggle({ Name = v.name, CurrentValue = false, Callback = function(p1)
				Settings[v.flag] = p1
				v289 = v289 + 1
				local v298 = v289
				local Lighting2 = game:GetService("Lighting")
				if p1 then
					Settings.PlayAlways = true
					Settings.Time = true
					v79()
					local v299 = v86(v.emote)
					v84(v299)
					if v.hipHeight then
						local v301 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
						if v301 then
							v290 = v301.HipHeight
							v291 = true
							v301.HipHeight = v.hipHeight
						end
					end
					if v.waitInit then
						task.wait(v.waitInit)
					end
					if not Settings[v.flag] or (v289 ~= v298 or MOPSI.unloaded) then
						return
					end
					v292(nil, v.pct, v.spd)
					local v300 = Lighting2:FindFirstChild(v.marker) or Instance.new("Part", Lighting2)
					v300.Name = v.marker
					if v.loopPct then
						task.spawn(function()
							while Settings[v.flag] and ((v289 == v298 and not MOPSI.unloaded)) do
								v292(nil, v.loopPct, nil)
								local v301 = 0
								while Settings[v.flag] and ((v289 == v298 and ((not MOPSI.unloaded and v301 < ((v.loopInterval or 6)))))) do
									v301 = v301 + task.wait(.25)
								end
							end
						end)
					end
					task.spawn(function()
						while Settings[v.flag] and ((v289 == v298 and not MOPSI.unloaded)) do
							local v301 = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
							if v301 and v301.Sit then
								v301.Sit = false
							end
							if v.twerkTP then
								v292(v.twerkTP[1], nil, nil)
								task.wait(.15)
								if not Settings[v.flag] or (v289 ~= v298 or MOPSI.unloaded) then
									break
								end
								v292(v.twerkTP[2], nil, nil)
								task.wait(.15)
							else
								task.wait()
							end
						end
					end)
				else
					local v299 = Lighting2:FindFirstChild(v.marker)
					if v299 then
						v299:Destroy()
					end
					if v.hipHeight then
						v293()
					end
					Settings.PlayAlways = false
					v78()
					v79()
				end
			end })
	end
end
if (game:GetService("Players")).LocalPlayer.Character and (game:GetService("Players")).LocalPlayer.Character:FindFirstChild("UpperTorso") then
-- ============================================================
-- Вкладка: Свои анимации
-- ============================================================

	local v285 = WindowAPI:CreateTab("Свои анимации")
	v285:CreateSection("Быстрая настройка")
	v285:CreateDropdown({
		Name = "Эмоции (Анимация)",
		Options = {
			"Idle",
			"Idle 2",
			"Walk",
			"Run",
			"Jump",
			"Climb",
			"Fall",
			"Swim Idle",
			"Swim",
			"Wave",
			"Laugh",
			"Cheer",
			"Point",
			"Sit",
			"Dance",
			"Dance 2",
			"Dance 3",
		},
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			if Settings.LastEmote == "" then
				notifyError("Ошибка!", "Сначала выберите эмоцию во вкладке (Главная)!")
				return
			end
			if v288 == "Idle" then
				v81("idle1", v68[Settings.LastEmote])
				Settings.Custom.Idle = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Idle 2" then
				v81("idle2", v68[Settings.LastEmote])
				Settings.Custom.Idle2 = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Walk" then
				v81("walk", v68[Settings.LastEmote])
				Settings.Custom.Walk = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Run" then
				v81("run", v68[Settings.LastEmote])
				Settings.Custom.Run = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Jump" then
				v81("jump", v68[Settings.LastEmote])
				Settings.Custom.Jump = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Climb" then
				v81("climb", v68[Settings.LastEmote])
				Settings.Custom.Climb = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Fall" then
				v81("fall", v68[Settings.LastEmote])
				Settings.Custom.Fall = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Swim Idle" then
				v81("swimidle", v68[Settings.LastEmote])
				Settings.Custom.SwimIdle = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Swim" then
				v81("swim", v68[Settings.LastEmote])
				Settings.Custom.Swim = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Wave" then
				v81("wave", v68[Settings.LastEmote])
				Settings.Custom.Wave = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Laugh" then
				v81("laugh", v68[Settings.LastEmote])
				Settings.Custom.Laugh = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Cheer" then
				v81("cheer", v68[Settings.LastEmote])
				Settings.Custom.Cheer = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Point" then
				v81("point", v68[Settings.LastEmote])
				Settings.Custom.Point = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Sit" then
				v81("sit", v68[Settings.LastEmote])
				Settings.Custom.Sit = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Dance" then
				v81("dance", v68[Settings.LastEmote])
				Settings.Custom.Dance = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Dance 2" then
				v81("dance2", v68[Settings.LastEmote])
				Settings.Custom.Dance2 = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			elseif v288 == "Dance 3" then
				v81("dance3", v68[Settings.LastEmote])
				Settings.Custom.Dance3 = v68[Settings.LastEmote]
				Settings.SelectedAnimation = "Custom"
				UpdateFile()
			end
		end,
	})
	local v286 = false
	local lp2 = (game:GetService("Players")).LocalPlayer
	local v287 = false
	v285:CreateToggle({ Name = "Случайная анимация покоя", CurrentValue = false, Callback = function(p1)
			v287 = p1
			task.spawn(function()
				repeat
					task.wait()
				until lp2.Character and lp2.Character:FindFirstChild("Animate")
				local animate = lp2.Character.Animate
				while v287 do
					local v288 = GetRandomAnimation(v69)
					local v289 = v288.Idle
					local v290 = v288.Idle2
					local v291 = v288.Idle3
					local v292 = v288.Weight or 1
					local v293 = v288.Weight2 or 1
					if animate:FindFirstChild("idle") then
						animate.idle.Animation1.AnimationId = ASSET_PREFIX .. v289
						local v294 = animate.idle.Animation1.Weight
						v294.Value = tostring(v292)
						animate.idle.Animation2.AnimationId = ASSET_PREFIX .. v290
						local v295 = animate.idle.Animation2.Weight
						v295.Value = tostring(v293)
					end
					if animate:FindFirstChild("pose") and v291 then
						local animation = animate.pose:FindFirstChildOfClass("Animation")
						if animation then
							animation.AnimationId = ASSET_PREFIX .. v291
						end
					end
					task.wait(3)
				end
			end)
		end })
	v285:CreateButton({ Name = "Выбрать случайные анимации из эмоций", Callback = function()
			Settings.Custom.Custom = {}
			v79()
			UpdateFile()
			local v288 = 1
			local v289 = 10
			local v290 = 1
			for i = v288, v289, v290 do
				task.wait()
				local v291, v292 = v87()
				local v293 = v291
				local v294 = v292
				if i == 1 then
					Settings.Custom.Idle = v294
				elseif i == 2 then
					Settings.Custom.Idle2 = v294
				elseif i == 3 then
					Settings.Custom.Idle3 = v294
				elseif i == 4 then
					Settings.Custom.Walk = v294
				elseif i == 5 then
					Settings.Custom.Run = v294
				elseif i == 6 then
					Settings.Custom.Jump = v294
				elseif i == 7 then
					Settings.Custom.Climb = v294
				elseif i == 8 then
					Settings.Custom.Fall = v294
				elseif i == 9 then
					Settings.Custom.Swim = v294
				elseif i == 10 then
					Settings.Custom.SwimIdle = v294
				end
			end
			v80(Settings.Custom.Idle, Settings.Custom.Idle2, Settings.Custom.Idle3, Settings.Custom.Walk, Settings.Custom.Run, Settings.Custom.Jump, Settings.Custom.Climb, Settings.Custom.Fall, Settings.Custom.Swim, Settings.Custom.SwimIdle, Settings.Custom.Weight, Settings.Custom.Weight2)
			UpdateFile()
			v79()
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = "Emotes"
		end })
	v285:CreateSection("Слоты анимаций")
	v285:CreateDropdown({
		Name = "Установить Idle1",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("idle1", v69[v288].Idle)
			Settings.Custom.Idle = v69[v288].Idle
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Idle2",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("idle2", v69[v288].Idle2)
			Settings.Custom.Idle2 = v69[v288].Idle2
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Ходьбу",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("walk", v69[v288].Walk)
			Settings.Custom.Walk = v69[v288].Walk
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Бег",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("run", v69[v288].Run)
			Settings.Custom.Run = v69[v288].Run
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Прыжок",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("jump", v69[v288].Jump)
			Settings.Custom.Jump = v69[v288].Jump
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Лазание",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("climb", v69[v288].Climb)
			Settings.Custom.Climb = v69[v288].Climb
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Падение",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("fall", v69[v288].Fall)
			Settings.Custom.Fall = v69[v288].Fall
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Плавание (Покой)",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("swimidle", v69[v288].SwimIdle)
			Settings.Custom.SwimIdle = v69[v288].SwimIdle
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
	v285:CreateDropdown({
		Name = "Установить Плавание",
		Options = v70,
		FavKey = "AnimPacks",
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v288 = p1[1]
			Settings.SelectedAnimation = ""
			v81("swim", v69[v288].Swim)
			Settings.Custom.Swim = v69[v288].Swim
			Settings.SelectedAnimation = "Custom"
			Settings.Custom.Name = v288
			UpdateFile()
		end,
	})
end
-- ============================================================
-- Вкладка: BABFT
-- ============================================================

local BabftTab = WindowAPI:CreateTab("BABFT")
BabftTab:CreateSection("Автоматизация")
local v268 = 0
local v269 = nil
local function v270()
	v268 = v268 + 1
	if v269 then
		pcall(function()
			v269:Cancel()
		end)
		local v285 = nil
		v269 = v285
	end
end
local function v271()
	v270()
	local v285 = v268
	task.spawn(function()
		local v286 = 1.6
		notifySuccess("Полет", "Активирован режим фарминга.")
		while Settings.AutoFarm and ((v268 == v285 and not MOPSI.unloaded)) do
			task.wait(.5)
			if not Settings.AutoFarm or (v268 ~= v285 or MOPSI.unloaded) then
				break
			end
			local char = LP.Character
			local v287 = char and char:FindFirstChild("HumanoidRootPart")
			local v288 = char and char:FindFirstChildOfClass("Humanoid")
			if not v287 or (not v288 or v288.Health <= 0) then
				continue
			end
			local v289 = Workspace:FindFirstChild("BoatStages") and Workspace.BoatStages:FindFirstChild("NormalStages")
			if not v289 then
				continue
			end
			local v290 = nil
			v290 = RunService.Heartbeat:Connect(function()
					if not Settings.AutoFarm or (v268 ~= v285 or (MOPSI.unloaded or not LP.Character)) then
						if v290 then
							v290:Disconnect()
						end
						return
					end
					local hrp = LP.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						local vel = hrp.Velocity
						hrp.Velocity = Vector3.new(vel.X, 0, vel.Z)
					end
					local v294 = ipairs
					local v295, v296, v297 = v294(LP.Character:GetChildren())
					for k, v in v295, v296, v297 do
						if v:IsA("BasePart") then
							v.CanCollide = false
						end
					end
				end)
			local v291 = 1
			local v292 = 10
			local v293 = 1
			for i = v291, v292, v293 do
				if not Settings.AutoFarm or (v268 ~= v285 or (MOPSI.unloaded or not v287.Parent)) then
					break
				end
				local v294 = v289:FindFirstChild("CaveStage" .. i)
				if v294 then
					local v295 = v294:FindFirstChild("DarknessPart") or v294:FindFirstChildOfClass("BasePart")
					if v295 then
						v287.Velocity = Vector3.zero
						local cf = v295.CFrame
						local v296 = cf + Vector3.new(0, 4, 0)
						local v297 = TweenService
						local v298 = TweenService.Create
						v269 = v298(v297, v287, TweenInfo.new(v286, Enum.EasingStyle.Linear), { CFrame = v296 })
						v269:Play()
						v269.Completed:Wait()
						v269 = nil
						task.wait(.3)
					end
				end
			end
			if Settings.AutoFarm and ((v268 == v285 and ((not MOPSI.unloaded and v287.Parent)))) then
				local theEnd = v289:FindFirstChild("TheEnd")
				if theEnd then
					local basePart = theEnd:FindFirstChildOfClass("BasePart")
					if basePart then
						v287.Velocity = Vector3.zero
						local cf = basePart.CFrame
						local v294 = cf + Vector3.new(0, .5, 0)
						local v295 = TweenService
						local v296 = TweenService.Create
						v269 = v296(v295, v287, TweenInfo.new(v286 * .8, Enum.EasingStyle.Linear), { CFrame = v294 })
						v269:Play()
						v269.Completed:Wait()
						v269 = nil
						local v297 = 0
						while Settings.AutoFarm and ((v268 == v285 and ((not MOPSI.unloaded and v297 < 6)))) do
							v297 = v297 + task.wait(.25)
						end
						if Settings.AutoFarm and ((v268 == v285 and not MOPSI.unloaded)) then
							notifySuccess("Успех!", "Золото собрано!")
						end
					end
				end
			end
			if v290 then
				v290:Disconnect()
			end
			if Settings.AutoFarm and ((v268 == v285 and ((not MOPSI.unloaded and LP.Character)))) then
				LP.Character:BreakJoints()
				LP.CharacterAdded:Wait()
				task.wait(1.5)
			end
		end
	end)
end
BabftTab:CreateToggle({ Name = "Авто-фарм", CurrentValue = Settings.AutoFarm, Callback = function(p1)
		Settings.AutoFarm = p1
		UpdateFile()
		if p1 then
			v271()
		else
			v270()
		end
	end })
if Settings.AutoFarm and Workspace:FindFirstChild("BoatStages") then
	v271()
end
MOPSI.addCleanup(v270)
-- ============================================================
-- Вкладка: Настройки
-- ============================================================

local SettingsTab = WindowAPI:CreateTab("Настройки")
SettingsTab:CreateSection("Внешний вид")
SettingsTab:CreateDropdown({
	Name = "Язык (Language)",
	Options = { "English", "Русский" },
	Default = Settings.Language or "English",
	Callback = function(p1)
		local v285 = p1[1]
		if v285 == "English" or v285 == "Русский" then
			Settings.Language = v285
			UpdateFile()
			setLanguage()
			notifySuccess(v285 == "English" and "Language" or "Язык", v285 == "English" and "Language set to English" or "Установлен русский язык")
		end
	end,
})
SettingsTab:CreateDropdown({
	Name = "Цветовая тема",
	Options = Fluent_1.Themes,
	Default = v99,
	Callback = function(p1)
		local v285 = p1[1]
		if v285 and table.find(Fluent_1.Themes, v285) then
			Settings.Theme = v285
			Fluent_1:SetTheme(v285)
			UpdateFile()
		end
	end,
})
SettingsTab:CreateToggle({ Name = "Прозрачность меню", CurrentValue = Settings.UITransparency == true, Callback = function(p1)
		Settings.UITransparency = p1
		Fluent_1:ToggleTransparency(p1)
		UpdateFile()
	end })
do
	local lastNotifyPreview = 0
	SettingsTab:CreateSlider({
		Name = "Размер уведомлений (%)",
		Range = { 50, 180 },
		Increment = 5,
		CurrentValue = Settings.NotifyScale or 100,
		Callback = function(p1)
			Settings.NotifyScale = p1
			MOPSI.applyNotifyScale(p1 / 100)
			UpdateFile()
			local hasVisible = false
			for _, obj in ipairs(MOPSI.notifyToasts) do
				if obj and obj.Parent then
					hasVisible = true
					break
				end
			end
			if not hasVisible and os.clock() - lastNotifyPreview > 4 then
				lastNotifyPreview = os.clock()
				notifySuccess("MOPSI-Hub", "Размер уведомлений (%)")
			end
		end,
	})
end
if UserInputService.KeyboardEnabled then
	local menuBindBtn = nil
	local menuBindPill = nil
	local function syncMenuBindPill(waiting)
		if not menuBindPill or not menuBindPill.Parent then
			return
		end
		local pillStroke = menuBindPill:FindFirstChildOfClass("UIStroke")
		if waiting then
			menuBindPill.Text = "..."
			menuBindPill.TextColor3 = Color3.fromRGB(96, 205, 255)
			if pillStroke then
				pillStroke.Color = Color3.fromRGB(96, 205, 255)
			end
		else
			local curKey = Settings.MenuKeybind or "RightAlt"
			menuBindPill.Text = MOPSI.formatKeyName(curKey)
			menuBindPill.TextColor3 = Color3.fromRGB(255, 220, 90)
			if pillStroke then
				pillStroke.Color = Color3.fromRGB(255, 205, 55)
			end
		end
	end
	menuBindBtn = SettingsTab:CreateButton({
		Name = "Клавиша меню",
		Callback = function()
			if not menuBindPill then
				return
			end
			syncMenuBindPill(true)
			MOPSI.startKeyCapture(function(keyName)
				Settings.MenuKeybind = keyName
				UpdateFile()
				syncMenuBindPill(false)
			end, function()
				syncMenuBindPill(false)
			end)
		end,
	})
	if menuBindBtn and menuBindBtn.Frame then
		v122(menuBindBtn, 126)
		menuBindPill = Instance.new("TextLabel")
		menuBindPill.Name = "MenuKeybindPill"
		menuBindPill.Size = UDim2.fromOffset(78, 22)
		menuBindPill.Position = UDim2.new(1, -34, .5, 0)
		menuBindPill.AnchorPoint = Vector2.new(1, .5)
		menuBindPill.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
		menuBindPill.BackgroundTransparency = .2
		menuBindPill.BorderSizePixel = 0
		menuBindPill.Font = Enum.Font.GothamSemibold
		menuBindPill.TextSize = 11
		menuBindPill.TextTruncate = Enum.TextTruncate.AtEnd
		menuBindPill.ZIndex = 24
		menuBindPill.Parent = menuBindBtn.Frame
		local pillCorner = Instance.new("UICorner")
		pillCorner.CornerRadius = UDim.new(0, 6)
		pillCorner.Parent = menuBindPill
		local pillStroke = Instance.new("UIStroke")
		pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		pillStroke.Thickness = 1
		pillStroke.Parent = menuBindPill
		syncMenuBindPill(false)
		refreshUI(function()
			syncMenuBindPill(false)
		end)
	end
end
SettingsTab:CreateSection("Белый список (WhiteList)")
local v272 = SettingsTab.CreateParagraph
local v273 = table.concat
local WhiteListParagraph = v272(SettingsTab, { Title = "Участники:", Content = v273((getgenv()).Settings.WhiteList, ", ") })
local v274 = ""
local v275 = SettingsTab.CreateDropdown
local v276 = v275(SettingsTab, {
		Name = "Выбрать игрока для WhiteList",
		Options = v36(),
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			v274 = p1[1]:match("@([%w_]+)")
		end,
	})
table.insert(v35, v276)
SettingsTab:CreateButton({ Name = "Добавить в WhiteList", Callback = function()
		local v285 = v274 ~= ""
		if v285 then
			local v286 = table.find
			v285 = not v286((getgenv()).Settings.WhiteList, v274)
		end
		if v285 then
			local v286 = table.insert
			v286((getgenv()).Settings.WhiteList, v274)
			UpdateFile()
			local v287 = WhiteListParagraph
			local v288 = WhiteListParagraph.Set
			local v289 = table.concat
			v288(v287, { Title = "Участники:", Content = v289((getgenv()).Settings.WhiteList, ", ") })
			notifySuccess("WhiteList", "Игрок " .. (v274  .. " добавлен"))
		end
	end })
local v277 = SettingsTab.CreateDropdown
local v278 = v277(SettingsTab, {
		Name = "Удалить из WhiteList",
		Options = (getgenv()).Settings.WhiteList,
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v285 = p1[1]
			local v286 = table.find
			local v287 = v286((getgenv()).Settings.WhiteList, v285)
			if v287 then
				local v288 = table.remove
				v288((getgenv()).Settings.WhiteList, v287)
				UpdateFile()
				local v289 = WhiteListParagraph
				local v290 = WhiteListParagraph.Set
				local v291 = table.concat
				v290(v289, { Title = "Участники:", Content = v291((getgenv()).Settings.WhiteList, ", ") })
				notifySuccess("WhiteList", "Игрок " .. (v285  .. " удален"))
			end
		end,
	})
SettingsTab:CreateButton({ Name = "Обновить список удаления", Callback = function()
		local v285 = v278
		local v286 = v278.Refresh
		v286(v285, (getgenv()).Settings.WhiteList, true)
	end })
SettingsTab:CreateSection("Сервер и сброс")
SettingsTab:CreateButton({ Name = "Перезайти", Callback = function()
		(game:GetService("TeleportService")):Teleport(game.PlaceId)
	end })
SettingsTab:CreateButton({ Name = "Server Hop", Callback = function()
		serverHop(false)
	end })
SettingsTab:CreateButton({ Name = "Low Online", Callback = function()
		serverHop(true)
	end })
SettingsTab:CreateButton({ Name = "Выгрузить меню", Callback = function()
		if v1 then
			v1()
		end
	end })
SettingsTab:CreateButton({ Name = "Сбросить настройки", Callback = function()
		local removed = false
		if isfile and delfile then
			if isfile(MOPSI.configFile) then
				local ok = pcall(delfile, MOPSI.configFile)
				removed = removed or ok
			end
			if isfile("MOPSI-Hub/Animations_Settings.txt") then
				local ok = pcall(delfile, "MOPSI-Hub/Animations_Settings.txt")
				removed = removed or ok
			end
		end
		if removed then
			notifySuccess("Успех", "Файл настроек удален. Пожалуйста, перезапустите скрипт или перезайдите в игру.")
		else
			notifyError("Ошибка", "Файл настроек не найден или ваше ПО не поддерживает удаление файлов.")
		end
	end })
SettingsTab:CreateButton({ Name = "Сохранить текущие анимации (Файл)", Callback = function()
		local char = (game:GetService("Players")).LocalPlayer.Character
		local v285 = char and char:FindFirstChild("Animate")
		if v285 then
			local v286 = math.random(100000, 999999)
			local v287 = { "local Animate = game:GetService('Players').LocalPlayer.Character.Animate" }
			local v288 = function(p1, p2, p3)
					local v290 = p2 and ((p3 and p2:FindFirstChild(p3) or p2:FindFirstChildOfClass("Animation")))
					if v290 and v290:IsA("Animation") then
						table.insert(v287, p1  .. (" = '" .. (v290.AnimationId .. "'")))
					end
				end
			v288("Animate.idle.Animation1.AnimationId", v285:FindFirstChild("idle"), "Animation1")
			v288("Animate.idle.Animation2.AnimationId", v285:FindFirstChild("idle"), "Animation2")
			v288("Animate.run:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("run"))
			v288("Animate.walk:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("walk"))
			v288("Animate.jump:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("jump"))
			v288("Animate.climb:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("climb"))
			v288("Animate.fall:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("fall"))
			v288("Animate.swim:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("swim"))
			v288("Animate.swimidle:FindFirstChildOfClass('Animation').AnimationId", v285:FindFirstChild("swimidle"))
			local v289 = table.concat(v287, "\n")
			if writefile then
				local v290 = writefile
				v290((game:GetService("Players")).LocalPlayer.Name .. ("_Animations_" .. (v286  .. ".lua")), v289)
				local v291 = notifySuccess
				local v292 = (game:GetService("Players")).LocalPlayer.Name
				v291("Анимации " .. (v292  .. (" @" .. (game:GetService("Players")).LocalPlayer.DisplayName)), "сохранены в папку workspace!")
			elseif setclipboard then
				setclipboard(v289)
				local v290 = notifySuccess
				local v291 = (game:GetService("Players")).LocalPlayer.Name
				v290("Анимации " .. (v291  .. (" @" .. (game:GetService("Players")).LocalPlayer.DisplayName)), "скопированы в буфер обмена")
			else
				notifyError("Ошибка", "Экзекутор не поддерживает writefile и setclipboard")
			end
		else
			notifyError("Ошибка", "Персонаж или скрипт Animate не найдены")
		end
	end })
local v279 = ""
local v280 = {}
local v281 = ""
local function refreshScriptsList(p1)
	v280 = {}
	local v285 = {}
	local v286 = pairs
	local v287, v288, v289 = v286(game:GetDescendants())
	for k, v in v287, v288, v289 do
		pcall(function()
			if v:IsA("LocalScript") and v.Name ~= "Animate" then
				local v291 = v:GetFullName()
				local v292 = not p1
				if not v292 then
					local v293 = v291:lower()
					local v294 = (v291:lower()).find
					v292 = v294(v293, p1:lower())
				end
				if v292 then
					v280[v291] = v
					table.insert(v285, v291)
				end
			end
		end)
	end
	table.sort(v285)
	local v290 = v285
	return v290
end
SettingsTab:CreateSection("Локальные скрипты")
local ScriptsDropdown = SettingsTab:CreateDropdown({
		Name = "Выберите локальный скрипт",
		Options = {},
		CurrentOption = { "" },
		MultipleOptions = false,
		Callback = function(p1)
			local v285 = p1[1]
			v279 = v285
			local v286 = v280[v285]
			if v286 then
				notifySuccessTimed("Скрипт выбран", "Состояние: " .. ((v286.Disabled and "Выключен" or "Включен")), 2)
			end
		end,
	})
SettingsTab:CreateInput({ Name = "Поиск скрипта (название/путь)", PlaceholderText = "Название или путь", Callback = function(p1)
		v281 = p1
		local v285 = ScriptsDropdown
		local v286 = ScriptsDropdown.Refresh
		v286(v285, refreshScriptsList(v281), true)
	end })
SettingsTab:CreateButton({ Name = "Включить/Выключить выбранный скрипт", Callback = function()
		local v285 = v280[v279]
		if v285 then
			v285.Disabled = not v285.Disabled
			notifySuccess("Скрипт изменен", v285.Name .. (" теперь " .. ((v285.Disabled and "ВЫКЛЮЧЕН" or "ВКЛЮЧЕН"))))
		else
			notifyError("Ошибка", "Сначала выберите скрипт из списка!")
		end
	end })
SettingsTab:CreateButton({ Name = "Обновить список скриптов", Callback = function()
		local v285 = refreshScriptsList(v281)
		ScriptsDropdown:Refresh(v285, true)
		notifySuccess("Список обновлен", "Найдено локальных скриптов: " .. #v285)
	end })
local v282 = MOPSI.trackConn
v282((((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")):GetPropertyChangedSignal("MoveDirection")):Connect(function()
	if MOPSI.unloaded then
		return
	end
	if ((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")).MoveDirection.Magnitude > 0 then
		if v83() == "R15" then
			if _G.LoadAnim and not Settings.PlayAlways then
				(game:GetService("Players")).LocalPlayer.Character.Animate.Disabled = false
				_G.LoadAnim:Stop()
			end
		elseif _G.LoadAnim and not Settings.PlayAlways then
			_G.LoadAnim:Stop()
			v79()
		end
	end
end))
local function v283(p1)
	local v285 = p1 and p1:FindFirstChildOfClass("Humanoid")
	if v285 then
		local v286 = MOPSI.trackConn
		v286(v285.Died:Connect(function()
			local hrp = p1:FindFirstChild("HumanoidRootPart")
			if hrp then
				Settings.DeathPosition = hrp.CFrame
			end
		end))
	end
end
if LP.Character then
	v283(LP.Character)
end
local v284 = MOPSI.trackConn
v284(game.Players.LocalPlayer.CharacterAdded:Connect(function(p1)
	if MOPSI.unloaded then
		return
	end
	v45(p1)
	repeat
		task.wait()
	until MOPSI.unloaded or LP.Character and LP.Character:FindFirstChild("Animate")
	if MOPSI.unloaded then
		return
	end
	local hum = p1:WaitForChild("Humanoid")
	local hrp = p1:WaitForChild("HumanoidRootPart", 5)
	if MOPSI.unloaded or not p1.Parent then
		return
	end
	if not v200 then
		hum.WalkSpeed = Settings.WalkSpeed or 16
		hum.JumpPower = Settings.JumpPower or 50
	end
	if MOPSI.desiredHipHeight ~= nil then
		hum.HipHeight = MOPSI.desiredHipHeight
	end
	if MOPSI.desiredSit then
		hum.Sit = true
	end
	if MOPSI.desiredGravity ~= nil and not MOPSI.desiredSwim then
		Workspace.Gravity = MOPSI.desiredGravity
	end
	if MOPSI.desiredFOV ~= nil and Workspace.CurrentCamera then
		Workspace.CurrentCamera.FieldOfView = MOPSI.desiredFOV
	end
	v283(p1)
	if Settings.Refresh and Settings.DeathPosition and hrp then
		hrp.CFrame = Settings.DeathPosition
	end
	if v200 then
		v205 = hum.WalkSpeed
		v206 = hum.JumpPower
		hum.WalkSpeed = 0
		hum.JumpPower = 0
		if hrp then
			v207 = hrp.Anchored
			hrp.Anchored = true
		end
	end
	if Settings.Platform and (not v195 or not v195.Parent) then
		v199()
	end
	wait(.15)
	if MOPSI.unloaded or not p1.Parent then
		return
	end
	if MOPSI.desiredSwim and MOPSI.startAirSwim then
		MOPSI.startAirSwim()
	end
	if MOPSI.desiredInvisible and MOPSI.startInvis then
		MOPSI.startInvis()
	elseif Fly and MOPSI.refreshFly then
		MOPSI.refreshFly()
	end
	task.delay(.35, function()
		if MOPSI.unloaded or not p1.Parent or not hum.Parent then
			return
		end
		if not v200 then
			local targetHum = MOPSI.getActiveCharacter() and MOPSI.getActiveCharacter():FindFirstChildOfClass("Humanoid") or hum
			if targetHum then
				targetHum.WalkSpeed = Settings.WalkSpeed or 16
				targetHum.JumpPower = Settings.JumpPower or 50
				if MOPSI.desiredHipHeight ~= nil then
					targetHum.HipHeight = MOPSI.desiredHipHeight
				end
			end
		end
		if MOPSI.desiredFOV ~= nil and Workspace.CurrentCamera then
			Workspace.CurrentCamera.FieldOfView = MOPSI.desiredFOV
		end
	end)
	v78()
	if Settings.SelectedAnimation ~= "" and ((v83() == "R15" and Settings.SelectedAnimation ~= "Custom")) or Settings.LastEmote == "Play" and ((v83() == "R15" and Settings.SelectedAnimation ~= "Custom")) then
		local v286 = v69[Settings.SelectedAnimation].Idle or getOriginalAnimationId(1)
		local v287 = v69[Settings.SelectedAnimation].Idle2 or getOriginalAnimationId(2)
		local v288 = v69[Settings.SelectedAnimation].Idle3 or getOriginalAnimationId(3)
		local v289 = v69[Settings.SelectedAnimation].Walk or getOriginalAnimationId(4)
		local v290 = v69[Settings.SelectedAnimation].Run or getOriginalAnimationId(5)
		local v291 = v69[Settings.SelectedAnimation].Jump or getOriginalAnimationId(6)
		local v292 = v69[Settings.SelectedAnimation].Climb or getOriginalAnimationId(7)
		local v293 = v69[Settings.SelectedAnimation].Fall or getOriginalAnimationId(8)
		local v294 = v69[Settings.SelectedAnimation].Swim or getOriginalAnimationId(9)
		v80(v286, v287, v288, v289, v290, v291, v292, v293, v294, v69[Settings.SelectedAnimation].SwimIdle or getOriginalAnimationId(10), v69[Settings.SelectedAnimation].Weight, v69[Settings.SelectedAnimation].Weight2)
		if Settings.Custom.Wave then
			v81("wave", Settings.Custom.Wave)
		end
		if Settings.Custom.Laugh then
			v81("laugh", Settings.Custom.Laugh)
		end
		if Settings.Custom.Cheer then
			v81("cheer", Settings.Custom.Cheer)
		end
		if Settings.Custom.Point then
			v81("point", Settings.Custom.Point)
		end
		if Settings.Custom.Sit then
			v81("sit", Settings.Custom.Sit)
		end
		if Settings.Custom.Dance then
			v81("dance", Settings.Custom.Dance)
		end
		if Settings.Custom.Dance2 then
			v81("dance2", Settings.Custom.Dance2)
		end
		if Settings.Custom.Dance3 then
			v81("dance3", Settings.Custom.Dance3)
		end
		v79()
		local v295 = (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") or (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("AnimationController")
		local v296 = v295:GetPlayingAnimationTracks()
		local v297, v298, v299 = pairs(v296)
		for k, v in v297, v298, v299 do
			v:AdjustSpeed(Settings.AnimationSpeed)
		end
	elseif v69[Settings.Custom.Name] and ((((Settings.Custom.Idle or (Settings.Custom.Idle2 or (Settings.Custom.Idle3 or (Settings.Custom.Walk or (Settings.Custom.Run or (Settings.Custom.Jump or (Settings.Custom.Climb or (Settings.Custom.Fall or (Settings.Custom.Swim or Settings.Custom.SwimIdle)))))))))) and ((v69[Settings.Custom.Name].Weight and ((v69[Settings.Custom.Name].Weight2 and v83() == "R15")))))) then
		v80(Settings.Custom.Idle or OriginalAnimations[1], Settings.Custom.Idle2 or OriginalAnimations[2], Settings.Custom.Idle3 or (OriginalAnimations[3] or nil), Settings.Custom.Walk or OriginalAnimations[4], Settings.Custom.Run or OriginalAnimations[5], Settings.Custom.Jump or OriginalAnimations[6], Settings.Custom.Climb or OriginalAnimations[7], Settings.Custom.Fall or OriginalAnimations[8], Settings.Custom.Swim or OriginalAnimations[9], Settings.Custom.SwimIdle or OriginalAnimations[10], v69[Settings.Custom.Name].Weight, v69[Settings.Custom.Name].Weight2)
		if Settings.Custom.Wave then
			v81("wave", Settings.Custom.Wave)
		end
		if Settings.Custom.Laugh then
			v81("laugh", Settings.Custom.Laugh)
		end
		if Settings.Custom.Cheer then
			v81("cheer", Settings.Custom.Cheer)
		end
		if Settings.Custom.Point then
			v81("point", Settings.Custom.Point)
		end
		if Settings.Custom.Sit then
			v81("sit", Settings.Custom.Sit)
		end
		if Settings.Custom.Dance then
			v81("dance", Settings.Custom.Dance)
		end
		if Settings.Custom.Dance2 then
			v81("dance2", Settings.Custom.Dance2)
		end
		if Settings.Custom.Dance3 then
			v81("dance3", Settings.Custom.Dance3)
		end
		v79()
		local v286 = (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") or (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("AnimationController")
		local v287 = v286:GetPlayingAnimationTracks()
		local v288, v289, v290 = pairs(v287)
		for k, v in v288, v289, v290 do
			v:AdjustSpeed(Settings.AnimationSpeed)
		end
	end
	local v285 = MOPSI.trackConn
	v285((((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")):GetPropertyChangedSignal("MoveDirection")):Connect(function()
		if MOPSI.unloaded then
			return
		end
		if ((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid")).MoveDirection.Magnitude > 0 then
			if v83() == "R15" then
				if _G.LoadAnim and not Settings.PlayAlways then
					(game:GetService("Players")).LocalPlayer.Character.Animate.Disabled = false
					_G.LoadAnim:Stop()
				end
			elseif _G.LoadAnim and not Settings.PlayAlways then
				_G.LoadAnim:Stop()
				v79()
			end
		end
	end))
end))
if not (getgenv()).AlreadyLoaded then
	task.spawn(function()
		while not MOPSI.unloaded and task.wait() do
			if Settings.AnimationSpeedToggle and (((game:GetService("Players")).LocalPlayer.Character and (((game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid"))))) or Settings.AnimationSpeedToggle and (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("AnimationController") then
				local v285 = (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("Humanoid") or (game:GetService("Players")).LocalPlayer.Character:FindFirstChildOfClass("AnimationController")
				local v286 = v285:GetPlayingAnimationTracks()
				local v287, v288, v289 = pairs(v286)
				for k, v in v287, v288, v289 do
					v:AdjustSpeed(Settings.AnimationSpeed)
				end
			end
		end
	end)
end
if not (getgenv()).AlreadyLoaded then
	(getgenv()).AlreadyLoaded = true
end
_mopsiEnv.MOPSI_LOADING = nil
v1 = function()
		if MOPSI.unloaded then
			return
		end
		MOPSI.unloaded = true
		MOPSI.unloading = true
		MOPSI.desiredInvisible = false
		MOPSI.desiredSwim = false
		MOPSI.desiredSit = false
		MOPSI.desiredHipHeight = nil
		MOPSI.desiredGravity = nil
		MOPSI.desiredFOV = nil
		MOPSI.zoomLevel = 0
		if MOPSI.stopZoom then
			MOPSI.stopZoom()
		end
		Fly = false
		pcall(function()
			RunService:UnbindFromRenderStep("MOPSI_GyroCamera")
		end)
		pcall(function()
			RunService:UnbindFromRenderStep("MOPSI_FreeCam")
		end)
		pcall(function()
			RunService:UnbindFromRenderStep("MOPSI_InvisCam")
		end)
		local v285, v286, v287 = ipairs(MOPSI.toggles)
		for k, v in v285, v286, v287 do
			local v298, v299 = pcall(v.get)
			local v300 = v298
			local v301 = v299
			if v300 and v301 then
				pcall(v.set, false)
			end
		end
		local v288, v289, v290 = ipairs(MOPSI.cleanups)
		for k, v in v288, v289, v290 do
			pcall(v)
		end
		Settings.ESP = false
		Settings.ESP2 = false
		Settings.Crosshair = false
		Settings.Gyroscope = false
		Settings.WalkFling = false
		Settings.Noclip = false
		Settings.Platform = false
		Settings.Spin = false
		Settings.AntiFling = false
		Settings.AntiVoid = false
		Settings.AntiKill = false
		Settings.Xray = false
		Settings.ChatSpam = false
		Settings.AutoFarm = false
		Settings.InfJump = false
		Settings.FrogJump = false
		Settings.RandomAnim = false
		Settings.Refresh = false
		Settings.Day = false
		Settings.PlayAlways = false
		Settings.RapePlayer = false
		Settings.TwerkAss = false
		Settings.TwerkAss2 = false
		Settings.Annoy = false
		Settings.AnimationSpeedToggle = false
		Settings.ClickTeleport = false
		Settings.ClickToSelect = false
		Settings.Orbit = false
		Settings.Invisible = false;
		(getgenv()).LoopFlingAll = false;
		(getgenv()).FullBright = false
		LoopGoTo = false
		Fly = false
		pcall(v53)
		pcall(v55)
		pcall(v78)
		if v11 then
			pcall(function()
				v11:Destroy()
			end)
			local v298 = nil
			v11 = v298
		end
		local v291, v292, v293 = ipairs(MOPSI.espEntries)
		for k, v in v291, v292, v293 do
			if v.conn then
				pcall(function()
					v.conn:Disconnect()
				end)
			end
			if v.highlight then
				pcall(function()
					v.highlight:Destroy()
				end)
			end
			if v.billboard then
				pcall(function()
					v.billboard:Destroy()
				end)
			end
		end
		table.clear(MOPSI.espEntries)
		local v294, v295, v296 = ipairs(MOPSI.conns)
		for k, v in v294, v295, v296 do
			pcall(function()
				v:Disconnect()
			end)
		end
		table.clear(MOPSI.conns)
		pcall(MOPSI.restoreESP2)
		pcall(MOPSI.restoreXray)
		pcall(MOPSI.restoreAntiKill)
		pcall(MOPSI.restoreAntiFling)
		if crosshairGui then
			pcall(function()
				crosshairGui:Destroy()
			end)
		end
		pcall(function()
			local Lighting2 = game:GetService("Lighting")
			local v298, v299, v300 = ipairs({
					"NiggaFly",
					"niggANOclip",
					"ViewNIG",
					"nigga",
					"niggaAnnoy",
				})
			for k, v in v298, v299, v300 do
				local v305 = Lighting2:FindFirstChild(v)
				if v305 then
					v305:Destroy()
				end
			end
			local v301 = ipairs
			local v302, v303, v304 = v301(Lighting2:GetChildren())
			for k, v in v302, v303, v304 do
				if v:IsA("Part") and v.Name:sub(1, 4) == "What" then
					v:Destroy()
				end
			end
			local swimaaaaa = Workspace:FindFirstChild("Swimaaaaa")
			if swimaaaaa then
				swimaaaaa:Destroy()
			end
			local viewNIG = Workspace:FindFirstChild("ViewNIG")
			if viewNIG then
				viewNIG:Destroy()
			end
			local mOPSI_InvisGhost = Workspace:FindFirstChild("MOPSI_InvisGhost")
			if mOPSI_InvisGhost then
				mOPSI_InvisGhost:Destroy()
			end
		end)
		pcall(function()
			local Lighting2 = game:GetService("Lighting")
			if MOPSI.orig.Ambient then
				Lighting2.Ambient = MOPSI.orig.Ambient
			end
			if MOPSI.orig.OutdoorAmbient then
				Lighting2.OutdoorAmbient = MOPSI.orig.OutdoorAmbient
			end
			if MOPSI.orig.Brightness then
				Lighting2.Brightness = MOPSI.orig.Brightness
			end
			if MOPSI.orig.ClockTime then
				Lighting2.ClockTime = MOPSI.orig.ClockTime
			end
			if MOPSI.orig.FogEnd then
				Lighting2.FogEnd = MOPSI.orig.FogEnd
			end
		end)
		pcall(function()
			if MOPSI.orig.Gravity then
				Workspace.Gravity = MOPSI.orig.Gravity
			end
			local v298 = nil
			if MOPSI.orig.FPDH ~= v298 then
				v298 = MOPSI
				Workspace.FallenPartsDestroyHeight = v298.orig.FPDH
			end
			if MOPSI.orig.MaxZoom then
				v298 = MOPSI.orig
				LP.CameraMaxZoomDistance = v298.MaxZoom
			end
			local cam2 = Workspace.CurrentCamera
			if cam2 then
				v298 = Enum
				cam2.CameraType = v298.CameraType.Custom
				if MOPSI.orig.FOV then
					cam2.FieldOfView = MOPSI.orig.FOV
				end
			end
		end)
		pcall(function()
			local char = LP.Character
			local v298 = char and char:FindFirstChildOfClass("Humanoid")
			local v299 = char and char:FindFirstChild("HumanoidRootPart")
			if v299 then
				v299.Anchored = false
				v299.AssemblyLinearVelocity = Vector3.zero
				v299.AssemblyAngularVelocity = Vector3.zero
				v299.Velocity = Vector3.zero
				v299.RotVelocity = Vector3.zero
			end
			if v298 then
				v298.PlatformStand = false
				v298.Sit = false
				if MOPSI.orig.WalkSpeed then
					v298.WalkSpeed = MOPSI.orig.WalkSpeed
				end
				if MOPSI.orig.JumpPower then
					v298.JumpPower = MOPSI.orig.JumpPower
				end
				if MOPSI.orig.HipHeight then
					v298.HipHeight = MOPSI.orig.HipHeight
				end
				local v300 = Enum.HumanoidStateType:GetEnumItems()
				local v301, v302, v303 = ipairs(v300)
				for k, v in v301, v302, v303 do
					if v ~= Enum.HumanoidStateType.None then
						pcall(function()
							v298:SetStateEnabled(v, true)
						end)
					end
				end
				local cam2 = Workspace.CurrentCamera
				if cam2 then
					cam2.CameraSubject = v298
				end
			end
			if char then
				local v300 = ipairs
				local v301, v302, v303 = v300(char:GetChildren())
				for k, v in v301, v302, v303 do
					if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
						v.CanCollide = true
					end
				end
				local animate = char:FindFirstChild("Animate")
				if animate then
					animate.Disabled = false
					if (getgenv()).OriginalAnimations then
						pcall(function()
							local v304 = animate.idle.Animation1
							v304.AnimationId = (getgenv()).OriginalAnimations[1] or ""
						end)
						pcall(function()
							local v304 = animate.idle.Animation2
							v304.AnimationId = (getgenv()).OriginalAnimations[2] or ""
						end)
						pcall(function()
							local pose = animate:FindFirstChild("pose")
							local v304 = pose and pose:FindFirstChildOfClass("Animation")
							if v304 then
								v304.AnimationId = (getgenv()).OriginalAnimations[3] or ""
							end
						end)
						pcall(function()
							local animation = animate.walk:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[4] or ""
						end)
						pcall(function()
							local animation = animate.run:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[5] or ""
						end)
						pcall(function()
							local animation = animate.jump:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[6] or ""
						end)
						pcall(function()
							local animation = animate.climb:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[7] or ""
						end)
						pcall(function()
							local animation = animate.fall:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[8] or ""
						end)
						pcall(function()
							local animation = animate.swim:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[9] or ""
						end)
						pcall(function()
							local animation = animate.swimidle:FindFirstChildOfClass("Animation")
							animation.AnimationId = (getgenv()).OriginalAnimations[10] or ""
						end)
					end
				end
			end
		end)
		local v297 = nil;
		(getgenv()).AlreadyLoaded = v297
		_mopsiEnv.MOPSI_LOADING = nil
		_mopsiEnv.MOPSI_NOTIFY_ERR = nil
		MOPSI.invisModel = nil
		pcall(function()
			if Window and Window.HideButton then
				Window.HideButton:Destroy()
			end
			if Window and Window.Root then
				Window.Root:Destroy()
			end
			if Fluent_1 and Fluent_1.GUI then
				Fluent_1.GUI:Destroy()
			end
			if Fluent_1 and Fluent_1.Unload then
				Fluent_1:Unload()
			end
		end)
	end
