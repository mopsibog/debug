local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local BASE_DIR = "MOPSI-Hub"
local LOCAL_SCRIPT = BASE_DIR .. "/mopsi.lua"
local LOCAL_VERSION = BASE_DIR .. "/version.txt"
local LOCAL_IMAGE = BASE_DIR .. "/mops.jpg"
local LEGACY_IMAGE = "mops.jpg"
local CONFIG_FILE = BASE_DIR .. "/mopsi_config.txt"

local VERSION_URL = "https://raw.githubusercontent.com/mopsibog/MOPSI-Hub/refs/heads/main/version.txt"
local SCRIPT_URL = "https://raw.githubusercontent.com/mopsibog/MOPSI-Hub/refs/heads/main/mopsi.lua"
local IMAGE_URL = "https://raw.githubusercontent.com/mopsibog/MOPSI-Hub/refs/heads/main/mops.jpg"

local hasFS = isfolder and makefolder and isfile and readfile and writefile

local isRu = false
local savedTheme = "Darker"
local savedPalette = nil
if isfile and readfile and isfile(CONFIG_FILE) then
	local okCfg, rawCfg = pcall(readfile, CONFIG_FILE)
	if okCfg and type(rawCfg) == "string" and rawCfg ~= "" then
		local okDec, cfg = pcall(HttpService.JSONDecode, HttpService, rawCfg)
		if okDec and type(cfg) == "table" then
			if cfg.Language == "Русский" then
				isRu = true
			end
			if type(cfg.Theme) == "string" and cfg.Theme ~= "" then
				savedTheme = cfg.Theme
			end
			if type(cfg.ThemePalette) == "table" then
				savedPalette = cfg.ThemePalette
			end
		end
	end
end

local _mopsiEnv = (type(getgenv) == "function" and getgenv()) or _G
if (type(_mopsiEnv.MOPSI_LOADING) == "number" and os.clock() - _mopsiEnv.MOPSI_LOADING < 30) or _mopsiEnv.AlreadyLoaded then
	local msg = isRu and "Меню уже запущено! Выгрузите его в настройках, чтобы открыть лоадер." or "Menu is already running! Unload it in Settings to open the loader."
	local title = isRu and "MOPSI-Hub — Ошибка" or "MOPSI-Hub — Error"
	if type(_mopsiEnv.MOPSI_NOTIFY_ERR) == "function" then
		pcall(_mopsiEnv.MOPSI_NOTIFY_ERR, title, msg)
	else
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = title,
				Text = msg,
				Duration = 4,
			})
		end)
	end
	return
end

local L = isRu and {
	title = "MOPSI-Hub",
	subtitle = "by @FAUSTssg",
	ready = "Готов к запуску",
	noCache = "Локальный кэш не найден",
	localVer = "Локальная версия: ",
	checking = "Проверка обновлений...",
	upToDate = "Установлена актуальная версия: ",
	updateAvail = "Доступно обновление: ",
	downloading = "Скачивание скрипта",
	updating = "Обновление",
	compiling = "Компиляция скрипта...",
	loadingMenu = "Загрузка меню...",
	loaded = "Меню загружено!",
	offline = "Нет сети. Запуск из кэша...",
	btnCheck = "Проверить обновления",
	btnUpdateLaunch = "Обновить и запустить",
	btnDownloadLaunch = "Скачать и запустить",
	btnLaunch = "Запустить",
	btnLaunchCache = "Запустить (кэш)",
	errPrefix = "Ошибка: ",
	errEmpty = "Пустой или слишком короткий файл скрипта",
	errHtml = "Получена страница ошибки вместо скрипта",
	errDownload = "Не удалось скачать скрипт",
	errUpdate = "Не удалось загрузить обновление",
	errConnect = "Не удалось подключиться к GitHub",
} or {
	title = "MOPSI-Hub",
	subtitle = "by @FAUSTssg",
	ready = "Ready to launch",
	noCache = "No local cache found",
	localVer = "Local version: ",
	checking = "Checking for updates...",
	upToDate = "Up to date: ",
	updateAvail = "Update available: ",
	downloading = "Downloading script",
	updating = "Updating",
	compiling = "Compiling script...",
	loadingMenu = "Loading menu...",
	loaded = "Menu loaded!",
	offline = "Offline. Launching cache...",
	btnCheck = "Check Updates",
	btnUpdateLaunch = "Update & Launch",
	btnDownloadLaunch = "Download & Launch",
	btnLaunch = "Launch",
	btnLaunchCache = "Launch (Cache)",
	errPrefix = "Error: ",
	errEmpty = "Empty or too short script file",
	errHtml = "Received error page instead of script",
	errDownload = "Failed to download script",
	errUpdate = "Failed to download update",
	errConnect = "Failed to connect to GitHub",
}

local THEMES = {
	Darker = {
		Bg = Color3.fromRGB(20, 20, 22),
		Header = Color3.fromRGB(26, 26, 30),
		Element = Color3.fromRGB(36, 36, 42),
		Border = Color3.fromRGB(58, 58, 66),
		Accent = Color3.fromRGB(96, 205, 255),
		AccentText = Color3.fromRGB(16, 22, 28),
		Text = Color3.fromRGB(242, 242, 245),
		SubText = Color3.fromRGB(170, 174, 184),
	},
	Dark = {
		Bg = Color3.fromRGB(30, 30, 34),
		Header = Color3.fromRGB(36, 36, 41),
		Element = Color3.fromRGB(46, 46, 52),
		Border = Color3.fromRGB(70, 70, 78),
		Accent = Color3.fromRGB(96, 205, 255),
		AccentText = Color3.fromRGB(16, 22, 28),
		Text = Color3.fromRGB(242, 242, 245),
		SubText = Color3.fromRGB(175, 178, 188),
	},
	Light = {
		Bg = Color3.fromRGB(242, 242, 246),
		Header = Color3.fromRGB(230, 231, 237),
		Element = Color3.fromRGB(218, 220, 228),
		Border = Color3.fromRGB(185, 188, 198),
		Accent = Color3.fromRGB(0, 103, 192),
		AccentText = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(24, 24, 28),
		SubText = Color3.fromRGB(95, 98, 108),
	},
	Amethyst = {
		Bg = Color3.fromRGB(24, 20, 32),
		Header = Color3.fromRGB(32, 26, 42),
		Element = Color3.fromRGB(44, 36, 58),
		Border = Color3.fromRGB(78, 62, 105),
		Accent = Color3.fromRGB(170, 115, 255),
		AccentText = Color3.fromRGB(18, 14, 26),
		Text = Color3.fromRGB(242, 240, 248),
		SubText = Color3.fromRGB(178, 168, 198),
	},
	Aqua = {
		Bg = Color3.fromRGB(18, 28, 32),
		Header = Color3.fromRGB(24, 36, 42),
		Element = Color3.fromRGB(34, 50, 58),
		Border = Color3.fromRGB(58, 86, 98),
		Accent = Color3.fromRGB(65, 220, 225),
		AccentText = Color3.fromRGB(12, 22, 26),
		Text = Color3.fromRGB(238, 246, 248),
		SubText = Color3.fromRGB(164, 188, 195),
	},
	Rose = {
		Bg = Color3.fromRGB(28, 20, 24),
		Header = Color3.fromRGB(36, 26, 32),
		Element = Color3.fromRGB(50, 36, 44),
		Border = Color3.fromRGB(88, 60, 74),
		Accent = Color3.fromRGB(255, 110, 155),
		AccentText = Color3.fromRGB(26, 14, 18),
		Text = Color3.fromRGB(246, 240, 243),
		SubText = Color3.fromRGB(192, 168, 178),
	},
}

local COLORS = THEMES[savedTheme] or THEMES.Darker
if savedPalette then
	local function fromArr(arr, fb)
		if type(arr) == "table" and type(arr[1]) == "number" and type(arr[2]) == "number" and type(arr[3]) == "number" then
			return Color3.fromRGB(math.clamp(arr[1], 0, 255), math.clamp(arr[2], 0, 255), math.clamp(arr[3], 0, 255))
		end
		return fb
	end
	local acc = fromArr(savedPalette.Accent, COLORS.Accent)
	local lum = acc.R * 0.299 + acc.G * 0.587 + acc.B * 0.114
	COLORS = {
		Bg = fromArr(savedPalette.Bg, COLORS.Bg),
		Header = fromArr(savedPalette.Header, COLORS.Header),
		Element = fromArr(savedPalette.Element, COLORS.Element),
		Border = fromArr(savedPalette.Border, COLORS.Border),
		Accent = acc,
		AccentText = lum > 0.62 and Color3.fromRGB(18, 20, 24) or Color3.fromRGB(245, 245, 248),
		Text = fromArr(savedPalette.Text, COLORS.Text),
		SubText = fromArr(savedPalette.SubText, COLORS.SubText),
	}
end
COLORS.Error = Color3.fromRGB(245, 95, 95)
COLORS.Success = Color3.fromRGB(95, 220, 140)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("MopsiHubLoader_Dark")
if oldGui then
	pcall(function() oldGui:Destroy() end)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MopsiHubLoader_Dark"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 100
screenGui.Parent = playerGui

local cam0 = workspace.CurrentCamera
local vs0 = cam0 and cam0.ViewportSize or Vector2.new(1280, 720)
local curW = 330
local curH = 212
local MINI_H = 40
local MIN_W = 260
local MIN_H = 190

local card = Instance.new("Frame")
card.Name = "LoaderCard"
card.Size = UDim2.fromOffset(curW, curH)
card.Position = UDim2.fromOffset(math.max(4, math.floor((vs0.X - curW) * 0.5)), math.max(4, math.floor((vs0.Y - curH) * 0.5)))
card.BackgroundColor3 = COLORS.Bg
card.BackgroundTransparency = 0.05
card.BorderSizePixel = 0
card.ClipsDescendants = true
card.Parent = screenGui

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 8)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = COLORS.Border
cardStroke.Thickness = 1
cardStroke.Transparency = 0.35
cardStroke.Parent = card

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, MINI_H)
header.BackgroundColor3 = COLORS.Header
header.BackgroundTransparency = 0.25
header.BorderSizePixel = 0
header.Parent = card

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.BackgroundColor3 = COLORS.Border
headerLine.BackgroundTransparency = 0.45
headerLine.BorderSizePixel = 0
headerLine.Parent = header

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -84, 0, 18)
titleLabel.Position = UDim2.fromOffset(12, 4)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.RobotoMono
titleLabel.TextSize = 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.TextColor3 = COLORS.Text
titleLabel.Text = L.title
titleLabel.ZIndex = 2
titleLabel.Parent = header

local subLabel = Instance.new("TextLabel")
subLabel.Size = UDim2.new(1, -84, 0, 14)
subLabel.Position = UDim2.fromOffset(12, 22)
subLabel.BackgroundTransparency = 1
subLabel.Font = Enum.Font.RobotoMono
subLabel.TextSize = 11
subLabel.TextXAlignment = Enum.TextXAlignment.Left
subLabel.TextColor3 = COLORS.SubText
subLabel.Text = L.subtitle
subLabel.ZIndex = 2
subLabel.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(28, 28)
minBtn.Position = UDim2.new(1, -36, 0.5, 0)
minBtn.AnchorPoint = Vector2.new(0, 0.5)
minBtn.BackgroundColor3 = COLORS.Element
minBtn.BorderSizePixel = 0
minBtn.Font = Enum.Font.RobotoMono
minBtn.TextSize = 16
minBtn.TextColor3 = COLORS.Text
minBtn.Text = "-"
minBtn.ZIndex = 3
minBtn.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minBtn

local body = Instance.new("Frame")
body.Name = "Body"
body.Size = UDim2.new(1, -24, 1, -52)
body.Position = UDim2.fromOffset(12, 46)
body.BackgroundTransparency = 1
body.Parent = card

local verLabel = Instance.new("TextLabel")
verLabel.Size = UDim2.new(1, 0, 0, 18)
verLabel.Position = UDim2.fromOffset(0, 2)
verLabel.BackgroundTransparency = 1
verLabel.Font = Enum.Font.RobotoMono
verLabel.TextSize = 12
verLabel.TextXAlignment = Enum.TextXAlignment.Left
verLabel.TextColor3 = COLORS.SubText
verLabel.Text = ""
verLabel.Parent = body

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 1, -104)
statusLabel.Position = UDim2.fromOffset(0, 22)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.RobotoMono
statusLabel.TextSize = 13
statusLabel.TextWrapped = true
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextYAlignment = Enum.TextYAlignment.Top
statusLabel.TextColor3 = COLORS.Text
statusLabel.Text = L.ready
statusLabel.Parent = body

local progressBg = Instance.new("Frame")
progressBg.Size = UDim2.new(1, 0, 0, 6)
progressBg.Position = UDim2.new(0, 0, 1, -80)
progressBg.BackgroundColor3 = COLORS.Element
progressBg.BorderSizePixel = 0
progressBg.Parent = body

local pbCorner = Instance.new("UICorner")
pbCorner.CornerRadius = UDim.new(1, 0)
pbCorner.Parent = progressBg

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.BackgroundColor3 = COLORS.Accent
progressFill.BorderSizePixel = 0
progressFill.Parent = progressBg

local pfCorner = Instance.new("UICorner")
pfCorner.CornerRadius = UDim.new(1, 0)
pfCorner.Parent = progressFill

local function makeBtn(text, pos, size, isPrimary)
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = isPrimary and COLORS.Accent or COLORS.Element
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.RobotoMono
	btn.TextSize = 13
	btn.TextColor3 = isPrimary and COLORS.AccentText or COLORS.Text
	btn.Text = text
	btn.AutoButtonColor = true
	btn.Parent = body

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = btn

	if not isPrimary then
		local st = Instance.new("UIStroke")
		st.Color = COLORS.Border
		st.Thickness = 1
		st.Parent = btn
	end
	return btn
end

local primaryBtn = makeBtn(L.btnUpdateLaunch, UDim2.new(0, 0, 1, -70), UDim2.new(1, 0, 0, 34), true)
local checkBtn = makeBtn(L.btnCheck, UDim2.new(0, 0, 1, -32), UDim2.new(0.5, -4, 0, 32), false)
local cacheBtn = makeBtn(L.btnLaunchCache, UDim2.new(0.5, 4, 1, -32), UDim2.new(0.5, -4, 0, 32), false)

local resizeHandle = Instance.new("TextButton")
resizeHandle.Name = "LoaderResizeHandle"
resizeHandle.Size = UDim2.fromOffset(22, 22)
resizeHandle.Position = UDim2.fromScale(1, 1)
resizeHandle.AnchorPoint = Vector2.new(1, 1)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Text = ""
resizeHandle.AutoButtonColor = false
resizeHandle.Active = true
resizeHandle.ZIndex = 20
resizeHandle.Parent = card
for _, spec in ipairs({ { 11, -6, -6 }, { 6, -4, -4 } }) do
	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(spec[1], 1.5)
	bar.Position = UDim2.new(1, spec[2], 1, spec[3])
	bar.AnchorPoint = Vector2.new(0.5, 0.5)
	bar.Rotation = -45
	bar.BackgroundColor3 = COLORS.SubText
	bar.BorderSizePixel = 0
	bar.Active = false
	bar.ZIndex = 21
	bar.Parent = resizeHandle
end

local minimized = false

minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	minBtn.Text = minimized and "+" or "-"
	body.Visible = not minimized
	headerLine.Visible = not minimized
	resizeHandle.Visible = not minimized
	TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(curW, minimized and MINI_H or curH),
	}):Play()
end)

do
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = Vector2.zero

	local resizing = false
	local resizeInput = nil
	local resizeStart = Vector2.zero
	local resizeStartW = curW
	local resizeStartH = curH

	header.InputBegan:Connect(function(inp)
		if resizing or inp.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			local ap = card.AbsolutePosition
			startPos = Vector2.new(math.round(ap.X), math.round(ap.Y))
			card.Position = UDim2.fromOffset(startPos.X, startPos.Y)
			dragging = true
			dragInput = inp
			dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
		end
	end)

	resizeHandle.InputBegan:Connect(function(inp)
		if minimized or dragging or inp.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			local ap = card.AbsolutePosition
			card.Position = UDim2.fromOffset(math.round(ap.X), math.round(ap.Y))
			resizing = true
			resizeInput = inp
			resizeStart = Vector2.new(inp.Position.X, inp.Position.Y)
			resizeStartW = curW
			resizeStartH = curH
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseMovement)) then
			local deltaX = inp.Position.X - dragStart.X
			local deltaY = inp.Position.Y - dragStart.Y
			local cam = workspace.CurrentCamera
			local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local activeH = minimized and MINI_H or curH
			local nx = math.clamp(math.round(startPos.X + deltaX), 4, math.max(4, math.floor(vs.X - curW - 4)))
			local ny = math.clamp(math.round(startPos.Y + deltaY), 4, math.max(4, math.floor(vs.Y - activeH - 4)))
			card.Position = UDim2.fromOffset(nx, ny)
		elseif resizing and not minimized and (inp == resizeInput or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseMovement)) then
			local cam = workspace.CurrentCamera
			local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local ap = card.AbsolutePosition
			local maxW = math.max(MIN_W, math.floor(vs.X - ap.X - 4))
			local maxH = math.max(MIN_H, math.floor(vs.Y - ap.Y - 4))
			curW = math.clamp(math.round(resizeStartW + (inp.Position.X - resizeStart.X)), MIN_W, math.min(620, maxW))
			curH = math.clamp(math.round(resizeStartH + (inp.Position.Y - resizeStart.Y)), MIN_H, math.min(440, maxH))
			card.Size = UDim2.fromOffset(curW, curH)
		end
	end)

	UserInputService.InputEnded:Connect(function(inp)
		if dragging and (inp == dragInput or (dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseButton1)) then
			dragging = false
			dragInput = nil
		end
		if resizing and (inp == resizeInput or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and inp.UserInputType == Enum.UserInputType.MouseButton1)) then
			resizing = false
			resizeInput = nil
		end
	end)
end

local function setStatus(msg, pct, col)
	statusLabel.Text = msg
	statusLabel.TextColor3 = col or COLORS.Text
	if pct ~= nil then
		TweenService:Create(progressFill, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromScale(math.clamp(pct, 0, 1), 1),
		}):Play()
	end
end

local function trimVersion(raw)
	if type(raw) ~= "string" then
		return nil
	end
	local clean = raw:gsub("^\239\187\191", ""):gsub("%s+", "")
	if clean == "" or #clean > 64 then
		return nil
	end
	local lower = clean:lower()
	if lower:sub(1, 1) == "<" or lower:find("^404:") then
		return nil
	end
	if not clean:match("^[%w%.%-_]+$") then
		return nil
	end
	return clean
end

local function fetchUrl(url, cacheTag)
	local sep = url:find("?", 1, true) and "&" or "?"
	local fullUrl = url .. sep .. "t=" .. tostring(os.time()) .. (cacheTag and ("&v=" .. tostring(cacheTag)) or "")
	local ok, bodyRes = pcall(function()
		return game:HttpGet(fullUrl)
	end)
	if ok and type(bodyRes) == "string" and bodyRes ~= "" then
		return bodyRes
	end
	local req = request or http_request or (syn and syn.request)
	if req then
		local rOk, res = pcall(req, { Url = fullUrl, Method = "GET" })
		if rOk and type(res) == "table" and (res.StatusCode == nil or (res.StatusCode >= 200 and res.StatusCode < 300)) and type(res.Body) == "string" and res.Body ~= "" then
			return res.Body
		end
	end
	return nil
end

local function isValidJpg(raw)
	return type(raw) == "string" and #raw > 1000 and raw:sub(1, 2) == "\255\216"
end

local function refreshCachedImage(cacheTag)
	if not hasFS then
		return false
	end
	local imgData = fetchUrl(IMAGE_URL, cacheTag)
	if not isValidJpg(imgData) then
		return false
	end
	if delfile then
		if isfile(LOCAL_IMAGE) then
			pcall(delfile, LOCAL_IMAGE)
		end
		if isfile(LEGACY_IMAGE) then
			pcall(delfile, LEGACY_IMAGE)
		end
	end
	if pcall(writefile, LOCAL_IMAGE, imgData) then
		return true
	end
	return pcall(writefile, LEGACY_IMAGE, imgData)
end

local function compileScript(code)
	if type(code) ~= "string" or #code < 200 then
		return nil, L.errEmpty
	end
	local low = code:sub(1, 64):lower()
	if low:find("^%s*<") or low:find("^%s*404:") then
		return nil, L.errHtml
	end
	return loadstring(code)
end

local function getLocalInfo()
	if not hasFS then
		return false, nil
	end
	local hasScript = isfile(LOCAL_SCRIPT)
	local localVer = nil
	if isfile(LOCAL_VERSION) then
		local okVer, rawVer = pcall(readfile, LOCAL_VERSION)
		if okVer then
			localVer = trimVersion(rawVer)
		end
	end
	return hasScript, localVer
end

local busy = false
local remoteChecked = false
local lastRemoteVer = nil

local function setButtonsEnabled(enabled)
	primaryBtn.Active = enabled
	checkBtn.Active = enabled
	cacheBtn.Active = enabled
	primaryBtn.BackgroundTransparency = enabled and 0 or 0.45
	checkBtn.BackgroundTransparency = enabled and 0 or 0.45
	cacheBtn.BackgroundTransparency = enabled and 0 or 0.45
end

local function syncButtonLayout()
	local hasCache, localVer = getLocalInfo()
	verLabel.Text = hasCache and (L.localVer .. (localVer or "?")) or L.noCache
	if not hasCache then
		cacheBtn.Visible = false
		checkBtn.Size = UDim2.new(1, 0, 0, 32)
		primaryBtn.Text = L.btnDownloadLaunch
	else
		cacheBtn.Visible = true
		checkBtn.Size = UDim2.new(0.5, -4, 0, 32)
		if remoteChecked and lastRemoteVer and localVer == lastRemoteVer then
			primaryBtn.Text = L.btnLaunch .. " (" .. lastRemoteVer .. ")"
		else
			primaryBtn.Text = L.btnUpdateLaunch
		end
	end
end

syncButtonLayout()

local function closeLoaderAfterMenu()
	setStatus(L.loaded, 1, COLORS.Success)
	task.wait(0.4)
	TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	for _, d in ipairs(card:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			TweenService:Create(d, TweenInfo.new(0.2), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		elseif d:IsA("Frame") then
			TweenService:Create(d, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
		elseif d:IsA("UIStroke") then
			TweenService:Create(d, TweenInfo.new(0.2), { Transparency = 1 }):Play()
		end
	end
	task.wait(0.28)
	if screenGui and screenGui.Parent then
		screenGui:Destroy()
	end
end

local function executeCompiled(fn)
	setStatus(L.loadingMenu, 0.85, COLORS.Text)
	task.wait(0.05)
	local okRun, runErr = pcall(fn)
	if okRun then
		closeLoaderAfterMenu()
	else
		busy = false
		setButtonsEnabled(true)
		setStatus(L.errPrefix .. tostring(runErr), 0, COLORS.Error)
		warn("Mopsi Loader Error: " .. tostring(runErr))
	end
end

local function runCheckOnly()
	if busy then
		return
	end
	busy = true
	setButtonsEnabled(false)
	setStatus(L.checking, 0.25, COLORS.Text)
	task.spawn(function()
		local remoteRaw = fetchUrl(VERSION_URL)
		local remoteVer = trimVersion(remoteRaw)
		local hasCache, localVer = getLocalInfo()
		remoteChecked = true
		lastRemoteVer = remoteVer
		if not remoteVer then
			setStatus(L.errConnect, 0, COLORS.Error)
		elseif hasCache and localVer == remoteVer then
			setStatus(L.upToDate .. remoteVer, 1, COLORS.Success)
		else
			local msg = (hasCache and localVer) and (L.updateAvail .. localVer .. " -> " .. remoteVer) or (L.updateAvail .. remoteVer)
			setStatus(msg, 0.5, COLORS.Accent)
		end
		syncButtonLayout()
		busy = false
		setButtonsEnabled(true)
	end)
end

local function runUpdateAndLaunch(forceCacheOnly)
	if busy then
		return
	end
	busy = true
	setButtonsEnabled(false)

	task.spawn(function()
		local ok, err = pcall(function()
			local hasCache, localVer = getLocalInfo()

			if forceCacheOnly and hasFS and hasCache then
				setStatus(L.compiling, 0.55, COLORS.Text)
				local okRead, cachedCode = pcall(readfile, LOCAL_SCRIPT)
				local cachedFn, compileErr = compileScript(okRead and cachedCode or nil)
				if not cachedFn then
					error(compileErr or L.errEmpty)
				end
				executeCompiled(cachedFn)
				return
			end

			setStatus(L.checking, 0.15, COLORS.Text)
			local remoteVer = lastRemoteVer
			if not remoteChecked or not remoteVer then
				remoteVer = trimVersion(fetchUrl(VERSION_URL))
				remoteChecked = true
				lastRemoteVer = remoteVer
			end

			if hasFS then
				if not isfolder(BASE_DIR) then
					pcall(makefolder, BASE_DIR)
				end

				if remoteVer and hasCache and localVer == remoteVer then
					setStatus(L.compiling, 0.55, COLORS.Text)
					local okRead, cachedCode = pcall(readfile, LOCAL_SCRIPT)
					local cachedFn = okRead and compileScript(cachedCode) or nil
					if cachedFn then
						executeCompiled(cachedFn)
						return
					end
				end

				if remoteVer then
					local dlMsg = hasCache and (L.updating .. " (" .. (localVer and (localVer .. " -> ") or "") .. remoteVer .. ")...") or (L.downloading .. " (" .. remoteVer .. ")...")
					setStatus(dlMsg, 0.35, COLORS.Text)
					local newCode = fetchUrl(SCRIPT_URL, remoteVer)
					setStatus(L.compiling, 0.65, COLORS.Text)
					local compiledFn, compileErr = compileScript(newCode)
					if compiledFn then
						if hasCache and delfile then
							pcall(delfile, LOCAL_SCRIPT)
						end
						refreshCachedImage(remoteVer)
						pcall(writefile, LOCAL_SCRIPT, newCode)
						pcall(writefile, LOCAL_VERSION, remoteVer)
						executeCompiled(compiledFn)
						return
					elseif hasCache then
						setStatus(L.offline, 0.55, COLORS.SubText)
						local okRead, cachedCode = pcall(readfile, LOCAL_SCRIPT)
						local fallbackFn = okRead and compileScript(cachedCode) or nil
						if fallbackFn then
							executeCompiled(fallbackFn)
							return
						end
						error(compileErr or L.errUpdate)
					else
						error(compileErr or L.errDownload)
					end
				else
					if hasCache then
						setStatus(L.offline, 0.55, COLORS.Text)
						local okRead, cachedCode = pcall(readfile, LOCAL_SCRIPT)
						local cachedFn = okRead and compileScript(cachedCode) or nil
						if cachedFn then
							executeCompiled(cachedFn)
							return
						end
					end
					setStatus(L.downloading .. "...", 0.35, COLORS.Text)
					local directCode = fetchUrl(SCRIPT_URL)
					setStatus(L.compiling, 0.65, COLORS.Text)
					local directFn, directErr = compileScript(directCode)
					if not directFn then
						error(directErr or L.errConnect)
					end
					pcall(writefile, LOCAL_SCRIPT, directCode)
					executeCompiled(directFn)
				end
			else
				setStatus(L.downloading .. (remoteVer and (" (" .. remoteVer .. ")") or "") .. "...", 0.35, COLORS.Text)
				local content = fetchUrl(SCRIPT_URL, remoteVer)
				setStatus(L.compiling, 0.65, COLORS.Text)
				local fn, compileErr = compileScript(content)
				if not fn then
					error(compileErr or L.errDownload)
				end
				executeCompiled(fn)
			end
		end)

		if not ok then
			busy = false
			setButtonsEnabled(true)
			setStatus(L.errPrefix .. tostring(err), 0, COLORS.Error)
			warn("Mopsi Loader Error: " .. tostring(err))
		end
	end)
end

checkBtn.MouseButton1Click:Connect(runCheckOnly)
primaryBtn.MouseButton1Click:Connect(function()
	runUpdateAndLaunch(false)
end)
cacheBtn.MouseButton1Click:Connect(function()
	runUpdateAndLaunch(true)
end)
