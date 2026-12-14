--[[
	YADSAN SCRIPTZ  -  menu based on the Rubo V1 look
	Place as a LocalScript in StarterPlayer > StarterPlayerScripts (or StarterGui).
	Toggle the menu with RightShift, or tap the round "Y" button (mobile).
	Tabs: Player, Utility, Players, Stats, Settings.
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Workspace        = game:GetService("Workspace")
local Stats            = game:GetService("Stats")
local VirtualUser      = game:GetService("VirtualUser")
local TeleportService  = game:GetService("TeleportService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("YadsanScriptZ") then
	playerGui.YadsanScriptZ:Destroy()
end

----------------------------------------------------------------------
-- Theme
----------------------------------------------------------------------
local C = {
	bg      = Color3.fromRGB(11, 11, 16),
	panel   = Color3.fromRGB(18, 18, 26),
	card    = Color3.fromRGB(28, 28, 40),
	stroke  = Color3.fromRGB(52, 52, 68),
	text    = Color3.fromRGB(245, 245, 250),
	dim     = Color3.fromRGB(145, 145, 165),
	good    = Color3.fromRGB(50, 220, 120),
	bad     = Color3.fromRGB(255, 70, 80),
	off     = Color3.fromRGB(42, 42, 58),
}

local themes = {
	{ name = "Yadsan Pink", a = Color3.fromRGB(255, 55, 150), b = Color3.fromRGB(140, 80, 255) },
	{ name = "Neon Blue",   a = Color3.fromRGB(0, 190, 255),  b = Color3.fromRGB(90, 110, 255) },
	{ name = "Toxic Green", a = Color3.fromRGB(60, 255, 150), b = Color3.fromRGB(0, 190, 210) },
	{ name = "Solar Gold",  a = Color3.fromRGB(255, 195, 40), b = Color3.fromRGB(255, 90, 60) },
}
local theme = themes[1]
local accentHooks = {}      -- functions re-run when the theme changes

local function onAccent(fn)
	table.insert(accentHooks, fn)
	fn(theme)
end

local function setTheme(t)
	theme = t
	for _, fn in ipairs(accentHooks) do fn(t) end
end

----------------------------------------------------------------------
-- State / cleanup
----------------------------------------------------------------------
local settings = {
	notifications = true,
	sounds        = true,
	volume        = 0.5,
	scale         = 1,
	miniHud       = true,
}
local conns = {}
local function track(c) table.insert(conns, c); return c end

----------------------------------------------------------------------
-- UI helpers
----------------------------------------------------------------------
local function new(class, props, children)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	for _, c in ipairs(children or {}) do c.Parent = o end
	return o
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function pad(p)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p),
		PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p),
	})
end
local function stroke(color, th, tr)
	return new("UIStroke", { Color = color, Thickness = th or 1, Transparency = tr or 0 })
end
local function gradient(parent, rot)
	local g = new("UIGradient", { Rotation = rot or 0, Parent = parent })
	onAccent(function(t) g.Color = ColorSequence.new(t.a, t.b) end)
	return g
end
local function tween(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end
local function label(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.GothamMedium
	props.TextColor3 = props.TextColor3 or C.text
	props.TextSize = props.TextSize or 14
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return new("TextLabel", props)
end

local function click(sound)
	if not settings.sounds then return end
	local s = new("Sound", { SoundId = "rbxassetid://6895079853", Volume = settings.volume, Parent = Workspace })
	s:Play()
	game:GetService("Debris"):AddItem(s, 2)
end

----------------------------------------------------------------------
-- ScreenGui, toasts
----------------------------------------------------------------------
local gui = new("ScreenGui", {
	Name = "YadsanScriptZ", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playerGui,
})

local toasts = new("Frame", {
	Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
	Size = UDim2.new(0, 290, 1, -28), BackgroundTransparency = 1, ZIndex = 50, Parent = gui,
}, {
	new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right }),
})

local function toast(title, msg, kind)
	if not settings.notifications then return end
	local col = (kind == "bad" and C.bad) or (kind == "good" and C.good) or theme.a
	local f = new("Frame", {
		Size = UDim2.new(0, 290, 0, 58), BackgroundColor3 = C.panel, BackgroundTransparency = 1, Parent = toasts,
	}, { corner(10), stroke(C.stroke, 1) })
	local bar = new("Frame", { Size = UDim2.new(0, 4, 1, -16), Position = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = col, BorderSizePixel = 0, Parent = f }, { corner(2) })
	local t1 = label({ Text = title, Font = Enum.Font.GothamBold, TextSize = 14, TextTransparency = 1,
		Position = UDim2.new(0, 22, 0, 8), Size = UDim2.new(1, -30, 0, 18), Parent = f })
	local t2 = label({ Text = msg, TextSize = 12, TextColor3 = C.dim, TextTransparency = 1, TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Position = UDim2.new(0, 22, 0, 27), Size = UDim2.new(1, -30, 0, 26), Parent = f })
	tween(f, 0.3, { BackgroundTransparency = 0.05 })
	tween(t1, 0.3, { TextTransparency = 0 })
	tween(t2, 0.3, { TextTransparency = 0 })
	task.delay(3, function()
		if not f.Parent then return end
		tween(f, 0.3, { BackgroundTransparency = 1 })
		tween(t1, 0.3, { TextTransparency = 1 })
		tween(t2, 0.3, { TextTransparency = 1 })
		tween(bar, 0.3, { BackgroundTransparency = 1 })
		task.wait(0.35)
		f:Destroy()
	end)
end

----------------------------------------------------------------------
-- Main hub window
----------------------------------------------------------------------
local hub = new("Frame", {
	Name = "Hub", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
	Size = UDim2.new(0, 600, 0, 400), BackgroundTransparency = 1, Visible = false, Parent = gui,
}, { new("UIScale", { Name = "Scale" }) })

new("ImageLabel", {
	Name = "Shadow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 6),
	Size = UDim2.new(1, 70, 1, 70), BackgroundTransparency = 1, Image = "rbxassetid://6014261993",
	ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.35, ScaleType = Enum.ScaleType.Slice,
	SliceCenter = Rect.new(49, 49, 450, 450), ZIndex = 0, Parent = hub,
})

local main = new("Frame", {
	Name = "Main", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1),
	BorderSizePixel = 0, ClipsDescendants = true, Parent = hub,
}, {
	corner(16),
	new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(16, 13, 26), Color3.fromRGB(8, 8, 12)) }),
})
local mainStroke = stroke(Color3.new(1, 1, 1), 1.6, 0.05)
mainStroke.Parent = main
gradient(mainStroke, 0)

-- Header (drag handle)
local header = new("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = main })
local logo = label({ Text = "YADSAN", Font = Enum.Font.GothamBlack, TextSize = 22,
	Position = UDim2.new(0, 18, 0, 0), Size = UDim2.new(0, 110, 1, 0), TextColor3 = Color3.new(1, 1, 1), Parent = header })
gradient(logo, 0)
-- glitch effect: two offset colour copies flicker behind the logo now and then
local ghostR = label({ Text = "YADSAN", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.fromRGB(255, 40, 80),
	TextTransparency = 1, Position = logo.Position, Size = logo.Size, ZIndex = 0, Parent = header })
local ghostB = label({ Text = "YADSAN", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.fromRGB(0, 220, 255),
	TextTransparency = 1, Position = logo.Position, Size = logo.Size, ZIndex = 0, Parent = header })
task.spawn(function()
	while gui.Parent do
		task.wait(math.random(15, 40) / 10)
		if not gui.Parent then break end
		for _ = 1, math.random(3, 6) do
			local dx = math.random(-4, 4)
			ghostR.Position = logo.Position + UDim2.new(0, dx, 0, math.random(-1, 1))
			ghostB.Position = logo.Position + UDim2.new(0, -dx, 0, math.random(-1, 1))
			ghostR.TextTransparency, ghostB.TextTransparency = 0.35, 0.35
			logo.Position = UDim2.new(0, 18 + math.random(-2, 2), 0, 0)
			task.wait(0.05)
		end
		logo.Position = UDim2.new(0, 18, 0, 0)
		ghostR.TextTransparency, ghostB.TextTransparency = 1, 1
	end
end)
label({ Text = "SCRIPTZ", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.dim,
	Position = UDim2.new(0, 108, 0, 4), Size = UDim2.new(0, 90, 1, 0), Parent = header })

local closeBtn = new("TextButton", {
	Text = "X", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.text, AutoButtonColor = false,
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 28, 0, 28),
	BackgroundColor3 = C.card, Parent = header,
}, { corner(8) })
track(closeBtn.MouseEnter:Connect(function() tween(closeBtn, 0.15, { BackgroundColor3 = C.bad }) end))
track(closeBtn.MouseLeave:Connect(function() tween(closeBtn, 0.15, { BackgroundColor3 = C.card }) end))

new("Frame", { Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.stroke, BorderSizePixel = 0, Parent = header })

-- Dragging
do
	local dragging, dragStart, startPos
	track(header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, i.Position, hub.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			hub.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- Sidebar + content
local sidebar = new("Frame", { Name = "Sidebar", Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(0, 140, 1, -48),
	BackgroundColor3 = C.bg, BackgroundTransparency = 0.4, BorderSizePixel = 0, Parent = main },
	{ pad(8), new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

local content = new("Frame", { Name = "Content", Position = UDim2.new(0, 140, 0, 48), Size = UDim2.new(1, -140, 1, -48),
	BackgroundTransparency = 1, Parent = main })

local pages, tabButtons, currentTab = {}, {}, nil

local function selectTab(name)
	currentTab = name
	for n, pg in pairs(pages) do pg.Visible = (n == name) end
	for n, b in pairs(tabButtons) do
		local on = (n == name)
		tween(b, 0.2, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and Color3.new(1, 1, 1) or C.dim })
	end
end

local function addTab(name, order)
	local b = new("TextButton", {
		Text = name, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.dim, AutoButtonColor = false,
		Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
		LayoutOrder = order, Parent = sidebar,
	}, { corner(8) })
	gradient(b, 0)
	local pg = new("ScrollingFrame", {
		Name = name, Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false, Parent = content,
	}, { pad(12), new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	onAccent(function(t) pg.ScrollBarImageColor3 = t.a end)
	tabButtons[name], pages[name] = b, pg
	track(b.MouseButton1Click:Connect(function() click(); selectTab(name) end))
	return pg
end

local order = 0
local function nextOrder() order += 1; return order end

local function section(pg, text)
	label({ Text = string.upper(text), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.dim,
		Size = UDim2.new(1, 0, 0, 18), LayoutOrder = nextOrder(), Parent = pg })
end

local function row(pg, h)
	return new("Frame", { Size = UDim2.new(1, -4, 0, h or 40), BackgroundColor3 = C.card,
		LayoutOrder = nextOrder(), Parent = pg }, { corner(10), stroke(C.stroke, 1, 0.4) })
end

local function addToggle(pg, text, desc, default, cb)
	local r = row(pg, desc and 50 or 40)
	label({ Text = text, Font = Enum.Font.GothamBold, Position = UDim2.new(0, 12, 0, desc and 7 or 0),
		Size = UDim2.new(1, -70, 0, desc and 18 or 40), Parent = r })
	if desc then
		label({ Text = desc, TextSize = 11, TextColor3 = C.dim, Position = UDim2.new(0, 12, 0, 26),
			Size = UDim2.new(1, -70, 0, 16), Parent = r })
	end
	local track_ = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.new(0, 40, 0, 22), BackgroundColor3 = C.off,
		Parent = r }, { corner(11) })
	local knob = new("Frame", { Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 3, 0.5, -8),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = track_ }, { corner(8) })
	local state = default
	local function render(animate)
		local col = state and theme.a or C.off
		local pos = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		if animate then
			tween(track_, 0.2, { BackgroundColor3 = col }); tween(knob, 0.2, { Position = pos })
		else
			track_.BackgroundColor3 = col; knob.Position = pos
		end
	end
	onAccent(function() render(false) end)
	track(track_.MouseButton1Click:Connect(function()
		state = not state; click(); render(true); cb(state)
	end))
	if default then cb(true) end
	return function(v) state = v; render(true) end
end

local function addSlider(pg, text, min, max, default, step, cb)
	local r = row(pg, 52)
	label({ Text = text, Font = Enum.Font.GothamBold, Position = UDim2.new(0, 12, 0, 6),
		Size = UDim2.new(0.6, 0, 0, 18), Parent = r })
	local val = label({ Text = tostring(default), Font = Enum.Font.GothamBold, TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.new(0.5, -12, 0, 18), Parent = r })
	local bar = new("Frame", { Position = UDim2.new(0, 12, 1, -16), Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = C.off, Parent = r }, { corner(3) })
	local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), Parent = bar }, { corner(3) })
	gradient(fill, 0)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 14, 0, 14),
		BackgroundColor3 = Color3.new(1, 1, 1), Parent = bar }, { corner(7) })

	local function set(v, fire)
		v = math.clamp(math.round(v / step) * step, min, max)
		local a = (v - min) / (max - min)
		fill.Size = UDim2.new(a, 0, 1, 0)
		knob.Position = UDim2.new(a, 0, 0.5, 0)
		val.Text = tostring(v)
		if fire then cb(v) end
	end
	set(default, false)

	local dragging = false
	local function fromInput(i)
		local a = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		set(min + (max - min) * a, true)
	end
	track(bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true; fromInput(i)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			fromInput(i)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	return set
end

local function addButton(pg, text, cb, danger)
	local b = new("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false, Size = UDim2.new(1, -4, 0, 38), BackgroundColor3 = danger and C.bad or Color3.new(1, 1, 1),
		LayoutOrder = nextOrder(), Parent = pg }, { corner(10) })
	if not danger then gradient(b, 0) end
	track(b.MouseButton1Click:Connect(function() click(); cb() end))
	return b
end

local function addCopyBox(pg, title, value)
	local r = row(pg, 50)
	label({ Text = title, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.dim,
		Position = UDim2.new(0, 12, 0, 5), Size = UDim2.new(1, -24, 0, 16), Parent = r })
	new("TextBox", { Text = tostring(value), ClearTextOnFocus = false, TextEditable = false, Font = Enum.Font.Code,
		TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 23), Size = UDim2.new(1, -24, 0, 20), Parent = r })
end

local function addPicker(pg, text, options, default, cb)
	local r = row(pg, 40)
	label({ Text = text, Font = Enum.Font.GothamBold, Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0.5, 0, 1, 0), Parent = r })
	local b = new("TextButton", { Text = options[default].name, Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(0, 130, 0, 26), BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = r }, { corner(8) })
	gradient(b, 0)
	local idx = default
	track(b.MouseButton1Click:Connect(function()
		click(); idx = idx % #options + 1; b.Text = options[idx].name; cb(options[idx])
	end))
end

----------------------------------------------------------------------
-- Character helpers
----------------------------------------------------------------------
local desired = {}      -- values the user changed; re-applied on respawn

local function humanoid()
	local ch = player.Character
	return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function applyCharacter()
	local h = humanoid()
	if not h then return end
	if desired.speed then h.WalkSpeed = desired.speed end
	if desired.jump then h.UseJumpPower = false; h.JumpHeight = desired.jump end
end
track(player.CharacterAdded:Connect(function() task.wait(0.2); applyCharacter() end))

----------------------------------------------------------------------
-- TAB: Player
----------------------------------------------------------------------
local DISCORD_LINK = "discord.gg/your-invite-here"   -- put your own invite here

local pNotes = addTab("Notes", 0)
do
	local card = new("Frame", { Size = UDim2.new(1, -4, 0, 78), BackgroundColor3 = C.card,
		LayoutOrder = nextOrder(), Parent = pNotes }, { corner(12) })
	local cs = stroke(Color3.new(1, 1, 1), 1.4, 0.1); cs.Parent = card; gradient(cs, 0)
	local t = label({ Text = "YADSAN SCRIPTZ", Font = Enum.Font.GothamBlack, TextSize = 18,
		TextColor3 = Color3.new(1, 1, 1), Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(0.6, 0, 0, 24), Parent = card })
	gradient(t, 0)
	new("TextBox", { Text = DISCORD_LINK, ClearTextOnFocus = false, TextEditable = false, Font = Enum.Font.GothamBold,
		TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 34), Size = UDim2.new(0.6, 0, 0, 18), Parent = card })
	label({ Text = "Select the link to copy the invite", TextSize = 11, TextColor3 = C.dim,
		Position = UDim2.new(0, 14, 0, 54), Size = UDim2.new(0.6, 0, 0, 16), Parent = card })
	local join = new("TextButton", { Text = "JOIN DISCORD", Font = Enum.Font.GothamBold, TextSize = 12,
		TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.new(0, 120, 0, 34), BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = card }, { corner(8) })
	gradient(join, 0)
	track(join.MouseButton1Click:Connect(function()
		click()
		if setclipboard then pcall(setclipboard, DISCORD_LINK); toast("Discord", "Invite copied.", "good")
		else toast("Discord", "Select the link text to copy it.") end
	end))
end
section(pNotes, "Script notes (a notepad, it does not run code)")
local noteBox = new("TextBox", { Text = "-- Yadsan ScriptZ notes\n-- Write ideas, snippets or reminders here", MultiLine = true,
	ClearTextOnFocus = false, TextWrapped = true, Font = Enum.Font.Code, TextSize = 13, TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	BackgroundColor3 = Color3.fromRGB(6, 6, 10), Size = UDim2.new(1, -4, 0, 150),
	LayoutOrder = nextOrder(), Parent = pNotes }, { corner(10), stroke(C.stroke, 1, 0.4), pad(10) })
local savedNote
local btnRow = new("Frame", { Size = UDim2.new(1, -4, 0, 36), BackgroundTransparency = 1,
	LayoutOrder = nextOrder(), Parent = pNotes },
	{ new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }) })
local function smallBtn(text, w, accent, cb)
	local b = new("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false, Size = UDim2.new(w, -5, 1, 0), BackgroundColor3 = accent and Color3.new(1, 1, 1) or C.card,
		Parent = btnRow }, { corner(8) })
	if accent then gradient(b, 0) end
	track(b.MouseButton1Click:Connect(function() click(); cb() end))
end
smallBtn("CLEAR", 0.25, false, function() noteBox.Text = ""; toast("Notes", "Cleared.") end)
smallBtn("COPY", 0.25, false, function()
	if setclipboard then pcall(setclipboard, noteBox.Text); toast("Notes", "Copied.", "good")
	else noteBox:CaptureFocus(); toast("Notes", "Select the text and copy it manually.") end
end)
smallBtn("SAVE", 0.25, true, function() savedNote = noteBox.Text; toast("Notes", "Saved for this session.", "good") end)
smallBtn("LOAD", 0.25, false, function()
	if savedNote then noteBox.Text = savedNote; toast("Notes", "Loaded.") else toast("Notes", "Nothing saved yet.", "bad") end
end)

local pPlayer = addTab("Player", 1)
section(pPlayer, "Movement")
addSlider(pPlayer, "Walk Speed", 8, 100, 16, 1, function(v) desired.speed = v; applyCharacter() end)
addSlider(pPlayer, "Jump Height", 1, 50, 7, 1, function(v) desired.jump = v; applyCharacter() end)
addSlider(pPlayer, "Gravity", 20, 300, math.floor(Workspace.Gravity + 0.5), 1, function(v) Workspace.Gravity = v end)
section(pPlayer, "Camera")
addSlider(pPlayer, "Field of View", 40, 120, 70, 1, function(v)
	local cam = Workspace.CurrentCamera
	if cam then cam.FieldOfView = v end
end)
section(pPlayer, "Character")
addButton(pPlayer, "RESET CHARACTER", function()
	local h = humanoid()
	if h then h.Health = 0 end
	toast("Character", "Character reset.", "good")
end)

----------------------------------------------------------------------
-- TAB: Utility
----------------------------------------------------------------------
local pUtil = addTab("Utility", 2)
section(pUtil, "Session")
local idleConn
addToggle(pUtil, "Anti-AFK", "Prevents the idle kick", false, function(on)
	if on then
		idleConn = player.Idled:Connect(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
		toast("Anti-AFK", "Enabled.", "good")
	elseif idleConn then
		idleConn:Disconnect(); idleConn = nil
		toast("Anti-AFK", "Disabled.")
	end
end)
addButton(pUtil, "REJOIN SERVER", function()
	toast("Rejoin", "Rejoining this server...")
	task.wait(0.5)
	if #Players:GetPlayers() <= 1 then
		TeleportService:Teleport(game.PlaceId, player)
	else
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
	end
end)
section(pUtil, "Server info (select text to copy)")
addCopyBox(pUtil, "PLACE ID", game.PlaceId)
addCopyBox(pUtil, "JOB ID", game.JobId ~= "" and game.JobId or "(Studio)")

----------------------------------------------------------------------
-- TAB: Players
----------------------------------------------------------------------
local pPlayers = addTab("Players", 3)
section(pPlayers, "In this server")
local listHolder = new("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = pPlayers },
	{ new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.Name }) })

local function refreshPlayers()
	for _, c in ipairs(listHolder:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local f = new("Frame", { Name = p.Name:lower(), Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.card,
			Parent = listHolder }, { corner(8), stroke(C.stroke, 1, 0.4) })
		label({ Text = p.DisplayName, Font = Enum.Font.GothamBold, Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(0.5, 0, 1, 0), Parent = f })
		label({ Text = "@" .. p.Name .. (p == player and "  (you)" or ""), TextSize = 12, TextColor3 = C.dim,
			TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(0.4, 0, 0, 0),
			Size = UDim2.new(0.6, -12, 1, 0), Parent = f })
	end
end
track(Players.PlayerAdded:Connect(refreshPlayers))
track(Players.PlayerRemoving:Connect(function() task.defer(refreshPlayers) end))
refreshPlayers()

----------------------------------------------------------------------
-- TAB: Stats
----------------------------------------------------------------------
local pStats = addTab("Stats", 4)
section(pStats, "Live")
local fpsVal, pingVal, hpVal, timeVal
local function statCard(title)
	local r = row(pStats, 44)
	label({ Text = title, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.dim,
		Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0.5, 0, 1, 0), Parent = r })
	return label({ Text = "-", Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(0.4, 0, 0, 0), Size = UDim2.new(0.6, -12, 1, 0), Parent = r })
end
fpsVal, pingVal, hpVal, timeVal = statCard("FPS"), statCard("PING"), statCard("HEALTH"), statCard("SESSION")

-- Mini HUD
local hud = new("Frame", { Name = "StatsCard", Position = UDim2.new(0, 16, 0, 16), Size = UDim2.new(0, 280, 0, 176),
	BackgroundColor3 = Color3.fromRGB(12, 10, 20), BackgroundTransparency = 0.05, Parent = gui }, { corner(14) })
local hudStroke = stroke(Color3.new(1, 1, 1), 1.4, 0.05); hudStroke.Parent = hud; gradient(hudStroke, 0)

local hudTitle = label({ Text = "YADSAN STATS", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1),
	Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(0.6, 0, 0, 18), Parent = hud })
gradient(hudTitle, 0)
local dot = new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 13), Size = UDim2.new(0, 8, 0, 8),
	BackgroundColor3 = C.good, Parent = hud }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })

local avatar = new("ImageLabel", { Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(0, 46, 0, 46),
	BackgroundColor3 = C.card, Image = "", Parent = hud }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
local avStroke = stroke(Color3.new(1, 1, 1), 2, 0); avStroke.Parent = avatar; gradient(avStroke, 45)
task.spawn(function()
	local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId,
		Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok and avatar.Parent then avatar.Image = img end
end)
label({ Text = player.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15,
	Position = UDim2.new(0, 68, 0, 34), Size = UDim2.new(1, -80, 0, 20), Parent = hud })
label({ Text = "@" .. player.Name, TextSize = 12, TextColor3 = C.dim,
	Position = UDim2.new(0, 68, 0, 54), Size = UDim2.new(1, -80, 0, 16), Parent = hud })

label({ Text = "HEALTH", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim,
	Position = UDim2.new(0, 14, 0, 84), Size = UDim2.new(0.4, 0, 0, 14), Parent = hud })
local hudHpText = label({ Text = "100 / 100", Font = Enum.Font.GothamBold, TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(0.4, 0, 0, 84),
	Size = UDim2.new(0.6, -14, 0, 14), Parent = hud })
local hpBack = new("Frame", { Position = UDim2.new(0, 14, 0, 101), Size = UDim2.new(1, -28, 0, 8),
	BackgroundColor3 = C.off, Parent = hud }, { corner(4) })
local hpFill = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.good, BorderSizePixel = 0,
	Parent = hpBack }, { corner(4) })

local hudBoxes = {}
for i, name in ipairs({ "FPS", "PING", "SPEED", "PLAYERS" }) do
	local b = new("Frame", { Position = UDim2.new(0, 14 + (i - 1) * 64, 0, 120), Size = UDim2.new(0, 58, 0, 38),
		BackgroundColor3 = C.card, Parent = hud }, { corner(8) })
	hudBoxes[name] = label({ Text = "--", Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0, 0, 0, 3), Size = UDim2.new(1, 0, 0, 20), Parent = b })
	label({ Text = name, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0, 0, 0, 22), Size = UDim2.new(1, 0, 0, 12), Parent = b })
end
local hudClock = label({ Text = "00:00", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim,
	TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.new(0.5, -14, 0, 12), Parent = hud })
local hudPos = label({ Text = "", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.dim,
	Position = UDim2.new(0, 14, 1, -16), Size = UDim2.new(0.5, 0, 0, 12), Parent = hud })
hud.Size = UDim2.new(0, 280, 0, 190)

local frames, acc, fps, startT = 0, 0, 60, os.clock()
track(RunService.RenderStepped:Connect(function(dt)
	frames += 1; acc += dt
	if acc >= 0.5 then
		fps = math.floor(frames / acc + 0.5); frames, acc = 0, 0
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
		local h = humanoid()
		local hp = h and string.format("%d / %d", h.Health, h.MaxHealth) or "-"
		local t = os.clock() - startT
		fpsVal.Text, pingVal.Text, hpVal.Text = tostring(fps), ping .. " ms", hp
		timeVal.Text = string.format("%02d:%02d", t // 60, t % 60)
		hudBoxes.FPS.Text = tostring(fps)
		hudBoxes.PING.Text = tostring(ping)
		hudBoxes.PLAYERS.Text = tostring(#Players:GetPlayers())
		hudBoxes.SPEED.Text = h and tostring(math.floor(h.WalkSpeed + 0.5)) or "--"
		hudClock.Text = timeVal.Text
		if h then
			hudHpText.Text = hp
			tween(hpFill, 0.3, { Size = UDim2.new(math.clamp(h.Health / math.max(h.MaxHealth, 1), 0, 1), 0, 1, 0) })
		end
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local p = root.Position
			hudPos.Text = string.format("X%d Y%d Z%d", p.X, p.Y, p.Z)
		end
	end
end))

----------------------------------------------------------------------
-- TAB: Settings
----------------------------------------------------------------------
local pSet = addTab("Settings", 5)
section(pSet, "Interface")
addPicker(pSet, "Accent Theme", themes, 1, function(t) setTheme(t); toast("Theme", t.name, nil) end)
addSlider(pSet, "Menu Scale", 70, 130, 100, 5, function(v)
	settings.scale = v / 100
	hub.Scale.Scale = settings.scale
end)
addToggle(pSet, "Mini Stats HUD", "FPS and ping in the corner", true, function(on)
	settings.miniHud = on; hud.Visible = on
end)
section(pSet, "Feedback")
addToggle(pSet, "Notifications", "Show toast messages", true, function(on) settings.notifications = on end)
addToggle(pSet, "Sound Effects", "Clicks and toggles", true, function(on) settings.sounds = on end)
addSlider(pSet, "Volume", 0, 100, 50, 5, function(v) settings.volume = v / 100 end)
section(pSet, "About")
addCopyBox(pSet, "YADSAN SCRIPTZ", "Menu key: RightShift")
addButton(pSet, "UNLOAD YADSAN SCRIPTZ", function()
	for _, c in ipairs(conns) do c:Disconnect() end
	if idleConn then idleConn:Disconnect() end
	gui:Destroy()
end, true)

----------------------------------------------------------------------
-- Open / close, launcher button, hotkey
----------------------------------------------------------------------
local isOpen = false
local function setOpen(v)
	isOpen = v
	local sc = hub.Scale
	if v then
		hub.Visible = true; sc.Scale = settings.scale * 0.9
		tween(sc, 0.25, { Scale = settings.scale })
	else
		tween(sc, 0.2, { Scale = settings.scale * 0.9 })
		task.delay(0.2, function() if not isOpen then hub.Visible = false end end)
	end
end

track(closeBtn.MouseButton1Click:Connect(function() click(); setOpen(false) end))
track(UserInputService.InputBegan:Connect(function(i, processed)
	if not processed and i.KeyCode == Enum.KeyCode.RightShift then setOpen(not isOpen) end
end))

local launcher = new("TextButton", { Text = "Y", Font = Enum.Font.GothamBlack, TextSize = 22,
	TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 14, 1, -14), Size = UDim2.new(0, 46, 0, 46), BackgroundColor3 = Color3.new(1, 1, 1),
	Parent = gui }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
gradient(launcher, 45)
track(launcher.MouseButton1Click:Connect(function() click(); setOpen(not isOpen) end))

selectTab("Notes")

----------------------------------------------------------------------
-- Intro splash (tap to skip)
----------------------------------------------------------------------
local function playIntro(done)
	local intro = new("Frame", { Name = "Intro", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
		ZIndex = 100, Parent = gui })
	local bg = new("Frame", { Position = UDim2.new(0, 0, 0.1, 0), Size = UDim2.new(1, 0, 0.8, 0),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 100, Parent = intro },
		{ new("UIGradient", { Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 8, 20)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8, 6, 12)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 14, 54)) }) }) })
	for _, y in ipairs({ 0.32, 0.68 }) do
		local ln = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, y, 0),
			Size = UDim2.new(0.2, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			ZIndex = 101, Parent = intro })
		gradient(ln, 0)
	end
	local txt = new("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0.8, 0, 0.4, 0), BackgroundTransparency = 1, RichText = true, TextWrapped = true,
		Font = Enum.Font.GothamBold, TextSize = 38, TextColor3 = Color3.fromRGB(235, 235, 240),
		TextTransparency = 1, ZIndex = 102, Text = "", Parent = intro })
	label({ Text = "TAP TO SKIP", TextSize = 11, TextColor3 = C.dim, TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -12), Size = UDim2.new(0, 120, 0, 16),
		ZIndex = 102, Parent = intro })

	local skipped = false
	local skip = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 110, Parent = intro })
	track(skip.MouseButton1Click:Connect(function() skipped = true end))

	local lines = {
		'I\'M NOT A <font color="#E3173E"><b>GLITCH</b></font>\nIN YOUR <font color="#8C50FF"><b>SYSTEM</b></font>.',
		'I\'M THE REASON\nYOUR <font color="#8C50FF"><b>SYSTEM</b></font>\n<font color="#E3173E"><b>REMEMBERS</b></font> ME.',
		'<font color="#FF3796"><b>Y  A  D  S  A  N</b></font>\n<font size="14" color="#91919F">YADSAN SCRIPTZ  ·  MENU</font>',
	}
	for _, l in ipairs(lines) do
		if skipped then break end
		txt.Text = l
		tween(txt, 0.5, { TextTransparency = 0 })
		for _ = 1, 20 do if skipped then break end task.wait(0.1) end
		tween(txt, 0.4, { TextTransparency = 1 })
		task.wait(0.4)
	end
	intro:Destroy()
	done()
end

task.spawn(function()
	playIntro(function()
		setOpen(true)
		toast("Welcome to Yadsan ScriptZ", "Press RightShift to open or close the menu.", "good")
	end)
end)
