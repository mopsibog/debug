-- mopsi12.lua
-- Тестовое меню для библиотеки MusagetUi.
-- Здесь нет игровой логики: только вызовы API и пустышки для проверки интерфейса.

local MUSAGET_CACHE = "MOPSI-Hub/MusagetUi.luau"
local MUSAGET_URL = "https://raw.githubusercontent.com/mopsibog/MOPSI-Hub/refs/heads/main/MusagetUi.luau"

local function readLibrary()
	local paths = { MUSAGET_CACHE, "MusagetUi.luau" }
	for _, path in ipairs(paths) do
		if type(isfile) == "function" and type(readfile) == "function" and isfile(path) then
			local ok, source = pcall(readfile, path)
			if ok and type(source) == "string" and #source > 1000 then
				return source
			end
		end
	end

	local ok, source = pcall(function()
		return game:HttpGet(MUSAGET_URL)
	end)
	if ok and type(source) == "string" and #source > 1000 then
		if type(writefile) == "function" then
			if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("MOPSI-Hub") then
				pcall(makefolder, "MOPSI-Hub")
			end
			pcall(writefile, MUSAGET_CACHE, source)
		end
		return source
	end

	return nil
end

local source = readLibrary()
if not source then
	warn("[mopsi12] Не удалось загрузить MusagetUi.luau")
	return
end

local compile, compileError = loadstring(source)
if not compile then
	warn("[mopsi12] Ошибка компиляции MusagetUi: " .. tostring(compileError))
	return
end

local ok, MusagetUi = pcall(compile)
if not ok or type(MusagetUi) ~= "table" then
	warn("[mopsi12] Ошибка инициализации MusagetUi: " .. tostring(MusagetUi))
	return
end

local function stub(name, value)
	if value == nil then
		print("[mopsi12] " .. tostring(name))
	else
		print("[mopsi12] " .. tostring(name) .. ":", value)
	end
end

local Window = MusagetUi:CreateWindow({
	Name = "MusagetUi_mopsi12",
	Title = "Musaget Ui",
	Version = "mopsi12 test",
	Author = "by Musaget",
	Width = 820,
	Height = 560,
	MinWidth = 480,
	MinHeight = 360,
	Font = Enum.Font.Gotham,
})

-- 1. Главная
local HomeTab = Window:CreateTab("Главная", "⌂")

local HomeStatus = HomeTab:CreateSection("Состояние")
HomeStatus:CreateStatus({
	Name = "Интерфейс",
	Text = "Musaget Ui загружен",
	Color = Window.Theme.Success,
})
HomeStatus:CreateCounter({
	Name = "Счётчик тестов",
	Description = "Проверка числового значения",
	Default = 12,
	Callback = function(value)
		stub("counter", value)
	end,
})
HomeStatus:CreateParagraph({
	Title = "Тестовый стенд",
	Content = "Это пустое меню для проверки раскладки, перетаскивания, изменения размера, прокрутки и базовых контролов.",
})

local HomeActions = HomeTab:CreateSection("Действия")
HomeActions:CreateButton({
	Name = "Обычная кнопка",
	Description = "Пустой callback",
	ButtonText = "Нажать",
	Primary = true,
	Callback = function()
		stub("обычная кнопка")
	end,
})
HomeActions:CreateButton({
	Name = "Одноразовая кнопка",
	Description = "После нажатия блокируется",
	ButtonText = "Выполнить",
	CompletedText = "Готово",
	OneTime = true,
	Callback = function()
		stub("одноразовая кнопка")
	end,
})
HomeActions:CreateInput({
	Name = "Поле ввода",
	Description = "Тест отправки текста",
	PlaceholderText = "Введите текст...",
	FireOnFocusLost = true,
	Callback = function(value)
		stub("input", value)
	end,
})

-- 2. Движение
local MovementTab = Window:CreateTab("Движение", "↔")

local MovementBasic = MovementTab:CreateSection("Перемещение")
MovementBasic:CreateToggle({
	Name = "Скорость ходьбы",
	Description = "Пустой переключатель",
	Default = true,
	Callback = function(value)
		stub("walk speed toggle", value)
	end,
})
MovementBasic:CreateSlider({
	Name = "Скорость",
	Description = "Диапазон 0–100",
	Min = 0,
	Max = 100,
	Default = 16,
	Increment = 1,
	Callback = function(value)
		stub("speed slider", value)
	end,
})
MovementBasic:CreateToggle({
	Name = "Прыжок",
	Description = "Пустой переключатель",
	Callback = function(value)
		stub("jump toggle", value)
	end,
})
MovementBasic:CreateSlider({
	Name = "Высота прыжка",
	Min = 0,
	Max = 100,
	Default = 50,
	Increment = 5,
})

local MovementExtra = MovementTab:CreateSection("Дополнительно")
MovementExtra:CreateKeybind({
	Name = "Хоткей полёта",
	Description = "Нажмите поле и клавишу",
	Default = Enum.KeyCode.F,
	Callback = function(key)
		stub("fly hotkey", key.Name)
	end,
})
MovementExtra:CreateDropdown({
	Name = "Режим движения",
	Options = { "Обычный", "Точный", "Свободный" },
	Default = "Обычный",
	Callback = function(value)
		stub("movement mode", value)
	end,
})
MovementExtra:CreateList({
	Name = "Профили",
	Items = { "Default", "Fast", "Safe", "Custom" },
	Height = 120,
	Callback = function(value)
		stub("profile", value)
	end,
})

-- 3. Визуал
local VisualTab = Window:CreateTab("Визуал", "◈")

local VisualColors = VisualTab:CreateSection("Цвета")
VisualColors:CreateColorPicker({
	Name = "Акцентный цвет",
	Description = "Открывает диалоговый color picker",
	Default = Color3.fromRGB(112, 215, 255),
	Callback = function(color)
		stub("accent color", color)
	end,
})
VisualColors:CreateHueSlider({
	Name = "Hue",
	Description = "Проверка цветового слайдера",
	Default = 0.55,
	Callback = function(value)
		stub("hue", value)
	end,
})
VisualColors:CreateSlider({
	Name = "Прозрачность",
	Min = 0,
	Max = 100,
	Default = 6,
	Increment = 1,
})

local VisualInfo = VisualTab:CreateSection("Информация")
VisualInfo:CreateStatus({
	Name = "ESP",
	Text = "Тестовый статус",
	Color = Window.Theme.Warning,
})
VisualInfo:CreateCollapsible({
	Name = "Changelog",
	Content = "v0.1\nДобавлено базовое ядро Musaget Ui.\nДобавлены тестовые контролы и адаптивные группы.",
	Expanded = false,
	Height = 92,
})
VisualInfo:CreateImage({
	Name = "Место для изображения",
	Height = 110,
	Image = "",
})

-- 4. Настройки
local SettingsTab = Window:CreateTab("Настройки", "⚙")

local SettingsInterface = SettingsTab:CreateSection("Интерфейс")
SettingsInterface:CreateDropdown({
	Name = "Шрифт",
	Description = "Проверка смены шрифта",
	Options = { "Gotham", "SourceSans", "Arial", "Code" },
	Default = "Gotham",
	Callback = function(fontName)
		local font = Enum.Font[fontName]
		if font then
			Window:SetFont(font)
		end
		stub("font", fontName)
	end,
})
SettingsInterface:CreateToggle({
	Name = "Прозрачность окна",
	Description = "Пустой toggle для будущей настройки",
	Callback = function(value)
		stub("window transparency", value)
	end,
})
SettingsInterface:CreateButton({
	Name = "Сбросить тестовые значения",
	ButtonText = "Сбросить",
	Callback = function()
		stub("reset")
	end,
})

local SettingsAbout = SettingsTab:CreateSection("О меню")
SettingsAbout:CreateParagraph({
	Title = "Musaget Ui / mopsi12",
	Content = "Тестовая оболочка обращается напрямую к MusagetUi.luau. Игровые функции намеренно не подключены.",
})
SettingsAbout:CreateStatus({
	Name = "Статус сборки",
	Text = "Prototype ready",
	Color = Window.Theme.Success,
})

return Window
