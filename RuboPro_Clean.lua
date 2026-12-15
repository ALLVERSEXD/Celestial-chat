--[[
    RuboPro Clean  |  rebuilt from scratch.
    The uploaded 1.8 MB file was an execution trace (every line a "-- Ran" log of a script
    that had already run), not source code, so it cannot be "fixed" - this is a clean rewrite
    of the same menu.
    Tabs: Player, Visuals, Utility, Players, Executor, Settings
    Menu key: RightShift
]]

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local Lighting         = game:GetService("Lighting")
local Workspace        = game:GetService("Workspace")
local Stats            = game:GetService("Stats")
local VirtualUser      = game:GetService("VirtualUser")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local genv = (getgenv and getgenv()) or _G
if genv.RuboProUnload then pcall(genv.RuboProUnload) end

---------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------
local connections, cleanups = {}, {}
local function connect(signal, fn)
	local c = signal:Connect(fn)
	connections[#connections + 1] = c
	return c
end

local function getParent()
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h then return h end
	end
	local ok = pcall(function() return CoreGui.Name end)
	if ok then return CoreGui end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function char() return LocalPlayer.Character end
local function hum()
	local c = char()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function root()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function copy(text)
	if setclipboard then pcall(setclipboard, tostring(text)) return true end
	return false
end

---------------------------------------------------------------------
-- theme
---------------------------------------------------------------------
local themes = {
	["Rubo Pink"]   = Color3.fromRGB(255, 55, 150),
	["Neon Blue"]   = Color3.fromRGB(0, 190, 255),
	["Toxic Green"] = Color3.fromRGB(60, 255, 150),
	["Solar Gold"]  = Color3.fromRGB(255, 195, 40),
}
local C = {
	bg     = Color3.fromRGB(11, 11, 16),
	panel  = Color3.fromRGB(18, 18, 26),
	item   = Color3.fromRGB(28, 28, 40),
	stroke = Color3.fromRGB(52, 52, 68),
	text   = Color3.fromRGB(245, 245, 250),
	dim    = Color3.fromRGB(145, 145, 165),
	good   = Color3.fromRGB(50, 220, 120),
	bad    = Color3.fromRGB(255, 70, 80),
	accent = themes["Rubo Pink"],
}
local accentObjects = {}
local currentTab = "Player"
local showTab -- forward declaration

local function accent(inst, prop)
	inst[prop] = C.accent
	accentObjects[#accentObjects + 1] = { inst, prop }
end
local function setAccent(color)
	C.accent = color
	for _, a in ipairs(accentObjects) do
		if a[1] and a[1].Parent then a[1][a[2]] = color end
	end
	showTab(currentTab)
end

---------------------------------------------------------------------
-- tiny UI toolkit
---------------------------------------------------------------------
local function new(class, props, parent)
	local i = Instance.new(class)
	for k, v in pairs(props or {}) do i[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function round(inst, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, inst)
end
local function stroke(inst, color, th)
	return new("UIStroke", { Color = color or C.stroke, Thickness = th or 1 }, inst)
end

local gui = new("ScreenGui", {
	Name = "RuboPro", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, getParent())

-- toasts
local toastHolder = new("Frame", {
	Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14),
	Size = UDim2.new(0, 290, 1, -28), BackgroundTransparency = 1, ZIndex = 50,
}, gui)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
local toastsEnabled = true

local function toast(msg, color)
	if not toastsEnabled then return end
	local f = new("Frame", {
		Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.panel,
		BackgroundTransparency = 1, ZIndex = 51,
	}, toastHolder)
	round(f, 8)
	local s = stroke(f, color or C.accent, 1)
	local l = new("TextLabel", {
		Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0),
		BackgroundTransparency = 1, Text = msg, TextColor3 = C.text, TextTransparency = 1,
		Font = Enum.Font.GothamMedium, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 52,
	}, f)
	TweenService:Create(f, TweenInfo.new(0.2), { BackgroundTransparency = 0.05 }):Play()
	TweenService:Create(l, TweenInfo.new(0.2), { TextTransparency = 0 }):Play()
	task.delay(2.6, function()
		if not f.Parent then return end
		TweenService:Create(f, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(l, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
		TweenService:Create(s, TweenInfo.new(0.25), { Transparency = 1 }):Play()
		task.wait(0.3)
		f:Destroy()
	end)
end

-- main window
local window = new("Frame", {
	Name = "Hub", Size = UDim2.new(0, 560, 0, 380), Position = UDim2.new(0.5, -280, 0.5, -190),
	BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
}, gui)
round(window, 12)
stroke(window, C.stroke, 1)
local scale = new("UIScale", { Scale = 1 }, window)

local titleBar = new("Frame", {
	Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, window)
round(titleBar, 12)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
	BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, titleBar)
local title = new("TextLabel", {
	Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1,
	Text = "RUBO  <font color='#8c8ca5'>PRO v3.0</font>", RichText = true,
	Font = Enum.Font.GothamBlack, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)
accent(title, "TextColor3")
local closeBtn = new("TextButton", {
	Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(1, -36, 0, 6), BackgroundColor3 = C.item,
	Text = "X", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13,
}, titleBar)
round(closeBtn, 6)
connect(closeBtn.MouseButton1Click, function() window.Visible = false end)

do -- dragging
	local dragging, startPos, startInput
	connect(titleBar.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, startInput, startPos = true, input.Position, window.Position
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - startInput
			window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local sidebar = new("Frame", {
	Name = "Sidebar", Size = UDim2.new(0, 120, 1, -52), Position = UDim2.new(0, 8, 0, 46),
	BackgroundTransparency = 1,
}, window)
new("UIListLayout", { Padding = UDim.new(0, 6) }, sidebar)

local content = new("Frame", {
	Size = UDim2.new(1, -144, 1, -52), Position = UDim2.new(0, 136, 0, 46), BackgroundTransparency = 1,
}, window)

local pages, tabButtons = {}, {}
showTab = function(name)
	currentTab = name
	for n, p in pairs(pages) do p.Visible = (n == name) end
	for n, b in pairs(tabButtons) do
		b.BackgroundColor3 = (n == name) and C.accent or C.item
		b.TextColor3 = (n == name) and Color3.new(1, 1, 1) or C.dim
	end
end

local function addTab(name)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.item, Text = name, TextColor3 = C.dim,
		Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false,
	}, sidebar)
	round(b, 8)
	local page = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
	}, content)
	accent(page, "ScrollBarImageColor3")
	new("UIListLayout", { Padding = UDim.new(0, 6) }, page)
	new("UIPadding", { PaddingRight = UDim.new(0, 6) }, page)
	pages[name], tabButtons[name] = page, b
	connect(b.MouseButton1Click, function() showTab(name) end)
	return page
end

-- widgets
local function section(page, text)
	new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = text:upper(),
		TextColor3 = C.dim, Font = Enum.Font.GothamBold, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, page)
end

local function toggle(page, text, desc, default, callback)
	local on = default and true or false
	local row = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.item, Text = "", AutoButtonColor = false,
	}, page)
	round(row, 8)
	new("TextLabel", {
		Size = UDim2.new(1, -70, 0, 18), Position = UDim2.new(0, 12, 0, 4), BackgroundTransparency = 1,
		Text = text, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	new("TextLabel", {
		Size = UDim2.new(1, -70, 0, 14), Position = UDim2.new(0, 12, 0, 22), BackgroundTransparency = 1,
		Text = desc or "", TextColor3 = C.dim, Font = Enum.Font.Gotham, TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	local pill = new("Frame", {
		Size = UDim2.new(0, 38, 0, 20), Position = UDim2.new(1, -50, 0.5, -10), BackgroundColor3 = C.stroke,
	}, row)
	round(pill, 10)
	local knob = new("Frame", {
		Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Color3.new(1, 1, 1),
	}, pill)
	round(knob, 7)
	local function render()
		TweenService:Create(pill, TweenInfo.new(0.15), { BackgroundColor3 = on and C.accent or C.stroke }):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {
			Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
		}):Play()
	end
	local function apply()
		render()
		local ok, err = pcall(callback, on)
		if not ok then warn("[RuboPro] " .. text .. ": " .. tostring(err)) end
	end
	connect(row.MouseButton1Click, function()
		on = not on
		apply()
		toast(text .. (on and " enabled" or " disabled"), on and C.good or C.bad)
	end)
	render()
	if on then pcall(callback, on) end
end

local function slider(page, text, min, max, default, step, callback)
	local value = default
	local row = new("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = C.item }, page)
	round(row, 8)
	local label = new("TextLabel", {
		Size = UDim2.new(1, -24, 0, 18), Position = UDim2.new(0, 12, 0, 5), BackgroundTransparency = 1,
		Text = text .. ": " .. tostring(value), TextColor3 = C.text, Font = Enum.Font.GothamBold,
		TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	local bar = new("TextButton", {
		Size = UDim2.new(1, -24, 0, 8), Position = UDim2.new(0, 12, 0, 32), BackgroundColor3 = C.stroke,
		Text = "", AutoButtonColor = false,
	}, row)
	round(bar, 4)
	local fill = new("Frame", { Size = UDim2.new((value - min) / (max - min), 0, 1, 0), BorderSizePixel = 0 }, bar)
	accent(fill, "BackgroundColor3")
	round(fill, 4)
	local sliding = false
	local function update(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = min + (max - min) * a
		v = math.floor(v / step + 0.5) * step
		value = math.clamp(v, min, max)
		fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		label.Text = text .. ": " .. tostring(value)
		pcall(callback, value)
	end
	connect(bar.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			update(i.Position.X)
		end
	end)
	connect(UserInputService.InputChanged, function(i)
		if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			update(i.Position.X)
		end
	end)
	connect(UserInputService.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)
end

local function button(page, text, callback, color)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = color or C.item, Text = text,
		TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13,
	}, page)
	round(b, 8)
	connect(b.MouseButton1Click, function()
		local ok, err = pcall(callback)
		if not ok then toast("Error: " .. tostring(err), C.bad) end
	end)
	return b
end

---------------------------------------------------------------------
-- TAB: Player
---------------------------------------------------------------------
local pPlayer = addTab("Player")
local state = { speed = 16, jump = 50, fly = false, flySpeed = 60, noclip = false, infJump = false }

section(pPlayer, "Movement")
slider(pPlayer, "Walk Speed", 16, 200, 16, 1, function(v) state.speed = v end)
slider(pPlayer, "Jump Power", 50, 300, 50, 5, function(v) state.jump = v end)
slider(pPlayer, "Gravity", 20, 400, math.floor(Workspace.Gravity), 5, function(v) Workspace.Gravity = v end)
slider(pPlayer, "Field of View", 40, 120, 70, 1, function(v) Camera.FieldOfView = v end)

connect(RunService.Heartbeat, function()
	local h = hum()
	if h then
		if state.speed ~= 16 and h.WalkSpeed ~= state.speed then h.WalkSpeed = state.speed end
		if state.jump ~= 50 then
			h.UseJumpPower = true
			if h.JumpPower ~= state.jump then h.JumpPower = state.jump end
		end
	end
end)

section(pPlayer, "Abilities")
toggle(pPlayer, "Infinite Jump", "Jump again in mid-air", false, function(v) state.infJump = v end)
connect(UserInputService.JumpRequest, function()
	if state.infJump then
		local h = hum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

toggle(pPlayer, "Noclip", "Walk through walls", false, function(v) state.noclip = v end)
connect(RunService.Stepped, function()
	if state.noclip and char() then
		for _, p in ipairs(char():GetDescendants()) do
			if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
		end
	end
end)

local flyBV, flyBG
local function stopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	local h = hum()
	if h then h.PlatformStand = false end
end
local function startFly()
	stopFly()
	local r, h = root(), hum()
	if not (r and h) then return end
	h.PlatformStand = true
	flyBV = new("BodyVelocity", { MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.new(0, 0, 0) }, r)
	flyBG = new("BodyGyro", { MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4, CFrame = r.CFrame }, r)
end
slider(pPlayer, "Fly Speed", 10, 250, 60, 5, function(v) state.flySpeed = v end)
toggle(pPlayer, "Fly", "WASD + Space / Ctrl (mobile: joystick)", false, function(v)
	state.fly = v
	if v then startFly() else stopFly() end
end)
connect(RunService.RenderStepped, function()
	if not (state.fly and flyBV and flyBV.Parent) then return end
	local cf = Camera.CFrame
	local U = UserInputService
	local dir = Vector3.new(0, 0, 0)
	if U:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector end
	if U:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector end
	if U:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
	if U:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
	if U:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
	if U:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
	local h = hum()
	if h and h.MoveDirection.Magnitude > 0 and dir.Magnitude == 0 then
		dir = cf.LookVector * h.MoveDirection:Dot(cf.LookVector) + cf.RightVector * h.MoveDirection:Dot(cf.RightVector)
	end
	flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * state.flySpeed or Vector3.new(0, 0, 0)
	flyBG.CFrame = cf
end)
connect(LocalPlayer.CharacterAdded, function()
	if state.fly then task.wait(0.5) startFly() end
end)

---------------------------------------------------------------------
-- TAB: Visuals
---------------------------------------------------------------------
local pVis = addTab("Visuals")
local esp = { on = false, names = true, dist = true, tracers = false, team = false, objs = {} }

local function clearESP(plr)
	local o = esp.objs[plr]
	if not o then return end
	if o.hl then o.hl:Destroy() end
	if o.bb then o.bb:Destroy() end
	if o.line then pcall(function() o.line:Remove() end) end
	esp.objs[plr] = nil
end
local function buildESP(plr)
	clearESP(plr)
	local c = plr.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not r then return end
	local hl = new("Highlight", {
		Name = "RuboBox", FillTransparency = 0.75, OutlineTransparency = 0,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = c,
	}, c)
	accent(hl, "OutlineColor")
	accent(hl, "FillColor")
	local bb = new("BillboardGui", {
		Name = "RuboESP", Adornee = r, Size = UDim2.new(0, 160, 0, 34),
		StudsOffset = Vector3.new(0, 3.2, 0), AlwaysOnTop = true,
	}, c)
	local lbl = new("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, TextColor3 = C.text,
		TextStrokeTransparency = 0.4, Font = Enum.Font.GothamBold, TextSize = 12, Text = "",
	}, bb)
	local line
	if Drawing then
		local ok, l = pcall(Drawing.new, "Line")
		if ok and l then line = l l.Thickness = 1 l.Visible = false end
	end
	esp.objs[plr] = { hl = hl, bb = bb, lbl = lbl, line = line }
end

connect(RunService.RenderStepped, function()
	for plr, o in pairs(esp.objs) do
		local c = plr.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local skip = esp.team and plr.Team ~= nil and plr.Team == LocalPlayer.Team
		local show = esp.on and r ~= nil and not skip
		o.hl.Enabled = show
		o.bb.Enabled = show
		if show then
			local h = c:FindFirstChildOfClass("Humanoid")
			local parts = {}
			if esp.names then parts[#parts + 1] = plr.DisplayName end
			if esp.dist and root() then
				parts[#parts + 1] = string.format("%d studs", (root().Position - r.Position).Magnitude)
			end
			if h then parts[#parts + 1] = string.format("%d HP", h.Health) end
			o.lbl.Text = table.concat(parts, "  |  ")
		end
		if o.line then
			if show and esp.tracers then
				local v, onScreen = Camera:WorldToViewportPoint(r.Position)
				o.line.Visible = onScreen
				o.line.Color = C.accent
				o.line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
				o.line.To = Vector2.new(v.X, v.Y)
			else
				o.line.Visible = false
			end
		end
	end
end)

local function watchPlayer(plr)
	if plr == LocalPlayer then return end
	connect(plr.CharacterAdded, function() task.wait(0.4) buildESP(plr) end)
	if plr.Character then buildESP(plr) end
end
for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end
connect(Players.PlayerAdded, watchPlayer)
connect(Players.PlayerRemoving, clearESP)

section(pVis, "Player ESP")
toggle(pVis, "ESP", "Highlight other players", false, function(v) esp.on = v end)
toggle(pVis, "Names", "Show display names", true, function(v) esp.names = v end)
toggle(pVis, "Distance & Health", "Show studs and HP", true, function(v) esp.dist = v end)
toggle(pVis, "Tracers", Drawing and "Lines from the screen bottom" or "Not supported by this executor", false,
	function(v) esp.tracers = v end)
toggle(pVis, "Team Check", "Ignore teammates", false, function(v) esp.team = v end)

section(pVis, "World & Camera")
local origLight = {
	Brightness = Lighting.Brightness, FogEnd = Lighting.FogEnd,
	GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient,
}
toggle(pVis, "Fullbright", "Remove darkness and shadows", false, function(v)
	if v then
		Lighting.Brightness, Lighting.GlobalShadows = 2, false
		Lighting.Ambient = Color3.new(1, 1, 1)
	else
		Lighting.Brightness, Lighting.GlobalShadows = origLight.Brightness, origLight.GlobalShadows
		Lighting.Ambient = origLight.Ambient
	end
end)
toggle(pVis, "No Fog", "Push fog far away", false, function(v)
	Lighting.FogEnd = v and 1e6 or origLight.FogEnd
end)
slider(pVis, "Time of Day", 0, 24, math.floor(Lighting.ClockTime), 1, function(v) Lighting.ClockTime = v end)

---------------------------------------------------------------------
-- TAB: Utility
---------------------------------------------------------------------
local pUtil = addTab("Utility")
section(pUtil, "Server")
toggle(pUtil, "Anti-AFK", "Prevents the idle kick", true, function(v) genv.RuboAntiAFK = v end)
connect(LocalPlayer.Idled, function()
	if genv.RuboAntiAFK ~= false then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(0, 0))
	end
end)

button(pUtil, "REJOIN SERVER", function()
	toast("Rejoining this server...")
	if #Players:GetPlayers() <= 1 then
		TeleportService:Teleport(game.PlaceId, LocalPlayer)
	else
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end
end)

button(pUtil, "SERVER HOP", function()
	toast("Searching for another server...")
	local ok, data = pcall(function()
		return HttpService:JSONDecode(game:HttpGet(
			"https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
	end)
	if not ok or not data or not data.data then toast("Could not fetch the server list.", C.bad) return end
	local options = {}
	for _, s in ipairs(data.data) do
		if s.id ~= game.JobId and s.playing < s.maxPlayers then options[#options + 1] = s.id end
	end
	if #options == 0 then toast("No other servers available.", C.bad) return end
	TeleportService:TeleportToPlaceInstance(game.PlaceId, options[math.random(#options)], LocalPlayer)
end)

button(pUtil, "RESET CHARACTER", function()
	local h = hum()
	if h then h.Health = 0 end
end)

section(pUtil, "Performance")
button(pUtil, "FPS BOOST", function()
	for _, v in ipairs(Workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Material = Enum.Material.SmoothPlastic
			v.CastShadow = false
		elseif v:IsA("Decal") or v:IsA("Texture") then
			v.Transparency = 1
		elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") then
			v.Enabled = false
		end
	end
	Lighting.GlobalShadows = false
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("PostEffect") or e:IsA("Atmosphere") then e.Enabled = false end
	end
	pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
	toast("Done. Graphics optimized. Rejoin to undo.", C.good)
end)

section(pUtil, "Copy")
button(pUtil, "Copy Place ID", function() copy(game.PlaceId) toast("Place ID copied to clipboard.") end)
button(pUtil, "Copy Job ID", function() copy(game.JobId) toast("Job ID copied to clipboard.") end)

---------------------------------------------------------------------
-- TAB: Players (list + spectate)
---------------------------------------------------------------------
local pPlr = addTab("Players")
local listHolder = new("Frame", {
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, pPlr)
new("UIListLayout", { Padding = UDim.new(0, 5) }, listHolder)
local spectating
local function stopSpectate()
	spectating = nil
	local h = hum()
	if h then Camera.CameraSubject = h end
end
local function refreshPlayers()
	for _, c in ipairs(listHolder:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		local row = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.item }, listHolder)
		round(row, 8)
		new("TextLabel", {
			Size = UDim2.new(1, -90, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
			Text = plr.DisplayName .. "  @" .. plr.Name, TextColor3 = C.text, Font = Enum.Font.GothamMedium,
			TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		if plr ~= LocalPlayer then
			local v = new("TextButton", {
				Size = UDim2.new(0, 64, 0, 24), Position = UDim2.new(1, -72, 0.5, -12), Text = "VIEW",
				TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 11,
			}, row)
			accent(v, "BackgroundColor3")
			round(v, 6)
			connect(v.MouseButton1Click, function()
				if spectating == plr then
					stopSpectate()
					v.Text = "VIEW"
				else
					local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
					if h then
						spectating = plr
						Camera.CameraSubject = h
						v.Text = "STOP"
					end
				end
			end)
		end
	end
end
refreshPlayers()
connect(Players.PlayerAdded, refreshPlayers)
connect(Players.PlayerRemoving, function() task.defer(refreshPlayers) end)

---------------------------------------------------------------------
-- TAB: Executor
---------------------------------------------------------------------
local pExec = addTab("Executor")
local SAVE_FILE = "RuboPro_saved.lua"
local box = new("TextBox", {
	Size = UDim2.new(1, 0, 0, 170), BackgroundColor3 = C.panel, TextColor3 = C.text,
	PlaceholderText = "-- write Lua here", PlaceholderColor3 = C.dim, Text = "", MultiLine = true,
	ClearTextOnFocus = false, TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top, Font = Enum.Font.Code, TextSize = 13,
}, pExec)
round(box, 8)
stroke(box)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) }, box)

button(pExec, "EXECUTE", function()
	local fn, err = loadstring(box.Text)
	if not fn then toast("Syntax error: " .. tostring(err), C.bad) return end
	local ok, e = pcall(fn)
	if ok then toast("Script executed.", C.good) else toast("Runtime error: " .. tostring(e), C.bad) end
end, C.accent)
button(pExec, "SAVE", function()
	if box.Text == "" then toast("Nothing to save.", C.bad) return end
	if writefile then writefile(SAVE_FILE, box.Text) toast("Script saved.", C.good)
	else toast("writefile is not supported here.", C.bad) end
end)
button(pExec, "LOAD", function()
	if isfile and isfile(SAVE_FILE) then box.Text = readfile(SAVE_FILE) toast("Script loaded.")
	else toast("No saved script found.", C.bad) end
end)
button(pExec, "COPY", function()
	if copy(box.Text) then toast("Script copied to clipboard.") end
end)
button(pExec, "CLEAR", function() box.Text = "" toast("Editor cleared.") end)

---------------------------------------------------------------------
-- TAB: Settings
---------------------------------------------------------------------
local pSet = addTab("Settings")
section(pSet, "Interface")
slider(pSet, "Menu Scale", 0.6, 1.4, 1, 0.05, function(v) scale.Scale = v end)
toggle(pSet, "Notifications", "Show toast messages", true, function(v) toastsEnabled = v end)
section(pSet, "Theme")
for name, col in pairs(themes) do
	button(pSet, name, function() setAccent(col) end)
end
section(pSet, "Menu key: RightShift")

local function unload()
	stopFly()
	stopSpectate()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	for plr in pairs(esp.objs) do clearESP(plr) end
	for _, f in ipairs(cleanups) do pcall(f) end
	Lighting.Brightness, Lighting.GlobalShadows = origLight.Brightness, origLight.GlobalShadows
	Lighting.Ambient, Lighting.FogEnd = origLight.Ambient, origLight.FogEnd
	gui:Destroy()
	genv.RuboProUnload = nil
end
genv.RuboProUnload = unload
button(pSet, "UNLOAD RUBO", unload, C.bad)

---------------------------------------------------------------------
-- stats HUD
---------------------------------------------------------------------
local hud = new("TextLabel", {
	Name = "StatsHUD", Size = UDim2.new(0, 190, 0, 22), Position = UDim2.new(0, 10, 0, 10),
	BackgroundColor3 = C.panel, BackgroundTransparency = 0.2, TextColor3 = C.text,
	Font = Enum.Font.Code, TextSize = 12, Text = "FPS --  |  PING --",
}, gui)
round(hud, 6)
local frames, last = 0, os.clock()
connect(RunService.RenderStepped, function()
	frames = frames + 1
	local now = os.clock()
	if now - last >= 0.5 then
		local fps = math.floor(frames / (now - last))
		frames, last = 0, now
		local ping = 0
		pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		hud.Text = string.format("FPS %d  |  PING %d ms", fps, ping)
	end
end)

---------------------------------------------------------------------
-- menu key + start
---------------------------------------------------------------------
connect(UserInputService.InputBegan, function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.RightShift then
		window.Visible = not window.Visible
	end
end)

showTab("Player")
toast("RuboPro loaded. Press RightShift to toggle the menu.", C.good)
