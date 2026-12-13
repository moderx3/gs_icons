local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local Library = {}
Library.__index = Library

local TabClass = {}
TabClass.__index = TabClass

local THEME = {
	Background = Color3.fromRGB(16, 17, 21),
	Surface = Color3.fromRGB(24, 26, 32),
	SurfaceHover = Color3.fromRGB(32, 35, 43),
	ActiveTab = Color3.fromRGB(88, 101, 242),
	Border = Color3.fromRGB(40, 43, 52),
	TextPrimary = Color3.fromRGB(235, 238, 245),
	TextSecondary = Color3.fromRGB(145, 152, 168),
}

local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = instance
	return corner
end

local function addStroke(instance, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or THEME.Border
	stroke.Thickness = thickness or 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	return stroke
end

function TabClass:CreateToggle(options)
	options = options or {}
	local labelText = options.Name or "Toggle"
	local state = options.Default == true
	local callback = options.Callback

	local row = Instance.new("TextButton")
	row.Name = labelText .. "Toggle"
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = THEME.Background
	row.Text = ""
	row.AutoButtonColor = false
	row.Parent = self._page
	addCorner(row, 8)
	addStroke(row, THEME.Border, 1)

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.Size = UDim2.fromOffset(18, 18)
	box.Position = UDim2.new(0, 10, 0.5, -9)
	box.BackgroundColor3 = state and THEME.ActiveTab or THEME.Surface
	box.BorderSizePixel = 0
	box.Parent = row
	addCorner(box, 5)
	addStroke(box, state and THEME.ActiveTab or THEME.Border, 1)

	local check = Instance.new("TextLabel")
	check.Name = "Check"
	check.Size = UDim2.fromScale(1, 1)
	check.BackgroundTransparency = 1
	check.Text = "✓"
	check.TextColor3 = Color3.new(1, 1, 1)
	check.TextSize = 12
	check.Font = Enum.Font.GothamBold
	check.Visible = state
	check.Parent = box

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.new(1, -42, 1, 0)
	label.Position = UDim2.fromOffset(36, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = THEME.TextPrimary
	label.TextSize = 13
	label.Font = Enum.Font.GothamMedium
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local function setVisual(checked)
		state = checked
		check.Visible = checked
		TweenService:Create(box, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = checked and THEME.ActiveTab or THEME.Surface,
		}):Play()
	end

	self._window:_track(row.MouseEnter:Connect(function()
		if not self._window._destroyed then
			TweenService:Create(row, TweenInfo.new(0.12), {
				BackgroundColor3 = THEME.SurfaceHover,
			}):Play()
		end
	end))

	self._window:_track(row.MouseLeave:Connect(function()
		if not self._window._destroyed then
			TweenService:Create(row, TweenInfo.new(0.12), {
				BackgroundColor3 = THEME.Background,
			}):Play()
		end
	end))

	self._window:_track(row.MouseButton1Click:Connect(function()
		if self._window._destroyed then
			return
		end
		setVisual(not state)
		if callback then
			callback(state)
		end
	end))

	return {
		Set = function(_, value)
			setVisual(value == true)
		end,
		Get = function()
			return state
		end,
	}
end

function Library:_track(conn)
	table.insert(self._connections, conn)
	return conn
end

function Library:SelectTab(tabName)
	if self._destroyed then
		return
	end
	for name, btn in pairs(self._tabs) do
		local active = (name == tabName)
		TweenService:Create(btn.button, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = active and THEME.ActiveTab or THEME.Background,
			TextColor3 = active and Color3.new(1, 1, 1) or THEME.TextSecondary,
		}):Play()
		btn.page.Visible = active
	end
end

function Library:CreateTab(tabName)
	local index = self._tabCount + 1
	self._tabCount = index

	local tabButton = Instance.new("TextButton")
	tabButton.Name = tabName .. "Tab"
	tabButton.LayoutOrder = index
	tabButton.Size = UDim2.new(1, 0, 0, 34)
	tabButton.BackgroundColor3 = THEME.Background
	tabButton.Text = tabName
	tabButton.TextColor3 = THEME.TextSecondary
	tabButton.TextSize = 13
	tabButton.Font = Enum.Font.GothamMedium
	tabButton.AutoButtonColor = false
	tabButton.Parent = self._sidebar
	addCorner(tabButton, 8)

	local page = Instance.new("ScrollingFrame")
	page.Name = tabName .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = THEME.Border
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = self._contentArea

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 12)
	padding.PaddingBottom = UDim.new(0, 12)
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = page

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0, 24)
	header.BackgroundTransparency = 1
	header.Text = tabName
	header.TextColor3 = THEME.TextPrimary
	header.TextSize = 15
	header.Font = Enum.Font.GothamBold
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Parent = page

	self:_track(tabButton.MouseEnter:Connect(function()
		if not self._destroyed and not page.Visible then
			TweenService:Create(tabButton, TweenInfo.new(0.12), {
				BackgroundColor3 = THEME.SurfaceHover,
				TextColor3 = THEME.TextPrimary,
			}):Play()
		end
	end))

	self:_track(tabButton.MouseLeave:Connect(function()
		if not self._destroyed and not page.Visible then
			TweenService:Create(tabButton, TweenInfo.new(0.12), {
				BackgroundColor3 = THEME.Background,
				TextColor3 = THEME.TextSecondary,
			}):Play()
		end
	end))

	self:_track(tabButton.MouseButton1Click:Connect(function()
		self:SelectTab(tabName)
	end))

	self._tabs[tabName] = {
		button = tabButton,
		page = page,
	}

	if index == 1 then
		self:SelectTab(tabName)
	end

	local tabObj = setmetatable({
		_window = self,
		_page = page,
		Name = tabName,
	}, TabClass)

	return tabObj
end

function Library:SetVisible(visible)
	if self._destroyed or not self._mainFrame then
		return
	end
	self._mainFrame.Visible = visible == true
	self._wasVisibleBeforeMenu = self._mainFrame.Visible
end

function Library:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true

	for _, conn in ipairs(self._connections) do
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
	table.clear(self._connections)
	table.clear(self._tabs)

	if self._screenGui then
		self._screenGui:Destroy()
	end
end

function Library:CreateWindow(options)
	options = options or {}
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local oldGui = playerGui:FindFirstChild("MinimalDarkTabsGui")
	if oldGui then
		oldGui:Destroy()
	end

	local win = setmetatable({
		_connections = {},
		_tabs = {},
		_tabCount = 0,
		_destroyed = false,
		_wasVisibleBeforeMenu = true,
	}, Library)

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "MinimalDarkTabsGui"
	screenGui.ResetOnSpawn = false
	screenGui.DisplayOrder = options.DisplayOrder or 1000000
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = options.IgnoreGuiInset ~= false
	screenGui.Parent = playerGui
	win._screenGui = screenGui

	local mainFrame = Instance.new("Frame")
	mainFrame.Name = "MainFrame"
	mainFrame.Size = UDim2.fromOffset(540, 340)
	mainFrame.Position = UDim2.fromScale(0.5, 0.5)
	mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	mainFrame.BackgroundColor3 = THEME.Background
	mainFrame.BorderSizePixel = 0
	mainFrame.Visible = true
	mainFrame.Parent = screenGui
	addCorner(mainFrame, 12)
	addStroke(mainFrame, THEME.Border, 1)
	win._mainFrame = mainFrame

	local topBar = Instance.new("Frame")
	topBar.Name = "TopBar"
	topBar.Size = UDim2.new(1, 0, 0, 40)
	topBar.BackgroundColor3 = THEME.Surface
	topBar.BorderSizePixel = 0
	topBar.Parent = mainFrame
	addCorner(topBar, 12)

	local topBarCover = Instance.new("Frame")
	topBarCover.Size = UDim2.new(1, 0, 0, 12)
	topBarCover.Position = UDim2.new(0, 0, 1, -12)
	topBarCover.BackgroundColor3 = THEME.Surface
	topBarCover.BorderSizePixel = 0
	topBarCover.Parent = topBar

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -28, 1, 0)
	titleLabel.Position = UDim2.fromOffset(14, 0)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = options.Title or "PANEL"
	titleLabel.TextColor3 = THEME.TextPrimary
	titleLabel.TextSize = 13
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = topBar

	do
		local dragging = false
		local dragInput = nil
		local dragStart = nil
		local startPos = nil

		win:_track(topBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = mainFrame.Position

				local endedConn
				endedConn = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if endedConn then
							endedConn:Disconnect()
						end
					end
				end)
				win:_track(endedConn)
			end
		end))

		win:_track(topBar.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end))

		win:_track(UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				mainFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end))
	end

	local bodyFrame = Instance.new("Frame")
	bodyFrame.Name = "BodyFrame"
	bodyFrame.Size = UDim2.new(1, 0, 1, -40)
	bodyFrame.Position = UDim2.fromOffset(0, 40)
	bodyFrame.BackgroundTransparency = 1
	bodyFrame.Parent = mainFrame

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, 136, 1, -16)
	sidebar.Position = UDim2.fromOffset(8, 8)
	sidebar.BackgroundColor3 = THEME.Surface
	sidebar.BorderSizePixel = 0
	sidebar.Parent = bodyFrame
	addCorner(sidebar, 10)
	addStroke(sidebar, THEME.Border, 1)
	win._sidebar = sidebar

	local tabLayout = Instance.new("UIListLayout")
	tabLayout.Padding = UDim.new(0, 6)
	tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabLayout.Parent = sidebar

	local tabPadding = Instance.new("UIPadding")
	tabPadding.PaddingTop = UDim.new(0, 8)
	tabPadding.PaddingBottom = UDim.new(0, 8)
	tabPadding.PaddingLeft = UDim.new(0, 8)
	tabPadding.PaddingRight = UDim.new(0, 8)
	tabPadding.Parent = sidebar

	local contentArea = Instance.new("Frame")
	contentArea.Name = "ContentArea"
	contentArea.Size = UDim2.new(1, -160, 1, -16)
	contentArea.Position = UDim2.fromOffset(152, 8)
	contentArea.BackgroundColor3 = THEME.Surface
	contentArea.BorderSizePixel = 0
	contentArea.Parent = bodyFrame
	addCorner(contentArea, 10)
	addStroke(contentArea, THEME.Border, 1)
	win._contentArea = contentArea

	local toggleKey = options.ToggleKey or Enum.KeyCode.Insert

	win:_track(GuiService.MenuOpened:Connect(function()
		if win._destroyed or not mainFrame then
			return
		end
		win._wasVisibleBeforeMenu = mainFrame.Visible
		screenGui.DisplayOrder = options.DisplayOrder or 1000000
		if win._wasVisibleBeforeMenu then
			mainFrame.Visible = true
		end
	end))

	win:_track(GuiService.MenuClosed:Connect(function()
		if win._destroyed or not mainFrame then
			return
		end
		screenGui.DisplayOrder = options.DisplayOrder or 1000000
		mainFrame.Visible = win._wasVisibleBeforeMenu
	end))

	win:_track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if win._destroyed then
			return
		end
		if input.KeyCode == toggleKey then
			win:SetVisible(not mainFrame.Visible)
		end
	end))

	return win
end

function TabClass:CreateSlider(options)
    options = options or {}

    local name = options.Name or "Slider"
    local min = options.Min or 0
    local max = options.Max or 100
    local value = math.clamp(options.Default or min, min, max)
    local callback = options.Callback

    local row = Instance.new("Frame")
    row.Name = name .. "Slider"
    row.Size = UDim2.new(1, 0, 0, 54)
    row.BackgroundColor3 = THEME.Background
    row.BorderSizePixel = 0
    row.Parent = self._page
    addCorner(row, 8)
    addStroke(row, THEME.Border, 1)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 0, 22)
    label.Position = UDim2.fromOffset(10, 4)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = THEME.TextPrimary
    label.TextSize = 13
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.fromOffset(40, 22)
    valueLabel.Position = UDim2.new(1, -50, 0, 4)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextColor3 = THEME.TextSecondary
    valueLabel.TextSize = 12
    valueLabel.Font = Enum.Font.GothamMedium
    valueLabel.Text = tostring(value)
    valueLabel.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 5)
    bar.Position = UDim2.fromOffset(10, 37)
    bar.BackgroundColor3 = THEME.Surface
    bar.BorderSizePixel = 0
    bar.Parent = row
    addCorner(bar, 5)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((value - min) / math.max(max - min, 1), 0, 1, 0)
    fill.BackgroundColor3 = THEME.ActiveTab
    fill.BorderSizePixel = 0
    fill.Parent = bar
    addCorner(fill, 5)

    local dragging = false

    local function setValue(newValue)
        value = math.clamp(math.floor(newValue + 0.5), min, max)
        fill.Size = UDim2.new((value - min) / math.max(max - min, 1), 0, 1, 0)
        valueLabel.Text = tostring(value)

        if callback then
            callback(value)
        end
    end

    local function update(input)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local position = math.clamp((input.Position.X - bar.AbsolutePosition.X) / width, 0, 1)
        setValue(min + (max - min) * position)
    end

    self._window:_track(bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end))

    self._window:_track(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end))

    self._window:_track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end))

    return {
        Set = setValue,
        Get = function()
            return value
        end
    }
end

return Library