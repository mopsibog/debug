-- Musaget Ui
-- Lightweight UI foundation. No Fluent, Acrylic, TweenService or permanent frame loop.

local MusagetUi = {}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local DEFAULT_THEME = {
	Primary = Color3.fromRGB(76, 141, 255),
	Secondary = Color3.fromRGB(36, 52, 73),
	Accent = Color3.fromRGB(112, 215, 255),
	Background = Color3.fromRGB(13, 16, 21),
	Surface = Color3.fromRGB(21, 26, 34),
	Element = Color3.fromRGB(27, 33, 43),
	ElementHover = Color3.fromRGB(34, 42, 54),
	Border = Color3.fromRGB(42, 52, 65),
	Text = Color3.fromRGB(241, 245, 249),
	SubText = Color3.fromRGB(139, 152, 168),
	Success = Color3.fromRGB(101, 214, 154),
	Warning = Color3.fromRGB(244, 201, 106),
	Error = Color3.fromRGB(255, 125, 138),
	Transparency = 0.06,
	Font = Enum.Font.Gotham,
}

local function copyTheme(theme)
	local result = {}
	for key, value in pairs(DEFAULT_THEME) do
		result[key] = value
	end
	if type(theme) == "table" then
		for key, value in pairs(theme) do
			if result[key] ~= nil then
				result[key] = value
			end
		end
	end
	return result
end

local function create(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties or {}) do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = 1,
		Transparency = transparency or 0,
	}, parent)
end

local function resolveGuiParent()
	local ok, hidden = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
		return nil
	end)
	if ok and hidden then
		return hidden
	end

	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		return coreGui
	end

	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function getViewport(gui)
	if gui and gui.AbsoluteSize.X > 10 and gui.AbsoluteSize.Y > 10 then
		return gui.AbsoluteSize
	end
	local camera = workspace.CurrentCamera
	return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

local function setTextFont(root, font)
	if not root or not font then
		return
	end
	if root:IsA("TextLabel") or root:IsA("TextButton") or root:IsA("TextBox") then
		root.Font = font
	end
	for _, descendant in ipairs(root:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
			descendant.Font = font
		end
	end
end

local function safeCallback(callback, ...)
	if type(callback) ~= "function" then
		return
	end
	local args = table.pack(...)
	task.spawn(function()
		local ok, err = pcall(function()
			return callback(table.unpack(args, 1, args.n))
		end)
		if not ok then
			warn("[Musaget Ui] callback error: " .. tostring(err))
		end
	end)
end

local function colorToHex(color)
	return string.format("#%02X%02X%02X", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

local function hexToColor(value)
	local hex = tostring(value or ""):gsub("#", "")
	if #hex ~= 6 or not hex:match("^%x%x%x%x%x%x$") then
		return nil
	end
	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)
	return Color3.fromRGB(r, g, b)
end

local function makeText(window, className, properties, parent)
	properties = properties or {}
	properties.Font = properties.Font or window.CurrentFont
	properties.TextColor3 = properties.TextColor3 or window.Theme.Text
	return create(className, properties, parent)
end

local function createGestureRouter(window)
	local router = {
		Window = window,
		Active = nil,
		InputChanged = nil,
		InputEnded = nil,
		Render = nil,
	}

	local function stop()
		if router.InputChanged then
			router.InputChanged:Disconnect()
			router.InputChanged = nil
		end
		if router.InputEnded then
			router.InputEnded:Disconnect()
			router.InputEnded = nil
		end
		if router.Render then
			router.Render:Disconnect()
			router.Render = nil
		end
		router.Active = nil
	end

	function router:Begin(input, onUpdate, onEnd)
		if self.Active then
			stop()
		end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local state = {
			Input = input,
			Start = input.Position,
			Latest = input.Position,
			OnUpdate = onUpdate,
			OnEnd = onEnd,
		}
		self.Active = state

		self.InputChanged = UserInputService.InputChanged:Connect(function(changed)
			if not self.Active then
				return
			end
			if changed == state.Input or (state.Input.UserInputType == Enum.UserInputType.MouseButton1 and changed.UserInputType == Enum.UserInputType.MouseMovement) then
				state.Latest = changed.Position
			end
		end)

		self.InputEnded = UserInputService.InputEnded:Connect(function(ended)
			if not self.Active then
				return
			end
			if ended == state.Input or (state.Input.UserInputType == Enum.UserInputType.MouseButton1 and ended.UserInputType == Enum.UserInputType.MouseButton1) then
				local finalPosition = state.Latest
				if state.OnUpdate then
					state.OnUpdate(finalPosition, state.Start, true)
				end
				if state.OnEnd then
					state.OnEnd(finalPosition, state.Start)
				end
				stop()
			end
		end)

		self.Render = RunService.RenderStepped:Connect(function()
			if self.Active == state and state.OnUpdate then
				state.OnUpdate(state.Latest, state.Start, false)
			end
		end)
		if state.OnUpdate then
			state.OnUpdate(state.Latest, state.Start, false)
		end
	end

	function router:Stop()
		stop()
	end

	return router
end

local Window = {}
Window.__index = Window

local Tab = {}
Tab.__index = Tab

local Section = {}
Section.__index = Section

local Control = {}
Control.__index = Control

function Window:_track(connection)
	if connection then
		table.insert(self.Connections, connection)
	end
	return connection
end

function Window:_makeText(className, properties, parent)
	return makeText(self, className, properties, parent)
end

function Window:SetFont(font)
	if not font or self.CurrentFont == font then
		return
	end
	self.CurrentFont = font
	setTextFont(self.Gui, font)
	if self.ActivePicker then
		setTextFont(self.ActivePicker, font)
	end
end

function Window:SetTheme(theme)
	self.Theme = copyTheme(theme or self.Theme)
	self.Root.BackgroundColor3 = self.Theme.Background
	self.Header.BackgroundColor3 = self.Theme.Surface
	self.TabBar.BackgroundColor3 = self.Theme.Surface
	self.Content.BackgroundColor3 = self.Theme.Background
	self.HeaderLine.Color = self.Theme.Border
	self.ResizeHandle.BackgroundColor3 = self.Theme.Accent
	self:_refreshTheme()
end

function Window:_refreshTheme()
	for _, tab in ipairs(self.Tabs) do
		tab.Button.TextColor3 = self.Theme.SubText
		if tab.Selected then
			tab.Button.TextColor3 = self.Theme.Text
			tab.Button.BackgroundColor3 = self.Theme.Secondary
		end
		for _, section in ipairs(tab.Sections) do
			section.Frame.BackgroundColor3 = self.Theme.Surface
			section.FrameStroke.Color = self.Theme.Border
			section.Header.TextColor3 = self.Theme.Text
			for _, control in ipairs(section.Controls) do
				control:RefreshTheme()
			end
		end
	end
end

function Window:_setTab(tab)
	for _, item in ipairs(self.Tabs) do
		item.Selected = item == tab
		item.Page.Visible = item == tab
		item.Button.BackgroundColor3 = item.Selected and self.Theme.Secondary or self.Theme.Surface
		item.Button.TextColor3 = item.Selected and self.Theme.Text or self.Theme.SubText
	end
	self.ActiveTab = tab
	tab:Layout()
end

function Window:_layoutVisibleTabs()
	for _, tab in ipairs(self.Tabs) do
		if tab.Page.Visible then
			tab:Layout()
		end
	end
end

function Window:_createTabButton(tab, icon)
	local button = self:_makeText("TextButton", {
		Name = "TabButton",
		Size = UDim2.fromOffset(110, 30),
		BackgroundColor3 = self.Theme.Surface,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Text = icon and (icon .. "  " .. tab.Name) or tab.Name,
		TextSize = 12,
		TextColor3 = self.Theme.SubText,
		AutoButtonColor = false,
	}, self.TabBar)
	corner(button, 7)
	button.MouseButton1Click:Connect(function()
		self:_setTab(tab)
	end)
	return button
end

function Window:CreateTab(name, icon)
	local tab = setmetatable({
		Window = self,
		Name = tostring(name or "Tab"),
		Sections = {},
		Selected = false,
	}, Tab)

	tab.Page = create("ScrollingFrame", {
		Name = tab.Name .. "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = self.Theme.Accent,
		ScrollBarImageTransparency = 0.45,
		CanvasSize = UDim2.fromOffset(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
	}, self.Content)
	tab.Button = self:_createTabButton(tab, icon)
	self:_track(tab.Page:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if tab.Page.Visible then
			tab:Layout()
		end
	end))
	table.insert(self.Tabs, tab)
	if not self.ActiveTab then
		self:_setTab(tab)
	end
	return tab
end

function Window:CreateSection(name, options)
	return self.ActiveTab and self.ActiveTab:CreateSection(name, options) or nil
end

function Window:Minimize()
	self.Minimized = not self.Minimized
	self.Content.Visible = not self.Minimized
	self.TabBar.Visible = not self.Minimized
	self.HeaderLine.Visible = not self.Minimized
	self.ResizeHandle.Visible = not self.Minimized
	self.Root.Size = UDim2.fromOffset(self.Width, self.Minimized and self.HeaderHeight or self.Height)
	self.MinimizeButton.Text = self.Minimized and "+" or "−"
end

function Window:Destroy()
	if self.Destroyed then
		return
	end
	self.Destroyed = true
	if self.Router then
		self.Router:Stop()
	end
	for _, connection in ipairs(self.Connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end
	table.clear(self.Connections)
	if self.ActivePicker then
		self.ActivePicker:Destroy()
		self.ActivePicker = nil
	end
	if self.Gui then
		self.Gui:Destroy()
	end
	self.OnUnload:Fire()
	self.OnUnload:Destroy()
end

function Tab:CreateSection(name, options)
	options = options or {}
	local section = setmetatable({
		Tab = self,
		Window = self.Window,
		Name = tostring(name or "Section"),
		Controls = {},
		Expanded = options.Collapsed ~= true,
		HeaderHeight = 34,
		BodyHeight = 0,
		FrameHeight = 42,
	}, Section)

	section.Frame = create("Frame", {
		Name = section.Name .. "Group",
		BackgroundColor3 = self.Window.Theme.Surface,
		BackgroundTransparency = self.Window.Theme.Transparency,
		BorderSizePixel = 0,
	}, self.Page)
	corner(section.Frame, 10)
	section.FrameStroke = stroke(section.Frame, self.Window.Theme.Border, 0.15)
	section.Header = self.Window:_makeText("TextLabel", {
		Name = "GroupHeader",
		Size = UDim2.new(1, -20, 0, 28),
		Position = UDim2.fromOffset(10, 5),
		BackgroundTransparency = 1,
		Text = section.Name,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = self.Window.Theme.Text,
	}, section.Frame)

	section.Body = create("Frame", {
		Name = "GroupBody",
		Size = UDim2.new(1, -16, 1, -42),
		Position = UDim2.fromOffset(8, 38),
		BackgroundTransparency = 1,
		Visible = section.Expanded,
	}, section.Frame)

	table.insert(self.Sections, section)
	return section
end

function Tab:Layout()
	local width = self.Page.AbsoluteSize.X
	if width <= 10 then
		return
	end

	local padding = 10
	local gap = 10
	local available = math.max(240, width - padding * 2 - 4)
	local columns = math.clamp(math.floor((available + gap) / (250 + gap)), 1, 3)
	local groupWidth = math.floor((available - gap * (columns - 1)) / columns)
	local rowHeights = {}

	for index, section in ipairs(self.Sections) do
		local row = math.floor((index - 1) / columns) + 1
		rowHeights[row] = math.max(rowHeights[row] or 0, section.FrameHeight)
	end

	local y = padding
	for row = 1, #rowHeights do
		for index, section in ipairs(self.Sections) do
			local sectionRow = math.floor((index - 1) / columns) + 1
			if sectionRow == row then
				local column = (index - 1) % columns
				section.Frame.Size = UDim2.fromOffset(groupWidth, rowHeights[row])
				section.Frame.Position = UDim2.fromOffset(padding + column * (groupWidth + gap), y)
			end
		end
		y += rowHeights[row] + gap
	end

	self.Page.CanvasSize = UDim2.fromOffset(0, math.max(0, y + padding - gap))
end

function Section:_reflow()
	local y = 0
	for _, control in ipairs(self.Controls) do
		local height = control:GetHeight()
		control.Frame.Position = UDim2.fromOffset(0, y)
		control.Frame.Size = UDim2.new(1, 0, 0, height)
		y += height + 7
	end
	self.BodyHeight = math.max(0, y - 7)
	self.FrameHeight = self.Expanded and (self.HeaderHeight + self.BodyHeight + 14) or (self.HeaderHeight + 14)
	self.Body.Visible = self.Expanded
	self.Body.Size = UDim2.new(1, -16, 0, self.BodyHeight)
	self.Tab:Layout()
end

function Section:_addControl(control)
	control.Section = self
	table.insert(self.Controls, control)
	self:_reflow()
	return control
end

function Section:CreateButton(config)
	config = config or {}
	local control = self:_createControl(config.Name or config.Title or "Button", config.Description, 42)
	control.IsPrimary = config.Primary == true
	control.Button = self.Window:_makeText("TextButton", {
		Size = UDim2.fromOffset(130, 28),
		Position = UDim2.new(1, -130, 0, 7),
		BackgroundColor3 = config.Primary and self.Window.Theme.Primary or self.Window.Theme.Element,
		BorderSizePixel = 0,
		Text = config.ButtonText or "Execute",
		TextSize = 11,
		TextColor3 = config.Primary and Color3.fromRGB(8, 17, 30) or self.Window.Theme.Text,
		AutoButtonColor = false,
	}, control.Frame)
	corner(control.Button, 7)
	control.Button.MouseButton1Click:Connect(function()
		if config.OneTime and control.Used then
			return
		end
		if config.OneTime then
			control.Used = true
			control.Button.Active = false
			control.Button.Text = config.CompletedText or "Done"
			control.Button.BackgroundColor3 = self.Window.Theme.Secondary
		end
		safeCallback(config.Callback)
	end)
	return self:_addControl(control)
end

function Section:CreateCounter(config)
	config = config or {}
	local control = self:_createControl(config.Name or config.Title or "Counter", config.Description, 42)
	control.Value = tonumber(config.Default or config.CurrentValue) or 0
	control.ValueLabel = self.Window:_makeText("TextLabel", {
		Size = UDim2.fromOffset(90, 28),
		Position = UDim2.new(1, -98, 0, 7),
		BackgroundTransparency = 1,
		Text = tostring(control.Value),
		TextSize = 13,
		TextColor3 = self.Window.Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, control.Frame)
	function control:SetValue(value)
		self.Value = tonumber(value) or 0
		self.ValueLabel.Text = tostring(self.Value)
		safeCallback(config.Callback, self.Value)
	end
	return self:_addControl(control)
end

function Section:CreateKeybind(config)
	config = config or {}
	local control = self:_createControl(config.Name or config.Title or "Hotkey", config.Description, 42)
	control.Key = config.Default or config.CurrentKey or Enum.KeyCode.Unknown
	control.Listening = false
	control.Button = self.Window:_makeText("TextButton", {
		Size = UDim2.fromOffset(110, 28),
		Position = UDim2.new(1, -110, 0, 7),
		BackgroundColor3 = self.Window.Theme.Element,
		BorderSizePixel = 0,
		Text = control.Key.Name,
		TextSize = 11,
		TextColor3 = self.Window.Theme.Text,
		AutoButtonColor = false,
	}, control.Frame)
	corner(control.Button, 7)
	control.Button.MouseButton1Click:Connect(function()
		control.Listening = true
		control.Button.Text = "Press key..."
	end)
	self.Window:_track(UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not control.Listening then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			control.Key = input.KeyCode
			control.Listening = false
			control.Button.Text = input.KeyCode.Name
			safeCallback(config.Callback, input.KeyCode)
		end
	end))
	function control:SetValue(keyCode)
		if typeof(keyCode) ~= "EnumItem" then
			return
		end
		self.Key = keyCode
		self.Button.Text = keyCode.Name
		safeCallback(config.Callback, keyCode)
	end
	return self:_addControl(control)
end

function Section:CreateList(config)
	config = config or {}
	local items = config.Items or config.Values or {}
	local height = math.max(64, math.floor(config.Height or 112))
	local control = self:_createControl(config.Name or config.Title or "List", config.Description, height)
	control.List = create("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -12),
		Position = UDim2.fromOffset(8, 6),
		BackgroundColor3 = self.Window.Theme.Element,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = self.Window.Theme.Accent,
		CanvasSize = UDim2.fromOffset(0, 0),
	}, control.Frame)
	corner(control.List, 7)
	local layout = create("UIListLayout", {
		Padding = UDim.new(0, 3),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, control.List)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 5),
		PaddingBottom = UDim.new(0, 5),
		PaddingLeft = UDim.new(0, 5),
		PaddingRight = UDim.new(0, 5),
	}, control.List)
	local function renderList(values)
		for _, child in ipairs(control.List:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for index, item in ipairs(values) do
			local value = type(item) == "table" and (item.Value or item.Name or item[1]) or item
			local button = self.Window:_makeText("TextButton", {
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = self.Window.Theme.Surface,
				BorderSizePixel = 0,
				Text = tostring(value),
				TextSize = 11,
				TextColor3 = self.Window.Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				LayoutOrder = index,
			}, control.List)
			corner(button, 5)
			create("UIPadding", { PaddingLeft = UDim.new(0, 7) }, button)
			button.MouseButton1Click:Connect(function()
				safeCallback(config.Callback, value, index, item)
			end)
		end
		control.List.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y + 10)
	end
	function control:SetItems(values)
		renderList(values or {})
	end
	renderList(items)
	return self:_addControl(control)
end

function Section:CreateToggle(config)
	config = config or {}
	local value = config.Default == true or config.CurrentValue == true
	local control = self:_createControl(config.Name or config.Title or "Toggle", config.Description, 42)
	control.Value = value
	control.Toggle = create("Frame", {
		Size = UDim2.fromOffset(36, 20),
		Position = UDim2.new(1, -36, 0, 11),
		BackgroundColor3 = value and self.Window.Theme.Accent or self.Window.Theme.Element,
		BorderSizePixel = 0,
	}, control.Frame)
	corner(control.Toggle, 99)
	control.Knob = create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(value and 19 or 3, 3),
		BackgroundColor3 = value and self.Window.Theme.Background or self.Window.Theme.SubText,
		BorderSizePixel = 0,
	}, control.Toggle)
	corner(control.Knob, 99)
	control.Frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			control:SetValue(not control.Value)
		end
	end)
	function control:SetValue(newValue)
		self.Value = newValue == true
		self.Toggle.BackgroundColor3 = self.Value and self.Window.Theme.Accent or self.Window.Theme.Element
		self.Knob.Position = UDim2.fromOffset(self.Value and 19 or 3, 3)
		self.Knob.BackgroundColor3 = self.Value and self.Window.Theme.Background or self.Window.Theme.SubText
		safeCallback(config.Callback, self.Value)
	end
	return self:_addControl(control)
end

function Section:CreateSlider(config)
	config = config or {}
	local minValue = tonumber(config.Min or (config.Range and config.Range[1])) or 0
	local maxValue = tonumber(config.Max or (config.Range and config.Range[2])) or 100
	local increment = tonumber(config.Increment) or 1
	local value = math.clamp(tonumber(config.Default or config.CurrentValue) or minValue, minValue, maxValue)
	local control = self:_createControl(config.Name or config.Title or "Slider", config.Description, 50)
	control.Value = value
	control.ValueLabel = self.Window:_makeText("TextLabel", {
		Size = UDim2.fromOffset(72, 16),
		Position = UDim2.new(1, -82, 0, 5),
		BackgroundTransparency = 1,
		Text = tostring(value),
		TextSize = 11,
		TextColor3 = self.Window.Theme.Accent,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, control.Frame)
	control.Track = create("Frame", {
		Size = UDim2.new(1, -16, 0, 6),
		Position = UDim2.fromOffset(8, 37),
		BackgroundColor3 = self.Window.Theme.Element,
		BorderSizePixel = 0,
	}, control.Frame)
	corner(control.Track, 99)
	control.Fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = self.Window.Theme.Primary,
		BorderSizePixel = 0,
	}, control.Track)
	corner(control.Fill, 99)
	control.Knob = create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		BackgroundColor3 = self.Window.Theme.Accent,
		BorderSizePixel = 0,
	}, control.Track)
	corner(control.Knob, 99)
	control.ValueLabel.Text = tostring(value)

	local function setFromX(x)
		local width = control.Track.AbsoluteSize.X
		if width <= 0 then
			return
		end
		local fraction = math.clamp((x - control.Track.AbsolutePosition.X) / width, 0, 1)
		local newValue = minValue + (maxValue - minValue) * fraction
		if increment > 0 then
			newValue = math.round(newValue / increment) * increment
		end
		newValue = math.clamp(newValue, minValue, maxValue)
		control:SetValue(newValue)
	end
	control.Track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			self.Window.Router:Begin(input, function(position)
				setFromX(position.X)
			end)
		end
	end)
	function control:SetValue(newValue)
		self.Value = math.clamp(tonumber(newValue) or minValue, minValue, maxValue)
		local fraction = maxValue > minValue and (self.Value - minValue) / (maxValue - minValue) or 0
		self.Fill.Size = UDim2.fromScale(fraction, 1)
		self.Knob.Position = UDim2.fromScale(fraction, 0.5)
		self.ValueLabel.Text = tostring(self.Value)
		safeCallback(config.Callback, self.Value)
	end
	return self:_addControl(control)
end

function Section:CreateHueSlider(config)
	config = config or {}
	local hueConfig = {}
	for key, value in pairs(config) do
		hueConfig[key] = value
	end
	hueConfig.Min = 0
	hueConfig.Max = 1
	hueConfig.Increment = config.Increment or 0.01
	local control = self:CreateSlider(hueConfig)
	control.Track.BackgroundColor3 = Color3.new(1, 1, 1)
	control.Fill.Size = UDim2.fromScale(1, 1)
	control.Fill.BackgroundTransparency = 1
	local gradient = create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		}),
	}, control.Track)
	control.Gradient = gradient
	return control
end

function Section:CreateColorPicker(config)
	config = config or {}
	local initial = typeof(config.Default or config.CurrentValue) == "Color3" and (config.Default or config.CurrentValue) or Color3.fromRGB(255, 255, 255)
	local control = self:_createControl(config.Name or config.Title or "Color", config.Description, 42)
	control.IsColorPicker = true
	control.Value = initial
	control.Button = self.Window:_makeText("TextButton", {
		Size = UDim2.fromOffset(48, 26),
		Position = UDim2.new(1, -48, 0, 8),
		BackgroundColor3 = initial,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
	}, control.Frame)
	corner(control.Button, 7)
	stroke(control.Button, self.Window.Theme.Border, 0.1)
	function control:SetValue(color)
		if typeof(color) ~= "Color3" then
			return
		end
		self.Value = color
		self.Button.BackgroundColor3 = color
		safeCallback(config.Callback, color)
	end
	control.Button.MouseButton1Click:Connect(function()
		self.Window:_openColorPicker(control, config.Callback)
	end)
	return self:_addControl(control)
end

function Section:CreateInput(config)
	config = config or {}
	local control = self:_createControl(config.Name or config.Title or "Input", config.Description, 48)
	control.Input = create("TextBox", {
		Size = UDim2.fromOffset(150, 28),
		Position = UDim2.new(1, -150, 0, 7),
		BackgroundColor3 = self.Window.Theme.Element,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		PlaceholderText = config.PlaceholderText or "Enter...",
		Text = tostring(config.Default or ""),
		TextSize = 11,
		TextColor3 = self.Window.Theme.Text,
		PlaceholderColor3 = self.Window.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, control.Frame)
	corner(control.Input, 7)
	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, control.Input)
	control.Input.FocusLost:Connect(function(enterPressed)
		if not enterPressed or config.FireOnFocusLost then
			safeCallback(config.Callback, control.Input.Text)
		end
	end)
	return self:_addControl(control)
end

function Section:CreateParagraph(config)
	config = config or {}
	local control = self:_createControl(config.Title or config.Name or "", config.Content or config.Description or "", 58)
	control.Description.TextWrapped = true
	control.Description.TextYAlignment = Enum.TextYAlignment.Top
	return self:_addControl(control)
end

function Section:CreateStatus(config)
	config = config or {}
	local control = self:_createControl(config.Name or config.Title or "Status", nil, 34)
	control.Status = self.Window:_makeText("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.fromOffset(8, 0),
		BackgroundTransparency = 1,
		Text = "●  " .. tostring(config.Text or "Ready"),
		TextSize = 11,
		TextColor3 = config.Color or self.Window.Theme.Success,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, control.Frame)
	function control:SetStatus(text, color)
		self.Status.Text = "●  " .. tostring(text)
		self.Status.TextColor3 = color or self.Window.Theme.Success
	end
	return self:_addControl(control)
end

function Section:CreateImage(config)
	config = config or {}
	local control = self:_createControl(config.Name or "Image", nil, config.Height or 120)
	control.Image = create("ImageLabel", {
		Size = UDim2.new(1, -16, 1, -12),
		Position = UDim2.fromOffset(8, 6),
		BackgroundColor3 = self.Window.Theme.Element,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Image = config.Image or "",
		ScaleType = Enum.ScaleType.Crop,
	}, control.Frame)
	corner(control.Image, 7)
	return self:_addControl(control)
end

function Section:CreateCollapsible(config)
	config = config or {}
	local title = config.Name or config.Title or "Changelog"
	local expanded = config.Expanded ~= false
	local control = setmetatable({
		Window = self.Window,
		Title = title,
		Expanded = expanded,
		ExpandedHeight = config.Height or 88,
		CollapsedHeight = 38,
	}, Control)
	control.Frame = create("Frame", {
		BackgroundColor3 = self.Window.Theme.Element,
		BorderSizePixel = 0,
	}, self.Body)
	corner(control.Frame, 7)
	control.Header = self.Window:_makeText("TextButton", {
		Size = UDim2.new(1, -16, 0, 30),
		Position = UDim2.fromOffset(8, 4),
		BackgroundTransparency = 1,
		Text = (expanded and "−  " or "+  ") .. title,
		TextSize = 11,
		TextColor3 = self.Window.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, control.Frame)
	control.Body = self.Window:_makeText("TextLabel", {
		Size = UDim2.new(1, -16, 0, control.ExpandedHeight - 38),
		Position = UDim2.fromOffset(8, 37),
		BackgroundTransparency = 1,
		Text = tostring(config.Content or ""),
		TextSize = 11,
		TextColor3 = self.Window.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Visible = expanded,
	}, control.Frame)
	control.GetHeight = function(selfControl)
		return selfControl.Expanded and selfControl.ExpandedHeight or selfControl.CollapsedHeight
	end
	control.Header.MouseButton1Click:Connect(function()
		control.Expanded = not control.Expanded
		control.Body.Visible = control.Expanded
		control.Header.Text = (control.Expanded and "−  " or "+  ") .. title
		self:_reflow()
	end)
	return self:_addControl(control)
end

function Section:CreateDropdown(config)
	config = config or {}
	local options = config.Options or config.Values or {}
	local current = config.Default or config.CurrentOption
	if type(current) == "table" then
		current = current[1]
	end
	local control = self:_createControl(config.Name or config.Title or "Dropdown", config.Description, 48)
	control.Value = current
	control.Button = self.Window:_makeText("TextButton", {
		Size = UDim2.fromOffset(160, 28),
		Position = UDim2.new(1, -160, 0, 7),
		BackgroundColor3 = self.Window.Theme.Element,
		BorderSizePixel = 0,
		Text = tostring(current or "Select..."),
		TextSize = 11,
		TextColor3 = self.Window.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
	}, control.Frame)
	corner(control.Button, 7)
	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, control.Button)
	control.Button.MouseButton1Click:Connect(function()
		self.Window:_openDropdown(control, options, config.Callback)
	end)
	function control:SetValue(value)
		self.Value = value
		self.Button.Text = tostring(value or "Select...")
		safeCallback(config.Callback, value)
	end
	return self:_addControl(control)
end

function Window:_openDropdown(control, options, callback)
	if self.ActivePicker then
		self.ActivePicker:Destroy()
		self.ActivePicker = nil
	end

	local popup = create("Frame", {
		Name = "DropdownPopup",
		Size = UDim2.fromOffset(math.max(180, control.Button.AbsoluteSize.X), math.min(260, 36 * math.max(1, #options))),
		BackgroundColor3 = self.Theme.Surface,
		BorderSizePixel = 0,
		ZIndex = 100,
	}, self.Gui)
	corner(popup, 8)
	stroke(popup, self.Theme.Border, 0.1)
	local position = control.Button.AbsolutePosition
	local viewport = getViewport(self.Gui)
	local popupHeight = popup.Size.Y.Offset
	local x = math.clamp(position.X, 4, math.max(4, viewport.X - popup.Size.X.Offset - 4))
	local y = position.Y + control.Button.AbsoluteSize.Y + 4
	if y + popupHeight > viewport.Y - 4 then
		y = math.max(4, position.Y - popupHeight - 4)
	end
	popup.Position = UDim2.fromOffset(x, y)
	self.ActivePicker = popup

	for index, option in ipairs(options) do
		local value = type(option) == "table" and (option.Value or option.Name or option[1]) or option
		local button = self:_makeText("TextButton", {
			Size = UDim2.new(1, -8, 0, 32),
			Position = UDim2.fromOffset(4, 4 + (index - 1) * 36),
			BackgroundColor3 = self.Theme.Element,
			BorderSizePixel = 0,
			Text = tostring(value),
			TextSize = 11,
			TextColor3 = self.Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false,
			ZIndex = 101,
		}, popup)
		corner(button, 6)
		create("UIPadding", { PaddingLeft = UDim.new(0, 8) }, button)
		button.MouseButton1Click:Connect(function()
			control:SetValue(value)
			popup:Destroy()
			if self.ActivePicker == popup then
				self.ActivePicker = nil
			end
		end)
	end
end

function Window:_openColorPicker(control, callback)
	if self.ActivePicker then
		self.ActivePicker:Destroy()
		self.ActivePicker = nil
	end

	local popup = create("Frame", {
		Name = "ColorPickerDialog",
		Size = UDim2.fromOffset(248, 226),
		BackgroundColor3 = self.Theme.Surface,
		BorderSizePixel = 0,
		ZIndex = 200,
	}, self.Gui)
	corner(popup, 9)
	stroke(popup, self.Theme.Border, 0.05)
	local position = control.Button.AbsolutePosition
	local viewport = getViewport(self.Gui)
	local popupWidth = popup.Size.X.Offset
	local popupHeight = popup.Size.Y.Offset
	local x = math.clamp(position.X + control.Button.AbsoluteSize.X - popupWidth, 4, math.max(4, viewport.X - popupWidth - 4))
	local y = position.Y + control.Button.AbsoluteSize.Y + 5
	if y + popupHeight > viewport.Y - 4 then
		y = math.max(4, position.Y - popupHeight - 5)
	end
	popup.Position = UDim2.fromOffset(x, y)
	self.ActivePicker = popup

	local title = self:_makeText("TextLabel", {
		Size = UDim2.new(1, -60, 0, 22),
		Position = UDim2.fromOffset(10, 8),
		BackgroundTransparency = 1,
		Text = "Color picker",
		TextSize = 12,
		TextColor3 = self.Theme.Text,
		ZIndex = 201,
	}, popup)
	local close = self:_makeText("TextButton", {
		Size = UDim2.fromOffset(24, 24),
		Position = UDim2.new(1, -32, 0, 7),
		BackgroundColor3 = self.Theme.Element,
		BorderSizePixel = 0,
		Text = "×",
		TextSize = 14,
		TextColor3 = self.Theme.Text,
		AutoButtonColor = false,
		ZIndex = 201,
	}, popup)
	corner(close, 6)
	close.MouseButton1Click:Connect(function()
		popup:Destroy()
		if self.ActivePicker == popup then
			self.ActivePicker = nil
		end
	end)

	local preview = create("Frame", {
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.fromOffset(10, 38),
		BackgroundColor3 = control.Value,
		BorderSizePixel = 0,
		ZIndex = 201,
	}, popup)
	corner(preview, 7)
	local hex = self:_makeText("TextBox", {
		Size = UDim2.fromOffset(120, 28),
		Position = UDim2.fromOffset(60, 44),
		BackgroundColor3 = self.Theme.Element,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Text = colorToHex(control.Value),
		PlaceholderText = "#RRGGBB",
		TextSize = 11,
		TextColor3 = self.Theme.Text,
		PlaceholderColor3 = self.Theme.SubText,
		ZIndex = 201,
	}, popup)
	corner(hex, 6)
	create("UIPadding", { PaddingLeft = UDim.new(0, 8) }, hex)

	local hue, saturation, value = control.Value:ToHSV()
	local bars = {}
	local function applyColor()
		local color = Color3.fromHSV(hue, saturation, value)
		preview.BackgroundColor3 = color
		hex.Text = colorToHex(color)
		control:SetValue(color)
	end
	local function makeBar(labelText, yPosition, current, gradient)
		self:_makeText("TextLabel", {
			Size = UDim2.fromOffset(35, 18),
			Position = UDim2.fromOffset(10, yPosition - 6),
			BackgroundTransparency = 1,
			Text = labelText,
			TextSize = 10,
			TextColor3 = self.Theme.SubText,
			ZIndex = 201,
		}, popup)
		local track = create("Frame", {
			Size = UDim2.fromOffset(185, 7),
			Position = UDim2.fromOffset(48, yPosition),
			BackgroundColor3 = self.Theme.Element,
			BorderSizePixel = 0,
			ZIndex = 201,
		}, popup)
		corner(track, 99)
		if gradient then
			create("UIGradient", { Color = gradient }, track)
		end
		local fill = create("Frame", {
			Size = UDim2.fromScale(current, 1),
			BackgroundColor3 = self.Theme.Accent,
			BackgroundTransparency = gradient and 1 or 0,
			BorderSizePixel = 0,
			ZIndex = 202,
		}, track)
		corner(fill, 99)
		local knob = create("Frame", {
			Size = UDim2.fromOffset(12, 12),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(current, 0.5),
			BackgroundColor3 = self.Theme.Text,
			BorderSizePixel = 0,
			ZIndex = 203,
		}, track)
		corner(knob, 99)
		local bar = { Track = track, Fill = fill, Knob = knob, Value = current }
		table.insert(bars, bar)
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				self.Router:Begin(input, function(position)
					local width = track.AbsoluteSize.X
					if width <= 0 then
						return
					end
					bar.Value = math.clamp((position.X - track.AbsolutePosition.X) / width, 0, 1)
					bar.Fill.Size = UDim2.fromScale(bar.Value, 1)
					bar.Knob.Position = UDim2.fromScale(bar.Value, 0.5)
					if labelText == "H" then
						hue = bar.Value
					elseif labelText == "S" then
						saturation = bar.Value
					else
						value = bar.Value
					end
					applyColor()
				end)
			end
		end)
		return bar
	end

	local hueBar = makeBar("H", 86, hue, ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
		ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
		ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
	}))
	local saturationBar = makeBar("S", 116, saturation)
	local valueBar = makeBar("V", 146, value)

	hex.FocusLost:Connect(function()
		local color = hexToColor(hex.Text)
		if color then
			hue, saturation, value = color:ToHSV()
			for _, bar in ipairs(bars) do
				if bar == hueBar then
					bar.Value = hue
				elseif bar == saturationBar then
					bar.Value = saturation
				else
					bar.Value = value
				end
				bar.Fill.Size = UDim2.fromScale(bar.Value, 1)
				bar.Knob.Position = UDim2.fromScale(bar.Value, 0.5)
			end
			applyColor()
		else
			hex.Text = colorToHex(control.Value)
		end
	end)

	local done = self:_makeText("TextButton", {
		Size = UDim2.fromOffset(76, 28),
		Position = UDim2.new(1, -86, 1, -38),
		BackgroundColor3 = self.Theme.Primary,
		BorderSizePixel = 0,
		Text = "Done",
		TextSize = 11,
		TextColor3 = Color3.fromRGB(8, 17, 30),
		AutoButtonColor = false,
		ZIndex = 201,
	}, popup)
	corner(done, 6)
	done.MouseButton1Click:Connect(function()
		popup:Destroy()
		if self.ActivePicker == popup then
			self.ActivePicker = nil
		end
	end)
end

function Section:_createControl(title, description, height)
	local control = setmetatable({
		Window = self.Window,
		Title = tostring(title or ""),
		Height = height or 42,
	}, Control)
	control.Frame = create("Frame", {
		BackgroundColor3 = self.Window.Theme.Element,
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
	}, self.Body)
	corner(control.Frame, 7)
	control.TitleLabel = self.Window:_makeText("TextLabel", {
		Size = UDim2.new(1, -178, 0, 18),
		Position = UDim2.fromOffset(9, 5),
		BackgroundTransparency = 1,
		Text = tostring(title or ""),
		TextSize = 11,
		TextColor3 = self.Window.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, control.Frame)
	control.Description = self.Window:_makeText("TextLabel", {
		Size = UDim2.new(1, -178, 0, 14),
		Position = UDim2.fromOffset(9, 23),
		BackgroundTransparency = 1,
		Text = tostring(description or ""),
		TextSize = 10,
		TextColor3 = self.Window.Theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, control.Frame)
	return control
end

function Control:GetHeight()
	return self.Height or 42
end

function Control:RefreshTheme()
	if self.Frame then
		self.Frame.BackgroundColor3 = self.Window.Theme.Element
	end
	if self.TitleLabel then
		self.TitleLabel.TextColor3 = self.Window.Theme.Text
	end
	if self.Description then
		self.Description.TextColor3 = self.Window.Theme.SubText
	end
	if self.Button then
		if not self.IsColorPicker then
			self.Button.BackgroundColor3 = self.IsPrimary and self.Window.Theme.Primary or self.Window.Theme.Element
		end
		self.Button.TextColor3 = self.IsPrimary and Color3.fromRGB(8, 17, 30) or self.Window.Theme.Text
	end
	if self.Input then
		self.Input.BackgroundColor3 = self.Window.Theme.Element
		self.Input.TextColor3 = self.Window.Theme.Text
		self.Input.PlaceholderColor3 = self.Window.Theme.SubText
	end
	if self.Track then
		self.Track.BackgroundColor3 = self.Window.Theme.Element
	end
	if self.Fill then
		self.Fill.BackgroundColor3 = self.Window.Theme.Primary
	end
end

function MusagetUi:CreateWindow(config)
	config = config or {}
	local theme = copyTheme(config.Theme)
	local guiParent = resolveGuiParent()
	local old = guiParent:FindFirstChild(config.Name or "MusagetUi")
	if old then
		old:Destroy()
	end

	local window = setmetatable({
		Name = config.Name or "MusagetUi",
		Theme = theme,
		CurrentFont = config.Font or theme.Font,
		Width = math.clamp(math.floor(config.Width or 780), 480, 1200),
		Height = math.clamp(math.floor(config.Height or 540), 360, 900),
		MinWidth = math.floor(config.MinWidth or 480),
		MinHeight = math.floor(config.MinHeight or 360),
		HeaderHeight = 44,
		Connections = {},
		Tabs = {},
		Minimized = false,
		Destroyed = false,
		OnUnload = Instance.new("BindableEvent"),
	}, Window)

	window.Gui = create("ScreenGui", {
		Name = window.Name,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = config.DisplayOrder or 100,
	}, guiParent)

	local viewport = getViewport(window.Gui)
	local x = math.max(4, math.floor((viewport.X - window.Width) / 2))
	local y = math.max(4, math.floor((viewport.Y - window.Height) / 2))
	window.Root = create("Frame", {
		Name = "Window",
		Size = UDim2.fromOffset(window.Width, window.Height),
		Position = UDim2.fromOffset(x, y),
		BackgroundColor3 = theme.Background,
		BackgroundTransparency = theme.Transparency,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, window.Gui)
	corner(window.Root, 12)
	window.RootStroke = stroke(window.Root, theme.Border, 0.05)

	window.Header = create("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, window.HeaderHeight),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
	}, window.Root)
	window.HeaderLine = create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = theme.Border,
		BorderSizePixel = 0,
	}, window.Header)
	window.TitleLabel = window:_makeText("TextLabel", {
		Size = UDim2.new(1, -180, 0, 19),
		Position = UDim2.fromOffset(14, 6),
		BackgroundTransparency = 1,
		Text = tostring(config.Title or "Musaget Ui"),
		TextSize = 15,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, window.Header)
	window.SubtitleLabel = window:_makeText("TextLabel", {
		Size = UDim2.new(1, -180, 0, 13),
		Position = UDim2.fromOffset(14, 26),
		BackgroundTransparency = 1,
		Text = string.format("%s  ·  %s", tostring(config.Version or "v1"), tostring(config.Author or "by Musaget")),
		TextSize = 10,
		TextColor3 = theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, window.Header)
	window.MinimizeButton = window:_makeText("TextButton", {
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -44, 0, 7),
		BackgroundColor3 = theme.Element,
		BorderSizePixel = 0,
		Text = "−",
		TextSize = 16,
		TextColor3 = theme.Text,
		AutoButtonColor = false,
	}, window.Header)
	corner(window.MinimizeButton, 7)
	window.MinimizeButton.MouseButton1Click:Connect(function()
		window:Minimize()
	end)

	window.TabBar = create("ScrollingFrame", {
		Name = "Tabs",
		Size = UDim2.new(1, 0, 0, 42),
		Position = UDim2.fromOffset(0, window.HeaderHeight),
		BackgroundColor3 = theme.Surface,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.X,
		CanvasSize = UDim2.fromOffset(0, 0),
	}, window.Root)
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 10),
		PaddingTop = UDim.new(0, 6),
	}, window.TabBar)
	local tabLayout = create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, window.TabBar)
	window:_track(tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		window.TabBar.CanvasSize = UDim2.fromOffset(tabLayout.AbsoluteContentSize.X + 20, 0)
	end))

	window.Content = create("Frame", {
		Name = "Content",
		Size = UDim2.new(1, 0, 1, -(window.HeaderHeight + 42)),
		Position = UDim2.fromOffset(0, window.HeaderHeight + 42),
		BackgroundColor3 = theme.Background,
		BorderSizePixel = 0,
	}, window.Root)

	window.ResizeHandle = create("Frame", {
		Name = "ResizeHandle",
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(1, -18, 1, -18),
		BackgroundColor3 = theme.Accent,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		Active = true,
	}, window.Root)
	corner(window.ResizeHandle, 4)

	window.Router = createGestureRouter(window)

	local dragHandle = create("TextButton", {
		Name = "DragHandle",
		Size = UDim2.new(1, -92, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = 10,
	}, window.Header)
	dragHandle.InputBegan:Connect(function(input)
		if window.Minimized then
			return
		end
		local startPosition = Vector2.new(window.Root.Position.X.Offset, window.Root.Position.Y.Offset)
		window.Router:Begin(input, function(position, startMouse)
			local viewportSize = getViewport(window.Gui)
			local dx = position.X - startMouse.X
			local dy = position.Y - startMouse.Y
			local activeHeight = window.Minimized and window.HeaderHeight or window.Height
			local nextX = math.clamp(math.round(startPosition.X + dx), 4, math.max(4, viewportSize.X - window.Width - 4))
			local nextY = math.clamp(math.round(startPosition.Y + dy), 4, math.max(4, viewportSize.Y - activeHeight - 4))
			window.Root.Position = UDim2.fromOffset(nextX, nextY)
		end)
	end)

	window.ResizeHandle.InputBegan:Connect(function(input)
		if window.Minimized then
			return
		end
		local startSize = Vector2.new(window.Width, window.Height)
		local startPosition = Vector2.new(window.Root.Position.X.Offset, window.Root.Position.Y.Offset)
		window.Router:Begin(input, function(position, startMouse)
			local viewportSize = getViewport(window.Gui)
			local dx = position.X - startMouse.X
			local dy = position.Y - startMouse.Y
			local nextWidth = math.clamp(math.round(startSize.X + dx), window.MinWidth, math.min(1200, viewportSize.X - startPosition.X - 4))
			local nextHeight = math.clamp(math.round(startSize.Y + dy), window.MinHeight, math.min(900, viewportSize.Y - startPosition.Y - 4))
			window.Width = nextWidth
			window.Height = nextHeight
			window.Root.Size = UDim2.fromOffset(nextWidth, nextHeight)
			window.Content.Size = UDim2.new(1, 0, 1, -(window.HeaderHeight + 42))
			window:_layoutVisibleTabs()
		end)
	end)

	window:_track(window.Gui.Destroying:Connect(function()
		if window.Router then
			window.Router:Stop()
		end
	end))
	return window
end

MusagetUi.Theme = DEFAULT_THEME
MusagetUi.Window = Window
MusagetUi.Tab = Tab
MusagetUi.Section = Section
MusagetUi.Control = Control

return MusagetUi
