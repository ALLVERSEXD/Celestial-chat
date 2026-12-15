-- Rubo Pro (Rebuilt & Cleaned Luau UI Hub)
-- Reconstructed from Dex Utility dump into clean, runnable Luau.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Safe UI parent
local ParentContainer
local ok, hui = pcall(function()
	return gethui and gethui()
end)
if ok and hui then
	ParentContainer = hui
else
	ParentContainer = LP:WaitForChild("PlayerGui")
end

-- Remove previous instance if re-executed
local existing = ParentContainer:FindFirstChild("RuboPro")
if existing then
	existing:Destroy()
end

-- Theme Palette
local Theme = {
	BgDark = Color3.fromRGB(11, 11, 16),
	Panel = Color3.fromRGB(18, 18, 26),
	Control = Color3.fromRGB(28, 28, 40),
	ToggleOff = Color3.fromRGB(52, 52, 68),
	Stroke = Color3.fromRGB(42, 42, 58),
	AccentPink = Color3.fromRGB(255, 55, 150),
	AccentPurple = Color3.fromRGB(140, 80, 255),
	TextMain = Color3.fromRGB(245, 245, 250),
	TextMuted = Color3.fromRGB(145, 145, 165),
	Success = Color3.fromRGB(50, 220, 120),
	Danger = Color3.fromRGB(255, 70, 80),
	Warn = Color3.fromRGB(255, 185, 40),
}

-- State
local State = {
	MenuOpen = true,
	Minimized = false,
	MenuKey = Enum.KeyCode.RightShift,
	SoundEnabled = true,
	Fly = false,
	FlySpeed = 50,
	CustomSpeed = false,
	WalkSpeed = 50,
	CustomJump = false,
	JumpPower = 100,
	Noclip = false,
	InfiniteJump = false,
	Gravity = workspace.Gravity,
	FOV = Camera and Camera.FieldOfView or 70,
	ESP = false,
	ESPBoxes = true,
	ESPNames = true,
	ESPDistance = true,
	ESPTracers = false,
	Aimbot = false,
	AimFOV = 120,
	AimSmoothness = 15,
	TeamCheck = true,
	Fullbright = false,
	NoFog = false,
	AntiAFK = false,
}

local Connections = {}
local ESPObjects = {}

local function playSound(soundId, volume, speed)
	if not State.SoundEnabled then return end
	pcall(function()
		local s = Instance.new("Sound")
		s.SoundId = soundId
		s.Volume = volume or 0.25
		s.PlaybackSpeed = speed or 1
		s.Parent = SoundService
		s:Play()
		Debris:AddItem(s, 3)
	end)
end

-- Root ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RuboPro"
ScreenGui.DisplayOrder = 999
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentContainer

-- Toast Container
local ToastContainer = Instance.new("Frame")
ToastContainer.Name = "Toasts"
ToastContainer.AnchorPoint = Vector2.new(1, 0)
ToastContainer.Position = UDim2.new(1, -14, 0, 14)
ToastContainer.Size = UDim2.new(0, 290, 1, -28)
ToastContainer.BackgroundTransparency = 1
ToastContainer.ZIndex = 50
ToastContainer.Parent = ScreenGui

local ToastLayout = Instance.new("UIListLayout")
ToastLayout.SortOrder = Enum.SortOrder.LayoutOrder
ToastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.Padding = UDim.new(0, 8)
ToastLayout.Parent = ToastContainer

local toastCounter = 0
local function notify(title, message, accentColor, duration)
	toastCounter += 1
	accentColor = accentColor or Theme.Success
	duration = duration or 2.2

	local holder = Instance.new("Frame")
	holder.LayoutOrder = toastCounter
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.new(1, 0, 0, 62)
	holder.Parent = ToastContainer

	local card = Instance.new("Frame")
	card.ClipsDescendants = true
	card.Position = UDim2.new(1, 60, 0, 0)
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = Theme.Panel
	card.BorderSizePixel = 0
	card.Parent = holder

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentColor
	stroke.Transparency = 0.55
	stroke.Parent = card

	local bar = Instance.new("Frame")
	bar.Position = UDim2.new(0, 10, 0, 10)
	bar.Size = UDim2.new(0, 4, 1, -20)
	bar.BackgroundColor3 = accentColor
	bar.BorderSizePixel = 0
	bar.Parent = card

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 2)
	barCorner.Parent = bar

	local titleLbl = Instance.new("TextLabel")
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.new(0, 24, 0, 9)
	titleLbl.Size = UDim2.new(1, -34, 0, 16)
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 13
	titleLbl.TextColor3 = Theme.TextMain
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.Text = title
	titleLbl.Parent = card

	local msgLbl = Instance.new("TextLabel")
	msgLbl.BackgroundTransparency = 1
	msgLbl.Position = UDim2.new(0, 24, 0, 26)
	msgLbl.Size = UDim2.new(1, -34, 0, 28)
	msgLbl.Font = Enum.Font.GothamMedium
	msgLbl.TextSize = 12
	msgLbl.TextWrapped = true
	msgLbl.TextColor3 = Theme.TextMuted
	msgLbl.TextXAlignment = Enum.TextXAlignment.Left
	msgLbl.TextYAlignment = Enum.TextYAlignment.Top
	msgLbl.Text = message
	msgLbl.Parent = card

	local progress = Instance.new("Frame")
	progress.Position = UDim2.new(0, 0, 1, -2)
	progress.Size = UDim2.new(1, 0, 0, 2)
	progress.BackgroundColor3 = accentColor
	progress.BorderSizePixel = 0
	progress.Parent = card

	TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0, 0, 0, 0)
	}):Play()

	TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
		Size = UDim2.new(0, 0, 0, 2)
	}):Play()

	task.delay(duration, function()
		if card and card.Parent then
			local outTween = TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Position = UDim2.new(1, 60, 0, 0)
			})
			outTween:Play()
			outTween.Completed:Wait()
		end
		if holder then
			holder:Destroy()
		end
	end)
end

-- Main Hub Container
local Hub = Instance.new("Frame")
Hub.Name = "Hub"
Hub.AnchorPoint = Vector2.new(0.5, 0.5)
Hub.Position = UDim2.new(0.5, 0, 0.5, 0)
Hub.Size = UDim2.new(0, 600, 0, 400)
Hub.BackgroundTransparency = 1
Hub.Visible = true
Hub.Parent = ScreenGui

local Shadow = Instance.new("ImageLabel")
Shadow.Name = "Shadow"
Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
Shadow.Position = UDim2.new(0.5, 0, 0.5, 6)
Shadow.Size = UDim2.new(1, 70, 1, 70)
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://6014261993"
Shadow.ImageColor3 = Color3.new(0, 0, 0)
Shadow.ImageTransparency = 0.35
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(49, 49, 450, 450)
Shadow.ZIndex = 0
Shadow.Parent = Hub

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(1, 0, 1, 0)
Main.BackgroundColor3 = Color3.new(1, 1, 1)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Hub

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = Main

local MainGradient = Instance.new("UIGradient")
MainGradient.Color = ColorSequence.new(Color3.fromRGB(16, 13, 26), Color3.fromRGB(8, 8, 12))
MainGradient.Rotation = 90
MainGradient.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.new(1, 1, 1)
MainStroke.Thickness = 1.6
MainStroke.Transparency = 0.05
MainStroke.Parent = Main

local StrokeGradient = Instance.new("UIGradient")
StrokeGradient.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
StrokeGradient.Parent = MainStroke

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 150, 1, 0)
Sidebar.BackgroundColor3 = Theme.Panel
Sidebar.BackgroundTransparency = 0.15
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 16)
SidebarCorner.Parent = Sidebar

local BrandTitle = Instance.new("TextLabel")
BrandTitle.BackgroundTransparency = 1
BrandTitle.Position = UDim2.new(0, 16, 0, 14)
BrandTitle.Size = UDim2.new(1, -28, 0, 34)
BrandTitle.Font = Enum.Font.GothamBlack
BrandTitle.TextSize = 30
BrandTitle.TextColor3 = Color3.new(1, 1, 1)
BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
BrandTitle.Text = "RUBO"
BrandTitle.Parent = Sidebar

local BrandGradient = Instance.new("UIGradient")
BrandGradient.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
BrandGradient.Parent = BrandTitle

local SubTitle = Instance.new("TextLabel")
SubTitle.BackgroundTransparency = 1
SubTitle.Position = UDim2.new(0, 16, 0, 48)
SubTitle.Size = UDim2.new(1, -28, 0, 14)
SubTitle.Font = Enum.Font.GothamBold
SubTitle.TextSize = 10
SubTitle.TextColor3 = Theme.TextMuted
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.Text = "PRO EXECUTOR v3.0"
SubTitle.Parent = Sidebar

local TabList = Instance.new("Frame")
TabList.BackgroundTransparency = 1
TabList.Position = UDim2.new(0, 10, 0, 78)
TabList.Size = UDim2.new(1, -20, 1, -150)
TabList.Parent = Sidebar

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.Padding = UDim.new(0, 6)
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabListLayout.Parent = TabList

local UserLabel = Instance.new("TextLabel")
UserLabel.BackgroundTransparency = 1
UserLabel.Position = UDim2.new(0, 16, 1, -52)
UserLabel.Size = UDim2.new(1, -28, 0, 16)
UserLabel.Font = Enum.Font.GothamBold
UserLabel.TextSize = 12
UserLabel.TextColor3 = Theme.TextMain
UserLabel.TextXAlignment = Enum.TextXAlignment.Left
UserLabel.TextTruncate = Enum.TextTruncate.AtEnd
UserLabel.Text = LP.DisplayName or LP.Name
UserLabel.Parent = Sidebar

local KeyHint = Instance.new("TextLabel")
KeyHint.BackgroundTransparency = 1
KeyHint.Position = UDim2.new(0, 16, 1, -34)
KeyHint.Size = UDim2.new(1, -28, 0, 14)
KeyHint.Font = Enum.Font.GothamMedium
KeyHint.TextSize = 10
KeyHint.TextColor3 = Theme.TextMuted
KeyHint.TextXAlignment = Enum.TextXAlignment.Left
KeyHint.Text = "Menu key: RightShift"
KeyHint.Parent = Sidebar

-- Content Area
local ContentArea = Instance.new("Frame")
ContentArea.BackgroundTransparency = 1
ContentArea.Position = UDim2.new(0, 150, 0, 0)
ContentArea.Size = UDim2.new(1, -150, 1, 0)
ContentArea.Parent = Main

-- Top Header (Draggable)
local Header = Instance.new("Frame")
Header.BackgroundTransparency = 1
Header.Size = UDim2.new(1, 0, 0, 54)
Header.Parent = ContentArea

local PageTitle = Instance.new("TextLabel")
PageTitle.BackgroundTransparency = 1
PageTitle.Position = UDim2.new(0, 18, 0, 9)
PageTitle.Size = UDim2.new(1, -120, 0, 22)
PageTitle.Font = Enum.Font.GothamBlack
PageTitle.TextSize = 18
PageTitle.TextColor3 = Theme.TextMain
PageTitle.TextXAlignment = Enum.TextXAlignment.Left
PageTitle.Text = "Executor"
PageTitle.Parent = Header

local PageDesc = Instance.new("TextLabel")
PageDesc.BackgroundTransparency = 1
PageDesc.Position = UDim2.new(0, 18, 0, 31)
PageDesc.Size = UDim2.new(1, -120, 0, 14)
PageDesc.Font = Enum.Font.GothamMedium
PageDesc.TextSize = 11
PageDesc.TextColor3 = Theme.TextMuted
PageDesc.TextXAlignment = Enum.TextXAlignment.Left
PageDesc.Text = "Write, save, and execute Luau scripts"
PageDesc.Parent = Header

local Divider = Instance.new("Frame")
Divider.Position = UDim2.new(0, 12, 1, -1)
Divider.Size = UDim2.new(1, -24, 0, 1)
Divider.BackgroundColor3 = Theme.Stroke
Divider.BorderSizePixel = 0
Divider.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 28)
CloseBtn.Position = UDim2.new(1, -44, 0, 13)
CloseBtn.BackgroundColor3 = Theme.Danger
CloseBtn.BorderSizePixel = 0
CloseBtn.AutoButtonColor = false
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.Text = "X"
CloseBtn.Parent = Header

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 10)
CloseCorner.Parent = CloseBtn

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 32, 0, 28)
MinBtn.Position = UDim2.new(1, -82, 0, 13)
MinBtn.BackgroundColor3 = Theme.Control
MinBtn.BorderSizePixel = 0
MinBtn.AutoButtonColor = false
MinBtn.Font = Enum.Font.GothamBlack
MinBtn.TextSize = 12
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.Text = "-"
MinBtn.Parent = Header

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 10)
MinCorner.Parent = MinBtn

-- Draggable Window Logic
do
	local dragging = false
	local dragStart, startPos
	Header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Hub.Position
		end
	end)
	table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			Hub.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
	table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- Pages Holder
local PagesHolder = Instance.new("Frame")
PagesHolder.BackgroundTransparency = 1
PagesHolder.Position = UDim2.new(0, 12, 0, 60)
PagesHolder.Size = UDim2.new(1, -24, 1, -66)
PagesHolder.ClipsDescendants = true
PagesHolder.Parent = ContentArea

local Tabs = {}

local function selectTab(tabObj)
	for _, t in ipairs(Tabs) do
		local isSelected = (t == tabObj)
		t.Page.Visible = isSelected
		t.Indicator.Visible = isSelected
		t.Label.TextColor3 = isSelected and Theme.TextMain or Theme.TextMuted
		TweenService:Create(t.Button, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			BackgroundTransparency = isSelected and 0.1 or 1
		}):Play()
		if isSelected then
			t.Page.Position = UDim2.new(0, 0, 0, 12)
			TweenService:Create(t.Page, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = UDim2.new(0, 0, 0, 0)
			}):Play()
		end
	end
	PageTitle.Text = tabObj.Title
	PageDesc.Text = tabObj.Desc
end

local function createTab(order, labelText, titleText, descText, isCustomFrame)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 36)
	btn.BackgroundColor3 = Theme.Control
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.Parent = TabList

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	local indicator = Instance.new("Frame")
	indicator.Visible = false
	indicator.Position = UDim2.new(0, 4, 0.5, -9)
	indicator.Size = UDim2.new(0, 3, 0, 18)
	indicator.BackgroundColor3 = Color3.new(1, 1, 1)
	indicator.BorderSizePixel = 0
	indicator.Parent = btn

	local indCorner = Instance.new("UICorner")
	indCorner.CornerRadius = UDim.new(1, 0)
	indCorner.Parent = indicator

	local indGrad = Instance.new("UIGradient")
	indGrad.Rotation = 90
	indGrad.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
	indGrad.Parent = indicator

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 18, 0, 0)
	lbl.Size = UDim2.new(1, -24, 1, 0)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 12
	lbl.TextColor3 = Theme.TextMuted
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = labelText
	lbl.Parent = btn

	local page
	if isCustomFrame then
		page = Instance.new("Frame")
		page.BackgroundTransparency = 1
		page.Size = UDim2.new(1, 0, 1, 0)
		page.Visible = false
		page.Parent = PagesHolder
	else
		page = Instance.new("ScrollingFrame")
		page.Visible = false
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.ScrollBarImageColor3 = Theme.AccentPink
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.Parent = PagesHolder

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 2)
		pad.PaddingBottom = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.Parent = page
	end

	local tabObj = {
		Button = btn,
		Indicator = indicator,
		Label = lbl,
		Page = page,
		Title = titleText,
		Desc = descText,
	}
	table.insert(Tabs, tabObj)

	btn.MouseEnter:Connect(function()
		playSound("rbxasset://sounds/button.wav", 0.08, 1.7)
	end)

	btn.MouseButton1Click:Connect(function()
		playSound("rbxasset://sounds/button.wav", 0.3, 1.15)
		selectTab(tabObj)
	end)

	return page, tabObj
end

-- UI Component Helpers
local function addSection(parent, order, text)
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = order
	lbl.Size = UDim2.new(1, 0, 0, 20)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 11
	lbl.TextColor3 = Theme.AccentPink
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = text
	lbl.Parent = parent

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.Parent = lbl
end

local function addToggle(parent, order, title, subtitle, defaultVal, callback)
	local state = defaultVal or false

	local card = Instance.new("Frame")
	card.LayoutOrder = order
	card.Size = UDim2.new(1, 0, 0, subtitle and 54 or 44)
	card.BackgroundColor3 = Theme.Panel
	card.BorderSizePixel = 0
	card.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Stroke
	stroke.Transparency = 0.2
	stroke.Parent = card

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = subtitle and UDim2.new(0, 14, 0, 9) or UDim2.new(0, 14, 0, 0)
	tLbl.Size = subtitle and UDim2.new(1, -80, 0, 18) or UDim2.new(1, -80, 0, 44)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 13
	tLbl.TextColor3 = Theme.TextMain
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Text = title
	tLbl.Parent = card

	if subtitle then
		local sLbl = Instance.new("TextLabel")
		sLbl.BackgroundTransparency = 1
		sLbl.Position = UDim2.new(0, 14, 0, 28)
		sLbl.Size = UDim2.new(1, -80, 0, 14)
		sLbl.Font = Enum.Font.GothamMedium
		sLbl.TextSize = 11
		sLbl.TextColor3 = Theme.TextMuted
		sLbl.TextXAlignment = Enum.TextXAlignment.Left
		sLbl.TextTruncate = Enum.TextTruncate.AtEnd
		sLbl.Text = subtitle
		sLbl.Parent = card
	end

	local pill = Instance.new("Frame")
	pill.Position = UDim2.new(1, -58, 0.5, -12)
	pill.Size = UDim2.new(0, 44, 0, 24)
	pill.BackgroundColor3 = state and Theme.AccentPink or Theme.ToggleOff
	pill.BorderSizePixel = 0
	pill.Parent = card

	local pillCorner = Instance.new("UICorner")
	pillCorner.CornerRadius = UDim.new(1, 0)
	pillCorner.Parent = pill

	local knob = Instance.new("Frame")
	knob.Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = pill

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local hit = Instance.new("TextButton")
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.Size = UDim2.new(1, 0, 1, 0)
	hit.ZIndex = 3
	hit.Parent = card

	hit.MouseEnter:Connect(function()
		playSound("rbxasset://sounds/button.wav", 0.08, 1.7)
		TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Control }):Play()
	end)

	hit.MouseLeave:Connect(function()
		TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Panel }):Play()
	end)

	hit.MouseButton1Click:Connect(function()
		state = not state
		playSound("rbxasset://sounds/switch.wav", 0.4, state and 1.3 or 0.8)
		TweenService:Create(pill, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			BackgroundColor3 = state and Theme.AccentPink or Theme.ToggleOff
		}):Play()
		TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		}):Play()
		if callback then
			callback(state)
		end
	end)
end

local function addSlider(parent, order, title, minVal, maxVal, defaultVal, callback)
	local current = math.clamp(defaultVal, minVal, maxVal)

	local card = Instance.new("Frame")
	card.LayoutOrder = order
	card.Size = UDim2.new(1, 0, 0, 58)
	card.BackgroundColor3 = Theme.Panel
	card.BorderSizePixel = 0
	card.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Stroke
	stroke.Transparency = 0.2
	stroke.Parent = card

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.new(0, 14, 0, 9)
	tLbl.Size = UDim2.new(0.6, 0, 0, 16)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 13
	tLbl.TextColor3 = Theme.TextMain
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Text = title
	tLbl.Parent = card

	local valLbl = Instance.new("TextLabel")
	valLbl.BackgroundTransparency = 1
	valLbl.Position = UDim2.new(0.6, 0, 0, 9)
	valLbl.Size = UDim2.new(0.4, -14, 0, 16)
	valLbl.Font = Enum.Font.GothamBlack
	valLbl.TextSize = 12
	valLbl.TextColor3 = Theme.TextMuted
	valLbl.TextXAlignment = Enum.TextXAlignment.Right
	valLbl.Text = tostring(current)
	valLbl.Parent = card

	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 14, 0, 38)
	track.Size = UDim2.new(1, -28, 0, 8)
	track.BackgroundColor3 = Theme.Control
	track.BorderSizePixel = 0
	track.Parent = card

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(1, 0)
	trackCorner.Parent = track

	local alpha0 = (current - minVal) / math.max(1, (maxVal - minVal))
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(alpha0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = fill

	local fillGrad = Instance.new("UIGradient")
	fillGrad.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
	fillGrad.Parent = fill

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(1, 0, 0.5, 0)
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = fill

	local knobCorner = Instance.new("UICorner")
	knobCorner.CornerRadius = UDim.new(1, 0)
	knobCorner.Parent = knob

	local knobStroke = Instance.new("UIStroke")
	knobStroke.Color = Theme.BgDark
	knobStroke.Thickness = 2
	knobStroke.Parent = knob

	local hit = Instance.new("TextButton")
	hit.BackgroundTransparency = 1
	hit.Position = UDim2.new(0, 8, 0, 27)
	hit.Size = UDim2.new(1, -16, 0, 30)
	hit.Text = ""
	hit.ZIndex = 3
	hit.Parent = card

	local sliding = false
	local function updateFromInput(posX)
		local rel = math.clamp((posX - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
		local value = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
		current = value
		fill.Size = UDim2.new(rel, 0, 1, 0)
		valLbl.Text = tostring(value)
		if callback then
			callback(value)
		end
	end

	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromInput(input.Position.X)
		end
	end)

	table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position.X)
		end
	end))

	table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end))
end

local function addButton(parent, order, text, isAccent, callback)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, 38)
	btn.BackgroundColor3 = isAccent and Color3.new(1, 1, 1) or Theme.Control
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Font = Enum.Font.GothamBlack
	btn.TextSize = 12
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = text
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = btn

	if isAccent then
		local grad = Instance.new("UIGradient")
		grad.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
		grad.Parent = btn
	else
		local stroke = Instance.new("UIStroke")
		stroke.Color = Theme.Stroke
		stroke.Transparency = 0.3
		stroke.Parent = btn
	end

	btn.MouseEnter:Connect(function()
		playSound("rbxasset://sounds/button.wav", 0.08, 1.7)
	end)

	btn.MouseButton1Click:Connect(function()
		playSound("rbxasset://sounds/electronicpingshort.wav", 0.35, 1.35)
		if callback then
			callback()
		end
	end)

	return btn
end

-- Create Tabs (Matching all 6 tabs from the dump)
local ExecPage, ExecTab = createTab(1, "EXECUTOR", "Executor", "Write, save, and execute Luau scripts", true)
local PlayerPage = createTab(2, "PLAYER", "Player Mods", "Movement, camera and character tools", false)
local VisualsPage = createTab(3, "VISUALS", "Visuals", "ESP and lighting controls", false)
local CombatPage = createTab(4, "COMBAT", "Combat", "Aim assist settings", false)
local UtilityPage = createTab(5, "UTILITY", "Utility", "Server tools and performance", false)
local SettingsPage = createTab(6, "SETTINGS", "Settings", "Interface, sound and theme", false)

-- Build Executor Tab
do
	local banner = Instance.new("Frame")
	banner.Name = "DiscordBanner"
	banner.ClipsDescendants = true
	banner.Size = UDim2.new(1, 0, 0, 74)
	banner.BackgroundColor3 = Color3.fromRGB(14, 12, 24)
	banner.BorderSizePixel = 0
	banner.Parent = ExecPage

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 12)
	bCorner.Parent = banner

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Color3.new(1, 1, 1)
	bStroke.Transparency = 0.1
	bStroke.Thickness = 1.4
	bStroke.Parent = banner

	local bGrad = Instance.new("UIGradient")
	bGrad.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
	bGrad.Parent = bStroke

	local bTitle = Instance.new("TextLabel")
	bTitle.BackgroundTransparency = 1
	bTitle.Position = UDim2.new(0, 16, 0, 8)
	bTitle.Size = UDim2.new(1, -155, 0, 24)
	bTitle.Font = Enum.Font.GothamBlack
	bTitle.TextSize = 20
	bTitle.TextColor3 = Color3.new(1, 1, 1)
	bTitle.TextXAlignment = Enum.TextXAlignment.Left
	bTitle.Text = "RUBO SCRIPTZ"
	bTitle.Parent = banner

	local tGrad = Instance.new("UIGradient")
	tGrad.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
	tGrad.Parent = bTitle

	local discordLink = Instance.new("TextButton")
	discordLink.BackgroundTransparency = 1
	discordLink.Position = UDim2.new(0, 16, 0, 36)
	discordLink.Size = UDim2.new(1, -155, 0, 18)
	discordLink.Font = Enum.Font.GothamBold
	discordLink.TextSize = 13
	discordLink.TextColor3 = Theme.AccentPink
	discordLink.TextXAlignment = Enum.TextXAlignment.Left
	discordLink.Text = "discord.gg/PQTVqd675"
	discordLink.Parent = banner

	local bSub = Instance.new("TextLabel")
	bSub.BackgroundTransparency = 1
	bSub.Position = UDim2.new(0, 16, 0, 54)
	bSub.Size = UDim2.new(1, -155, 0, 14)
	bSub.Font = Enum.Font.GothamMedium
	bSub.TextSize = 10
	bSub.TextColor3 = Theme.TextMuted
	bSub.TextXAlignment = Enum.TextXAlignment.Left
	bSub.Text = "Tap the link or JOIN to copy the invite"
	bSub.Parent = banner

	local joinBtn = Instance.new("TextButton")
	joinBtn.Size = UDim2.new(0, 118, 0, 34)
	joinBtn.Position = UDim2.new(1, -130, 0.5, -17)
	joinBtn.BackgroundColor3 = Color3.new(1, 1, 1)
	joinBtn.BorderSizePixel = 0
	joinBtn.AutoButtonColor = false
	joinBtn.Font = Enum.Font.GothamBlack
	joinBtn.TextSize = 12
	joinBtn.TextColor3 = Color3.new(1, 1, 1)
	joinBtn.Text = "JOIN DISCORD"
	joinBtn.Parent = banner

	local jCorner = Instance.new("UICorner")
	jCorner.CornerRadius = UDim.new(0, 10)
	jCorner.Parent = joinBtn

	local jGrad = Instance.new("UIGradient")
	jGrad.Color = ColorSequence.new(Theme.AccentPink, Theme.AccentPurple)
	jGrad.Parent = joinBtn

	local function copyDiscord()
		local okClip = pcall(function()
			if setclipboard then
				setclipboard("https://discord.gg/PQTVqd675")
			end
		end)
		playSound("rbxasset://sounds/electronicpingshort.wav", 0.4, 1.35)
		if okClip and setclipboard then
			notify("Copied", "Discord invite copied to clipboard.", Theme.Success)
		else
			notify("Invite", "discord.gg/PQTVqd675", Theme.AccentPink)
		end
	end
	discordLink.MouseButton1Click:Connect(copyDiscord)
	joinBtn.MouseButton1Click:Connect(copyDiscord)

	local editorBoxBg = Instance.new("Frame")
	editorBoxBg.Position = UDim2.new(0, 0, 0, 82)
	editorBoxBg.Size = UDim2.new(1, 0, 1, -130)
	editorBoxBg.BackgroundColor3 = Color3.fromRGB(9, 9, 14)
	editorBoxBg.BorderSizePixel = 0
	editorBoxBg.Parent = ExecPage

	local eCorner = Instance.new("UICorner")
	eCorner.CornerRadius = UDim.new(0, 12)
	eCorner.Parent = editorBoxBg

	local eStroke = Instance.new("UIStroke")
	eStroke.Color = Theme.Stroke
	eStroke.Transparency = 0.1
	eStroke.Parent = editorBoxBg

	local editorScroll = Instance.new("ScrollingFrame")
	editorScroll.Position = UDim2.new(0, 8, 0, 8)
	editorScroll.Size = UDim2.new(1, -16, 1, -16)
	editorScroll.BackgroundTransparency = 1
	editorScroll.BorderSizePixel = 0
	editorScroll.ScrollBarThickness = 3
	editorScroll.ScrollBarImageColor3 = Theme.AccentPink
	editorScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	editorScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	editorScroll.Parent = editorBoxBg

	local codeBox = Instance.new("TextBox")
	codeBox.MultiLine = true
	codeBox.TextWrapped = true
	codeBox.ClearTextOnFocus = false
	codeBox.BackgroundTransparency = 1
	codeBox.Size = UDim2.new(1, -8, 0, 0)
	codeBox.AutomaticSize = Enum.AutomaticSize.Y
	codeBox.Font = Enum.Font.Code
	codeBox.TextSize = 13
	codeBox.TextColor3 = Color3.fromRGB(195, 255, 215)
	codeBox.PlaceholderColor3 = Theme.TextMuted
	codeBox.PlaceholderText = "-- Paste or write your Lua script here..."
	codeBox.TextXAlignment = Enum.TextXAlignment.Left
	codeBox.TextYAlignment = Enum.TextYAlignment.Top
	codeBox.Text = '-- Rubo Pro Executor
print("Rubo is ready!")'
	codeBox.Parent = editorScroll

	local minSize = Instance.new("UISizeConstraint")
	minSize.MinSize = Vector2.new(0, 175)
	minSize.Parent = codeBox

	local btnBar = Instance.new("Frame")
	btnBar.Position = UDim2.new(0, 0, 1, -40)
	btnBar.Size = UDim2.new(1, 0, 0, 40)
	btnBar.BackgroundTransparency = 1
	btnBar.Parent = ExecPage

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(1 / 6, -5, 1, 0)
	grid.CellPadding = UDim2.new(0, 6, 0, 0)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = btnBar

	local function makeActionBtn(order, label, accent, onClick)
		local b = Instance.new("TextButton")
		b.LayoutOrder = order
		b.BackgroundColor3 = accent or Theme.Control
		b.BorderSizePixel = 0
		b.AutoButtonColor = false
		b.Font = Enum.Font.GothamBlack
		b.TextSize = 11
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Text = label
		b.Parent = btnBar

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = b

		if not accent then
			local st = Instance.new("UIStroke")
			st.Color = Theme.Stroke
			st.Transparency = 0.3
			st.Parent = b
		end

		b.MouseButton1Click:Connect(onClick)
	end

	makeActionBtn(1, "EXECUTE", Theme.AccentPink, function()
		local source = codeBox.Text
		if source == "" then
			notify("Executor", "Editor is empty.", Theme.Warn)
			return
		end
		if type(loadstring) ~= "function" then
			notify("Executor", "loadstring is unavailable here.", Theme.Danger)
			return
		end
		local fn, compileErr = loadstring(source)
		if not fn then
			notify("Compile Error", tostring(compileErr), Theme.Danger, 3.5)
			return
		end
		task.spawn(function()
			local runOk, runErr = pcall(fn)
			if not runOk then
				notify("Runtime Error", tostring(runErr), Theme.Danger, 3.5)
			end
		end)
		notify("Executor", "Script executed.", Theme.Success)
	end)

	makeActionBtn(2, "CLEAR", nil, function()
		codeBox.Text = ""
		notify("Executor", "Editor cleared.", Theme.AccentPink, 1.5)
	end)

	makeActionBtn(3, "PASTE", nil, function()
		local clipOk, text = pcall(function()
			return getclipboard and getclipboard()
		end)
		if clipOk and type(text) == "string" and text ~= "" then
			codeBox.Text = text
			notify("Executor", "Pasted from clipboard.", Theme.Success)
		else
			notify("Executor", "Clipboard is empty or unsupported.", Theme.Warn)
		end
	end)

	makeActionBtn(4, "COPY", nil, function()
		local clipOk = pcall(function()
			if setclipboard then
				setclipboard(codeBox.Text)
			end
		end)
		if clipOk and setclipboard then
			notify("Copied", "Script copied to clipboard.", Theme.Success)
		else
			notify("Clipboard", "setclipboard unsupported here.", Theme.Warn)
		end
	end)

	makeActionBtn(5, "SAVE", Theme.Success, function()
		if codeBox.Text == "" then
			notify("Executor", "Nothing to save.", Theme.Warn)
			return
		end
		local saveOk = pcall(function()
			if makefolder and isfolder and not isfolder("Rubo") then
				makefolder("Rubo")
			end
			if writefile then
				writefile("Rubo/Saved_Script.lua", codeBox.Text)
			end
		end)
		if saveOk and writefile then
			notify("Saved", "Saved to Rubo/Saved_Script.lua", Theme.Success)
		else
			notify("Save Failed", "File API unsupported here.", Theme.Warn)
		end
	end)

	makeActionBtn(6, "LOAD", nil, function()
		local loadOk, content = pcall(function()
			if isfile and readfile and isfile("Rubo/Saved_Script.lua") then
				return readfile("Rubo/Saved_Script.lua")
			end
			return nil
		end)
		if loadOk and content then
			codeBox.Text = content
			notify("Loaded", "Loaded saved script.", Theme.Success)
		else
			notify("Executor", "No saved script found.", Theme.Warn)
		end
	end)
end

-- Movement / Fly Logic
local flyBV, flyBG
local function stopFly()
	if flyBV then flyBV:Destroy(); flyBV = nil end
	if flyBG then flyBG:Destroy(); flyBG = nil end
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = false
	end
end

local function startFly()
	stopFly()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum) then return end

	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	flyBV.Velocity = Vector3.zero
	flyBV.Parent = hrp

	flyBG = Instance.new("BodyGyro")
	flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	flyBG.P = 90000
	flyBG.CFrame = hrp.CFrame
	flyBG.Parent = hrp

	hum.PlatformStand = true
end

-- Build Player Tab
addSection(PlayerPage, 1, "MOVEMENT")
addToggle(PlayerPage, 2, "Fly", "WASD + Space / Ctrl", false, function(on)
	State.Fly = on
	if on then
		startFly()
		notify("Fly", "Enabled", Theme.Success)
	else
		stopFly()
		notify("Fly", "Disabled", Theme.AccentPink)
	end
end)

addSlider(PlayerPage, 3, "Fly Speed", 10, 250, 50, function(val)
	State.FlySpeed = val
end)

addToggle(PlayerPage, 4, "Speed", "Custom walk speed", false, function(on)
	State.CustomSpeed = on
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = on and State.WalkSpeed or 16
	end
end)

addSlider(PlayerPage, 5, "Walk Speed", 16, 200, 50, function(val)
	State.WalkSpeed = val
	if State.CustomSpeed then
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = val end
	end
end)

addToggle(PlayerPage, 6, "Jump Power", "Custom jump height", false, function(on)
	State.CustomJump = on
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = on and State.JumpPower or 50
	end
end)

addSlider(PlayerPage, 7, "Jump Height", 50, 300, 100, function(val)
	State.JumpPower = val
	if State.CustomJump then
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = val
		end
	end
end)

addToggle(PlayerPage, 8, "Noclip", "Walk through walls", false, function(on)
	State.Noclip = on
	notify("Noclip", on and "Enabled" or "Disabled", on and Theme.Success or Theme.AccentPink)
end)

addToggle(PlayerPage, 9, "Infinite Jump", "Jump again in mid-air", false, function(on)
	State.InfiniteJump = on
	notify("Infinite Jump", on and "Enabled" or "Disabled", on and Theme.Success or Theme.AccentPink)
end)

addSection(PlayerPage, 10, "WORLD & CAMERA")
addSlider(PlayerPage, 11, "Gravity", 0, 400, math.floor(workspace.Gravity), function(val)
	State.Gravity = val
	workspace.Gravity = val
end)

addSlider(PlayerPage, 12, "Field of View", 40, 120, math.floor(State.FOV), function(val)
	State.FOV = val
	if workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView = val
	end
end)

addSection(PlayerPage, 13, "CHARACTER")
addButton(PlayerPage, 14, "RESET CHARACTER", false, function()
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Health = 0
	end
end)

-- ESP Helpers
local hasDrawing = (type(Drawing) == "table" or type(Drawing) == "userdata") and type(Drawing.new) == "function"

local function clearESPForPlayer(plr)
	local pack = ESPObjects[plr]
	if pack then
		if pack.Billboard then pack.Billboard:Destroy() end
		if pack.Box then pack.Box:Destroy() end
		if pack.Tracer then
			pcall(function() pack.Tracer:Remove() end)
		end
		ESPObjects[plr] = nil
	end
end

local function clearAllESP()
	for plr in pairs(ESPObjects) do
		clearESPForPlayer(plr)
	end
end

local function createESPForPlayer(plr)
	if plr == LP or not State.ESP then return end
	clearESPForPlayer(plr)

	local char = plr.Character
	local head = char and char:FindFirstChild("Head")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not (head and hrp) then return end

	local bb = Instance.new("BillboardGui")
	bb.Name = "RuboESP"
	bb.Adornee = head
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.AlwaysOnTop = true
	bb.Size = UDim2.new(0, 200, 0, 40)
	bb.Enabled = State.ESPNames or State.ESPDistance
	bb.Parent = ScreenGui

	local nameLbl = Instance.new("TextLabel")
	nameLbl.BackgroundTransparency = 1
	nameLbl.Size = UDim2.new(1, 0, 0.5, 0)
	nameLbl.Font = Enum.Font.GothamBlack
	nameLbl.TextSize = 13
	nameLbl.TextStrokeTransparency = 0.4
	nameLbl.TextColor3 = Color3.fromRGB(255, 195, 40)
	nameLbl.Text = plr.DisplayName
	nameLbl.Visible = State.ESPNames
	nameLbl.Parent = bb

	local infoLbl = Instance.new("TextLabel")
	infoLbl.BackgroundTransparency = 1
	infoLbl.Position = UDim2.new(0, 0, 0.5, 0)
	infoLbl.Size = UDim2.new(1, 0, 0.5, 0)
	infoLbl.Font = Enum.Font.GothamBold
	infoLbl.TextSize = 11
	infoLbl.TextStrokeTransparency = 0.5
	infoLbl.TextColor3 = Color3.fromRGB(220, 220, 230)
	infoLbl.Text = ""
	infoLbl.Visible = State.ESPDistance
	infoLbl.Parent = bb

	local box = Instance.new("BoxHandleAdornment")
	box.Name = "RuboBox"
	box.Adornee = hrp
	box.Size = Vector3.new(4, 6, 2)
	box.Transparency = 0.6
	box.Color3 = Color3.fromRGB(255, 195, 40)
	box.ZIndex = 5
	box.AlwaysOnTop = true
	box.Visible = State.ESPBoxes
	box.Parent = ScreenGui

	local tracer = nil
	if hasDrawing then
		pcall(function()
			tracer = Drawing.new("Line")
			tracer.Color = Color3.fromRGB(255, 195, 40)
			tracer.Thickness = 1.5
			tracer.Transparency = 1
			tracer.Visible = false
		end)
	end

	ESPObjects[plr] = {
		Billboard = bb,
		NameLabel = nameLbl,
		InfoLabel = infoLbl,
		Box = box,
		Tracer = tracer,
	}
end

local function refreshAllESP()
	clearAllESP()
	if not State.ESP then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			createESPForPlayer(plr)
		end
	end
end

-- Build Visuals Tab
addSection(VisualsPage, 1, "PLAYER ESP")
addToggle(VisualsPage, 2, "ESP", "Highlight other players", false, function(on)
	State.ESP = on
	refreshAllESP()
	notify("ESP", on and "Enabled" or "Disabled", on and Theme.Success or Theme.AccentPink)
end)

addToggle(VisualsPage, 3, "Boxes", nil, true, function(on)
	State.ESPBoxes = on
	for _, pack in pairs(ESPObjects) do
		if pack.Box then pack.Box.Visible = on end
	end
end)

addToggle(VisualsPage, 4, "Names", nil, true, function(on)
	State.ESPNames = on
	for _, pack in pairs(ESPObjects) do
		if pack.NameLabel then pack.NameLabel.Visible = on end
	end
end)

addToggle(VisualsPage, 5, "Distance & Health", nil, true, function(on)
	State.ESPDistance = on
	for _, pack in pairs(ESPObjects) do
		if pack.InfoLabel then pack.InfoLabel.Visible = on end
	end
end)

addToggle(VisualsPage, 6, "Tracers", "Lines from the screen bottom", false, function(on)
	State.ESPTracers = on
	if not on then
		for _, pack in pairs(ESPObjects) do
			if pack.Tracer then
				pcall(function() pack.Tracer.Visible = false end)
			end
		end
	end
end)

addSection(VisualsPage, 7, "LIGHTING")
addToggle(VisualsPage, 8, "Fullbright", "Remove darkness and shadows", false, function(on)
	State.Fullbright = on
	if on then
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
		Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
		Lighting.Ambient = Color3.fromRGB(128, 128, 128)
	else
		Lighting.GlobalShadows = true
	end
end)

addToggle(VisualsPage, 9, "No Fog", nil, false, function(on)
	State.NoFog = on
	Lighting.FogEnd = on and 1000000 or 100000
end)

addSlider(VisualsPage, 10, "Time of Day", 0, 24, 14, function(val)
	Lighting.ClockTime = val
end)

-- Build Combat Tab
addSection(CombatPage, 1, "AIM ASSIST")
addToggle(CombatPage, 2, "Aimbot", "Hold right mouse button to aim", false, function(on)
	State.Aimbot = on
	notify("Aimbot", on and "Enabled" or "Disabled", on and Theme.Success or Theme.AccentPink)
end)

addSlider(CombatPage, 3, "Aim FOV", 30, 400, 120, function(val)
	State.AimFOV = val
end)

addSlider(CombatPage, 4, "Smoothness", 1, 30, 15, function(val)
	State.AimSmoothness = val
end)

addToggle(CombatPage, 5, "Team Check", "Ignore teammates", true, function(on)
	State.TeamCheck = on
end)

do
	local note = Instance.new("TextLabel")
	note.LayoutOrder = 6
	note.Size = UDim2.new(1, -6, 0, 0)
	note.AutomaticSize = Enum.AutomaticSize.Y
	note.BackgroundTransparency = 1
	note.TextWrapped = true
	note.Font = Enum.Font.GothamMedium
	note.TextSize = 12
	note.TextColor3 = Theme.TextMuted
	note.TextXAlignment = Enum.TextXAlignment.Left
	note.Text = "Aim assist needs a mouse with a right button, so it is meant for PC."
	note.Parent = CombatPage

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 4)
	pad.Parent = note
end

-- Build Utility Tab
addSection(UtilityPage, 1, "PERFORMANCE")
addToggle(UtilityPage, 2, "Anti-AFK", "Prevents the idle kick", false, function(on)
	State.AntiAFK = on
	notify("Anti-AFK", on and "Enabled" or "Disabled", on and Theme.Success or Theme.AccentPink)
end)

addButton(UtilityPage, 3, "FPS BOOST", true, function()
	Lighting.GlobalShadows = false
	for _, obj in ipairs(Lighting:GetChildren()) do
		if obj:IsA("PostEffect") then
			obj.Enabled = false
		end
	end
	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.CastShadow = false
		elseif desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Smoke") or desc:IsA("Fire") or desc:IsA("Sparkles") then
			desc.Enabled = false
		end
	end
	notify("FPS Boost", "Done. Graphics optimized. Rejoin to undo.", Theme.Success)
end)

addSection(UtilityPage, 4, "SERVER")
addButton(UtilityPage, 5, "REJOIN SERVER", false, function()
	notify("Rejoin", "Rejoining this server...", Theme.AccentPink)
	task.wait(0.5)
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

-- Build Settings Tab
addSection(SettingsPage, 1, "INTERFACE")
addToggle(SettingsPage, 2, "UI Sound Effects", "Play clicks and notification sounds", true, function(on)
	State.SoundEnabled = on
end)

addButton(SettingsPage, 3, "UNLOAD & DESTROY UI", false, function()
	stopFly()
	clearAllESP()
	for _, conn in ipairs(Connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	ScreenGui:Destroy()
end)

-- Aimbot Helper
local function getClosestTargetInFOV(cam)
	local mousePos = UserInputService:GetMouseLocation()
	local bestPart = nil
	local shortestDist = State.AimFOV

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			if State.TeamCheck and LP.Team ~= nil and plr.Team == LP.Team then
				continue
			end
			local char = plr.Character
			local head = char and char:FindFirstChild("Head")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if head and hum and hum.Health > 0 then
				local screenPos, onScreen = cam:WorldToViewportPoint(head.Position)
				if onScreen then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
					if dist < shortestDist then
						shortestDist = dist
						bestPart = head
					end
				end
			end
		end
	end
	return bestPart
end

-- Player & Runtime Loops
local function hookPlayer(plr)
	if plr == LP then return end
	table.insert(Connections, plr.CharacterAdded:Connect(function()
		task.wait(0.3)
		if State.ESP then
			createESPForPlayer(plr)
		end
	end))
end

for _, plr in ipairs(Players:GetPlayers()) do
	hookPlayer(plr)
end
table.insert(Connections, Players.PlayerAdded:Connect(hookPlayer))
table.insert(Connections, Players.PlayerRemoving:Connect(clearESPForPlayer))

table.insert(Connections, LP.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid")
	if State.CustomSpeed then hum.WalkSpeed = State.WalkSpeed end
	if State.CustomJump then
		hum.UseJumpPower = true
		hum.JumpPower = State.JumpPower
	end
	if State.Fly then
		task.wait(0.1)
		startFly()
	end
end))

table.insert(Connections, LP.Idled:Connect(function()
	if State.AntiAFK then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end))

table.insert(Connections, UserInputService.JumpRequest:Connect(function()
	if State.InfiniteJump then
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end))

table.insert(Connections, RunService.Stepped:Connect(function()
	if State.Noclip and LP.Character then
		for _, part in ipairs(LP.Character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end
end))

table.insert(Connections, RunService.RenderStepped:Connect(function()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	if not cam then return end

	-- Fly movement
	if State.Fly and flyBV and flyBG and hrp then
		local moveDir = Vector3.zero
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.yAxis end

		if moveDir.Magnitude > 0 then
			moveDir = moveDir.Unit * State.FlySpeed
		end
		flyBV.Velocity = moveDir
		flyBG.CFrame = cam.CFrame
	end

	-- Aimbot (hold Right Mouse Button)
	if State.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local targetHead = getClosestTargetInFOV(cam)
		if targetHead then
			local goalCF = CFrame.new(cam.CFrame.Position, targetHead.Position)
			local alpha = math.clamp(1 / math.max(1, State.AimSmoothness * 0.35), 0.05, 1)
			cam.CFrame = cam.CFrame:Lerp(goalCF, alpha)
		end
	end

	-- Update ESP distance/health & tracers
	if State.ESP then
		local viewport = cam.ViewportSize
		local bottomCenter = Vector2.new(viewport.X * 0.5, viewport.Y)

		for plr, pack in pairs(ESPObjects) do
			local targetChar = plr.Character
			local targetHRP = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
			local targetHum = targetChar and targetChar:FindFirstChildOfClass("Humanoid")

			if targetHRP and targetHum and targetHum.Health > 0 then
				if State.ESPDistance and hrp and pack.InfoLabel then
					local dist = math.floor((targetHRP.Position - hrp.Position).Magnitude)
					local hp = math.floor(targetHum.Health)
					pack.InfoLabel.Text = string.format("[%d HP] • %dm", hp, dist)
				end

				if pack.Tracer then
					if State.ESPTracers then
						local screenPos, onScreen = cam:WorldToViewportPoint(targetHRP.Position)
						pcall(function()
							pack.Tracer.Visible = onScreen
							if onScreen then
								pack.Tracer.From = bottomCenter
								pack.Tracer.To = Vector2.new(screenPos.X, screenPos.Y)
							end
						end)
					else
						pcall(function() pack.Tracer.Visible = false end)
					end
				end
			else
				if pack.Tracer then
					pcall(function() pack.Tracer.Visible = false end)
				end
			end
		end
	end
end))

-- Window Controls & Hotkey
CloseBtn.MouseButton1Click:Connect(function()
	stopFly()
	clearAllESP()
	for _, conn in ipairs(Connections) do
		if conn.Connected then
			conn:Disconnect()
		end
	end
	ScreenGui:Destroy()
end)

MinBtn.MouseButton1Click:Connect(function()
	State.Minimized = not State.Minimized
	TweenService:Create(Hub, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Size = State.Minimized and UDim2.new(0, 600, 0, 54) or UDim2.new(0, 600, 0, 400)
	}):Play()
	Sidebar.Visible = not State.Minimized
	PagesHolder.Visible = not State.Minimized
	ContentArea.Position = State.Minimized and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 150, 0, 0)
	ContentArea.Size = State.Minimized and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -150, 1, 0)
end)

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == State.MenuKey then
		State.MenuOpen = not State.MenuOpen
		Hub.Visible = State.MenuOpen
	end
end))

-- Initialize default tab
selectTab(ExecTab)
notify("Rubo Pro", "Loaded cleanly. Press RightShift to toggle.", Theme.Success, 3)
