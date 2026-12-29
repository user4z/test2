-- Adam's Hub: LocalScript under StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
	Name = "AdamsHub",
	Title = "Adam's Hub",
	ToggleKey = Enum.KeyCode.RightShift,
	Width = 620, Height = 500,
}

local THEME = {
	Background = Color3.fromRGB(13, 13, 15),
	Sidebar = Color3.fromRGB(20, 20, 23),
	Panel = Color3.fromRGB(31, 31, 36),
	Accent = Color3.fromRGB(72, 72, 82),
	Text = Color3.fromRGB(236, 236, 240),
	Muted = Color3.fromRGB(148, 148, 160),
}

---------------------------------------------------------------- Building blocks
local connections = {}
local function connect(signal, callback)
	table.insert(connections, signal:Connect(callback))
end

local function create(className, props, parent)
	local object = Instance.new(className)
	for key, value in pairs(props) do object[key] = value end
	object.Parent = parent
	return object
end

local function corner(object, radius)
	create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
end

local function tween(object, duration, goal)
	TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quad), goal):Play()
end

local function button(props, parent)
	props.AutoButtonColor = false
	props.BorderSizePixel = 0
	props.Font = Enum.Font.GothamMedium
	props.TextColor3 = props.TextColor3 or THEME.Text
	props.TextSize = 13
	local object = create("TextButton", props, parent)
	corner(object)
	local outline = create("UIStroke", {
		Color = THEME.Accent, Thickness = 1, Transparency = 0.65,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	connect(object.MouseEnter, function() tween(outline, 0.12, { Transparency = 0 }) end)
	connect(object.MouseLeave, function() tween(outline, 0.12, { Transparency = 0.65 }) end)
	return object
end

local function label(props, parent)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.GothamBold
	props.TextColor3 = props.TextColor3 or THEME.Text
	props.TextSize = props.TextSize or 14
	return create("TextLabel", props, parent)
end

-- Drag with the mouse or a finger. onMove gets how far it has moved
local function draggable(handle, onStart, onMove)
	local active, from
	connect(handle.InputBegan, function(input)
		if active then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			active, from = input, input.Position
			onStart()
		end
	end)
	connect(UserInputService.InputChanged, function(input)
		if active and (input == active or (active.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			onMove(input.Position - from)
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if active and (input == active or (active.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			active = nil
		end
	end)
end

local function moved(start, delta)
	return UDim2.new(start.X.Scale, start.X.Offset + delta.X, start.Y.Scale, start.Y.Offset + delta.Y)
end

---------------------------------------------------------------- Window
local old = playerGui:FindFirstChild(CONFIG.Name)
if old then old:Destroy() end

local gui = create("ScreenGui", {
	Name = CONFIG.Name, ResetOnSpawn = false, DisplayOrder = 10, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local scale = math.clamp(math.min(viewport.X / (CONFIG.Width + 40), viewport.Y / (CONFIG.Height + 80)), 0.5, 1)

local window = create("Frame", {
	Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height),
	Position = UDim2.new(0.5, -CONFIG.Width * scale / 2, 0.5, -CONFIG.Height * scale / 2),
	BackgroundColor3 = THEME.Background, BorderSizePixel = 0, ClipsDescendants = true, Visible = false,
}, gui)
corner(window, 14)
create("UIStroke", { Color = THEME.Accent, Thickness = 1 }, window)
create("UIScale", { Scale = scale }, window)
-- Frees the mouse while the menu is open, even in first person
create("TextButton", { Text = "", Modal = true, BackgroundTransparency = 1, Size = UDim2.fromOffset(1, 1) }, window)

local titleBar = create("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Active = true }, window)
label({
	Text = CONFIG.Title, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
	Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -100, 1, 0),
}, titleBar)
create("Frame", {
	Position = UDim2.new(0, 8, 1, -1), Size = UDim2.new(1, -16, 0, 1),
	BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
}, titleBar)
local minimizeButton = button({
	Text = "–", BackgroundColor3 = THEME.Panel, Position = UDim2.new(1, -70, 0, 6), Size = UDim2.fromOffset(28, 28),
}, titleBar)
local closeButton = button({
	Text = "X", BackgroundColor3 = THEME.Panel, Position = UDim2.new(1, -36, 0, 6), Size = UDim2.fromOffset(28, 28),
}, titleBar)

local sidebar = create("Frame", {
	Position = UDim2.fromOffset(8, 44), Size = UDim2.new(0, 130, 1, -52),
	BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0,
}, window)
corner(sidebar)
create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)
create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, sidebar)

local content = create("Frame", {
	Position = UDim2.fromOffset(146, 44), Size = UDim2.new(0, CONFIG.Width - 154, 1, -52),
	BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0,
}, window)
corner(content)

---------------------------------------------------------------- Tabs
local tabs = {}

local function selectTab(name)
	for tabName, tab in pairs(tabs) do
		local selected = tabName == name
		tab.page.Visible = selected
		tab.indicator.Visible = selected
		tween(tab.button, 0.15, {
			BackgroundColor3 = selected and THEME.Accent or THEME.Panel,
			TextColor3 = selected and THEME.Text or THEME.Muted,
		})
	end
end

-- To add another tab later: local page = addTab("Name", 2)
local function addTab(name, order)
	local tabButton = button({
		Text = name, LayoutOrder = order, Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = THEME.Panel, TextColor3 = THEME.Muted,
	}, sidebar)
	local indicator = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = UDim2.fromOffset(3, 16),
		BackgroundColor3 = THEME.Text, BorderSizePixel = 0, Visible = false,
	}, tabButton)
	corner(indicator, 2)
	local page = create("ScrollingFrame", {
		Name = name, Visible = false, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Muted,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, content)
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10),
	}, page)
	tabs[name] = { button = tabButton, indicator = indicator, page = page }
	connect(tabButton.Activated, function() selectTab(name) end)
	return page
end

---------------------------------------------------------------- Home
local home = addTab("Home", 1)
local hub = { switches = {}, values = {}, panic = {}, numbers = {} }
hub.notes = { join = true, leave = true, time = 4 }

local GLOW_A, GLOW_B = Color3.fromRGB(150, 90, 255), Color3.fromRGB(60, 220, 255)
local spinning, pops = {}, {} -- glowing borders to turn, cards to animate in

local function glowColors()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, GLOW_A), ColorSequenceKeypoint.new(0.5, GLOW_B),
		ColorSequenceKeypoint.new(1, GLOW_A),
	})
end

-- A card with a turning neon border that lights up when the mouse is over it
local function card(order, height, parent)
	local frame = create("Frame", {
		LayoutOrder = order, Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = THEME.Panel, BorderSizePixel = 0, Active = true,
	}, parent or home)
	corner(frame, 12)
	create("UIGradient", {
		Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 165, 185)),
	}, frame)
	local stroke = create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.45 }, frame)
	table.insert(spinning, create("UIGradient", { Color = glowColors(), Rotation = order * 60 }, stroke))
	table.insert(pops, create("UIScale", {}, frame))
	connect(frame.MouseEnter, function() tween(stroke, 0.2, { Transparency = 0, Thickness = 2.5 }) end)
	connect(frame.MouseLeave, function() tween(stroke, 0.3, { Transparency = 0.45, Thickness = 1.5 }) end)
	return frame
end

local function words(parent, text, size, x, y, width, height, color)
	return label({
		Text = text, TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(x, y), Size = UDim2.new(1, width, 0, height),
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

-- Welcome banner with your avatar and a light that sweeps across it
local banner = card(1, 78)
local avatar = create("ImageLabel", {
	Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(54, 54),
	BackgroundColor3 = THEME.Background, BorderSizePixel = 0, Image = "",
}, banner)
corner(avatar, 27)
local ring = create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, avatar)
table.insert(spinning, create("UIGradient", { Color = glowColors() }, ring))
task.spawn(function()
	local ok, image = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok then avatar.Image = image end
end)
local greeting = words(banner, "WELCOME BACK", 11, 80, 14, -90, 14, GLOW_B)
local clock = words(banner, "", 16, 80, 52, -92, 18)
clock.TextXAlignment, clock.Font = Enum.TextXAlignment.Right, Enum.Font.Code
local title = words(banner, player.DisplayName, 20, 80, 30, -90, 22)
title.Font = Enum.Font.GothamBlack
words(banner, "@" .. player.Name, 12, 80, 54, -180, 14, THEME.Muted)
local shine = create("Frame", {
	Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, banner)
corner(shine, 12)
local sweep = create("UIGradient", {
	Rotation = 20, Offset = Vector2.new(-1, 0),
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1),
	}),
}, shine)

-- Live coordinates
local position = card(2, 116)
words(position, "YOUR COORDINATES", 11, 12, 10, -24, 14, THEME.Muted)
local live = create("Frame", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 13), Size = UDim2.fromOffset(8, 8),
	BackgroundColor3 = Color3.fromRGB(80, 255, 140), BorderSizePixel = 0,
}, position)
corner(live, 4)
local axes = {}
for index, axis in ipairs({
	{ "X", Color3.fromRGB(255, 90, 120) }, { "Y", Color3.fromRGB(100, 255, 160) }, { "Z", Color3.fromRGB(80, 180, 255) },
}) do
	local tile = create("Frame", {
		Position = UDim2.new((index - 1) / 3, index == 1 and 10 or 4, 0, 32), Size = UDim2.new(1 / 3, -10, 0, 50),
		BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
	}, position)
	corner(tile, 8)
	local bar = create("Frame", {
		Position = UDim2.fromOffset(0, 10), Size = UDim2.fromOffset(3, 30), BackgroundColor3 = axis[2], BorderSizePixel = 0,
	}, tile)
	corner(bar, 2)
	words(tile, axis[1], 11, 12, 6, -16, 14, axis[2])
	local value = words(tile, "--", 17, 12, 24, -16, 20)
	value.Font = Enum.Font.Code
	axes[axis[1]] = value
end

local movement = words(position, "", 13, 12, 90, -24, 18, THEME.Muted)
local HEADINGS = { "North", "North East", "East", "South East", "South", "South West", "West", "North West" }

-- FPS and ping, each with a graph of the last few seconds
local performance = card(3, 96)
local function graph(title, x, color)
	local half = create("Frame", {
		Position = UDim2.new(x, x == 0 and 12 or 6, 0, 10), Size = UDim2.new(0.5, -18, 1, -20), BackgroundTransparency = 1,
	}, performance)
	words(half, title, 11, 0, 0, 0, 14, THEME.Muted)
	local value = words(half, "--", 16, 0, 16, 0, 20)
	value.Font = Enum.Font.Code
	local area = create("Frame", {
		Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
		BackgroundColor3 = THEME.Background, BorderSizePixel = 0, ClipsDescendants = true,
	}, half)
	corner(area, 6)
	local bars, history = {}, {}
	for index = 1, 30 do
		bars[index] = create("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((index - 1) / 30, 0, 1, 0),
			Size = UDim2.new(1 / 30, -1, 0, 0), BackgroundColor3 = color, BorderSizePixel = 0,
		}, area)
		history[index] = 0
	end
	return function(number, text)
		value.Text = text
		table.remove(history, 1)
		table.insert(history, number)
		local top = 1
		for _, entry in ipairs(history) do top = math.max(top, entry) end
		for index, bar in ipairs(bars) do
			tween(bar, 0.2, { Size = UDim2.new(1 / 30, -1, history[index] / top * 0.95, 0) })
		end
	end
end
local showFps = graph("FPS", 0, Color3.fromRGB(100, 255, 160))
local showPing = graph("PING", 0.5, GLOW_B)

-- Account age
local age = card(4, 84)
words(age, "ACCOUNT AGE", 11, 12, 10, -24, 14, THEME.Muted)
local ageText = words(age, "", 20, 12, 28, -24, 22) :: TextLabel
ageText.Font = Enum.Font.GothamBlack
local born = words(age, "", 12, 12, 54, -24, 14, THEME.Muted)
local days = player.AccountAge
local function describe(total)
	local years = total // 365
	local months = (total % 365) // 30
	local rest = (total % 365) % 30
	if years > 0 then return string.format("%d yr  %d mo  %d days", years, months, rest) end
	if months > 0 then return string.format("%d mo  %d days", months, rest) end
	return rest .. " days"
end
ageText.Text = describe(days)
born.Text = days .. " days old  |  created around " .. os.date("%b %d, %Y", os.time() - days * 86400)

-- Server info, side by side
local row = create("Frame", { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1 }, home)
local function stat(order, text, x)
	local frame = card(order, 58, row)
	frame.Position, frame.Size = UDim2.new(x, x == 0 and 0 or 4, 0, 0), UDim2.new(0.5, -4, 1, 0)
	words(frame, text, 11, 12, 10, -24, 14, THEME.Muted)
	return words(frame, "", 17, 12, 28, -24, 20)
end
local playerCount = stat(5, "PLAYERS HERE", 0)
local sessionTime = stat(6, "SESSION TIME", 0.5)

local server = card(6, 58)
words(server, "SERVER RUNNING FOR", 11, 12, 10, -24, 14, THEME.Muted)
local uptime = words(server, "", 17, 12, 28, -24, 20)

-- Join and leave pop-ups in the bottom right corner
local toasts = create("Frame", {
	AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromOffset(250, 240),
	BackgroundTransparency = 1,
}, gui)
create("UIListLayout", {
	Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder,
}, toasts)
local toastCount = 0
local function notify(text, color)
	toastCount += 1
	local toast = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
		ClipsDescendants = true, LayoutOrder = toastCount,
	}, toasts)
	corner(toast, 8)
	create("Frame", { Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0 }, toast)
	label({
		Text = text, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -20, 0, 38),
	}, toast)
	tween(toast, 0.25, { Size = UDim2.new(1, 0, 0, 38) })
	task.delay(hub.notes.time, function()
		if not toast.Parent then return end
		tween(toast, 0.25, { Size = UDim2.new(1, 0, 0, 0) })
		task.delay(0.3, function() toast:Destroy() end)
	end)
end
connect(Players.PlayerAdded, function(other)
	if hub.notes.join then notify(other.DisplayName .. " joined", Color3.fromRGB(100, 255, 160)) end
end)
connect(Players.PlayerRemoving, function(other)
	if hub.notes.leave then notify(other.DisplayName .. " left", Color3.fromRGB(255, 90, 120)) end
end)

local function duration(seconds)
	seconds = math.floor(seconds)
	return string.format("%d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
end

-- Server hop
do
	local TeleportService = game:GetService("TeleportService")
	local servers = card(7, 100)
	words(servers, "SERVER", 11, 12, 10, -24, 14, THEME.Muted)
	local status = words(servers, "", 12, 12, 78, -24, 14, THEME.Muted)

	local hop = button({
		Text = "Server Hop", BackgroundColor3 = THEME.Background,
		Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 38),
	}, servers)
	connect(hop.Activated, function()
		if RunService:IsStudio() then
			status.Text = "Teleports only work in the published game"
			return
		end
		status.Text = "Server Hop..."
		local ok, err = pcall(function()
			TeleportService:Teleport(game.PlaceId, player)
		end)
		if not ok then
			status.Text = "Teleport failed (see Output)"
			warn("[Adam's Hub] " .. tostring(err))
		end
	end)
	connect(TeleportService.TeleportInitFailed, function(who, _, message)
		if who == player then status.Text = "Failed: " .. message end
	end)
end

-- Cards pop in one after another, and the account age counts up
local function playIntro()
	for index, pop in ipairs(pops) do
		pop.Scale = 0.85
		task.delay((index - 1) * 0.07, function()
			TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end)
	end
	local begun = os.clock()
	task.spawn(function()
		local alpha = 0
		while alpha < 1 and gui.Parent do
			alpha = math.min((os.clock() - begun) / 0.9, 1)
			ageText.Text = describe(math.floor(days * (1 - (1 - alpha) ^ 3)))
			task.wait()
		end
		ageText.Text = describe(days)
	end)
end
connect((window :: any):GetPropertyChangedSignal("Visible"), function()
	if (window :: any).Visible then playIntro() end
end)

local started, nextUpdate = os.clock(), 0
local frames, sampleStart = 0, os.clock()
connect(RunService.Heartbeat, function()
	local now = os.clock()
	-- Counted even while the menu is closed, so the graphs are ready when it opens
	frames += 1
	if now - sampleStart >= 0.5 then
		local fps = frames / (now - sampleStart)
		local ping = player:GetNetworkPing() * 1000
		showFps(fps, string.format("%d", math.floor(fps + 0.5)))
		showPing(ping, string.format("%d ms", math.floor(ping + 0.5)))
		frames, sampleStart = 0, now
	end
	if not (window :: any).Visible then return end
	for index, gradient in ipairs(spinning) do
		gradient.Rotation = (now * 60 + index * 45) % 360
	end
	sweep.Offset = Vector2.new((now % 3.5) / 3.5 * 4 - 2, 0)
	live.BackgroundTransparency = 0.5 - 0.5 * math.cos(now * 4)
	if now < nextUpdate then return end
	nextUpdate = now + 0.05
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for name, value in pairs(axes) do
		value.Text = root and string.format("%.2f", root.Position[name]) or "--"
	end
	playerCount.Text = tostring(#Players:GetPlayers())
	local seconds = math.floor(now - started)
	sessionTime.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
	uptime.Text = duration(workspace.DistributedGameTime)

	local hour = tonumber(os.date("%H")) or 12
	local hello = hour < 5 and "GOOD NIGHT" or hour < 12 and "GOOD MORNING" or hour < 18 and "GOOD AFTERNOON" or "GOOD EVENING"
	greeting.Text = hello .. ", " .. player.Name
	clock.Text = os.date("%I:%M %p")

	if root then
		local velocity, look = root.AssemblyLinearVelocity, root.CFrame.LookVector
		local speed = math.sqrt(velocity.X ^ 2 + velocity.Z ^ 2)
		-- North is the world's negative Z direction
		local degrees = math.deg(math.atan2(look.X, -look.Z)) % 360
		local heading = HEADINGS[math.floor((degrees + 22.5) / 45) % 8 + 1]
		movement.Text = string.format("Speed: %.1f studs/s   |   Facing %s (%d°)", speed, heading, math.floor(degrees))
	else
		movement.Text = "Waiting for your character..."
	end
end)
selectTab("Home")

---------------------------------------------------------------- Sky and graphics
-- Remembers everything it changes, so it can all be put back
local function tracker()
	local saved, added, hidden = {}, {}, {}
	local self = {}
	function self.set(object, property, value)
		saved[object] = saved[object] or {}
		if saved[object][property] == nil then saved[object][property] = { object[property] } end
		object[property] = value
	end
	function self.add(className, props, parent)
		local object = create(className, props, parent)
		table.insert(added, object)
		return object
	end
	function self.hide(object)
		table.insert(hidden, { object, object.Parent })
		object.Parent = nil
	end
	function self.undo()
		for _, object in ipairs(added) do object:Destroy() end
		for _, entry in ipairs(hidden) do entry[1].Parent = entry[2] end
		for object, properties in pairs(saved) do
			for property, old in pairs(properties) do
				pcall(function() (object :: any)[property] = old[1] end)
			end
		end
		table.clear(added)
		table.clear(hidden)
		table.clear(saved)
	end
	return self
end

local Lighting = game:GetService("Lighting")
local world = { sky = 1, graphics = 1, clock = nil, aurora = nil }
local lightChanges, boostChanges = tracker(), tracker()
local boostWatch

local EFFECTS = { ParticleEmitter = true, Trail = true, Smoke = true, Fire = true, Sparkles = true }
local function boost(object)
	if string.sub(object.Name, 1, 8) == "AdamsHub" then return end
	if player.Character and object:IsDescendantOf(player.Character) then return end
	if EFFECTS[object.ClassName] then
		boostChanges.set(object, "Enabled", false)
	elseif object:IsA("BasePart") and not object:IsA("Terrain") then
		boostChanges.set(object, "CastShadow", false)
		boostChanges.set(object, "Material", Enum.Material.SmoothPlastic)
		boostChanges.set(object, "Reflectance", 0)
	elseif object:IsA("Decal") and not object.Parent:FindFirstChildOfClass("Humanoid") and object.Name ~= "face" then
		boostChanges.set(object, "Transparency", 1)
	end
end

-- Aurora: three waving curtains, each made of tall soft beams of light high above you
local function buildAurora(add)
	local holder = add("Part", {
		Name = "AdamsHubAurora", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
		Transparency = 1, Size = Vector3.new(1, 1, 1),
	}, workspace)
	local c = Color3.fromRGB
	local colors = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c(60, 255, 150)), ColorSequenceKeypoint.new(0.45, c(40, 220, 210)),
		ColorSequenceKeypoint.new(1, c(160, 80, 255)),
	})
	local fade = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0.35),
		NumberSequenceKeypoint.new(0.45, 0.65), NumberSequenceKeypoint.new(1, 1),
	})
	local rays = {}
	for curtain = 1, 3 do
		for index = 1, 36 do
			local low, high = create("Attachment", {}, holder), create("Attachment", {}, holder)
			create("Beam", {
				Attachment0 = low, Attachment1 = high, Color = colors, Transparency = fade, FaceCamera = true,
				Width0 = 75, Width1 = 75, LightEmission = 1, LightInfluence = 0, Brightness = 2, Segments = 8,
			}, holder)
			table.insert(rays, { low = low, high = high, curtain = curtain, along = index / 36 })
		end
	end
	local function move()
		local camera = workspace.CurrentCamera
		if not camera then return end
		local now = os.clock()
		holder.CFrame = CFrame.new(camera.CFrame.Position)
		for _, ray in ipairs(rays) do
			local curtain, along = ray.curtain, ray.along
			-- Each curtain is an arc across a different part of the sky
			local angle = curtain * 2.1 + (along - 0.5) * 2.4
			local reach = 650 + curtain * 60 + math.sin(along * 9 + now * 0.35 + curtain) * 110
			local x, z = math.cos(angle) * reach, math.sin(angle) * reach
			local bottom = 230 + curtain * 35 + math.sin(along * 14 - now * 0.6 + curtain * 2) * 45
			local tall = 260 + math.sin(along * 23 + now * 0.9) * 110
			ray.low.Position = Vector3.new(x, bottom, z)
			ray.high.Position = Vector3.new(x * 0.93, bottom + tall, z * 0.93)
		end
	end
	move()
	return move
end

local function applyLighting()
	lightChanges.undo()
	world.clock, world.aurora = nil, nil
	local set, add, hide = lightChanges.set, lightChanges.add, lightChanges.hide

	if world.graphics == 2 or world.graphics == 3 then -- Realistic and Bright
		local bright = world.graphics == 3
		for _, effect in ipairs(Lighting:GetChildren()) do
			if effect:IsA("PostEffect") then set(effect, "Enabled", false) end
		end
		set(Lighting, "GlobalShadows", true)
		set(Lighting, "ShadowSoftness", 0.15)
		set(Lighting, "EnvironmentDiffuseScale", 1)
		set(Lighting, "EnvironmentSpecularScale", 1)
		set(Lighting, "Brightness", bright and 4 or 3)
		set(Lighting, "ExposureCompensation", bright and 0.45 or 0.1)
		if bright then set(Lighting, "OutdoorAmbient", Color3.fromRGB(170, 170, 180)) end
		add("BloomEffect", { Intensity = bright and 0.8 or 0.45, Size = 24, Threshold = bright and 1.4 or 1.8 }, Lighting)
		add("ColorCorrectionEffect", {
			Saturation = bright and 0.3 or 0.15, Contrast = bright and 0.08 or 0.15, Brightness = bright and 0.03 or 0,
		}, Lighting)
		add("SunRaysEffect", { Intensity = 0.12, Spread = 0.8 }, Lighting)
	elseif world.graphics == 4 then -- FPS Boost
		set(Lighting, "GlobalShadows", false)
		for _, effect in ipairs(Lighting:GetChildren()) do
			if effect:IsA("PostEffect") then set(effect, "Enabled", false) end
		end
	end

	if world.sky == 1 then return end
	for _, object in ipairs(Lighting:GetChildren()) do
		if object:IsA("Sky") or object:IsA("Atmosphere") then hide(object) end
	end
	local clouds = workspace.Terrain:FindFirstChildOfClass("Clouds")
	if clouds then hide(clouds) end

	local sky = { Name = "AdamsHubSky", StarCount = 3000 }
	if world.sky == 2 then -- Galaxy
		local ids = { Bk = 159454299, Dn = 159454296, Ft = 159454293, Lf = 159454286, Rt = 159454300, Up = 159454288 }
		for side, id in pairs(ids) do sky["Skybox" .. side] = "rbxassetid://" .. id end
		sky.CelestialBodiesShown = false
		world.clock = 14 -- the map stays lit under the galaxy
	elseif world.sky == 3 then -- Night
		sky.StarCount = 5000
		world.clock = 0
	else
		-- Painted skies: coloured air, moving clouds and a soft glow
		local c = Color3.fromRGB
		local looks = {
			[4] = { -- Sunset
				time = 17.75, air = c(255, 140, 80), far = c(110, 40, 90), density = 0.32, haze = 2, glare = 1.5,
				cloud = c(255, 120, 90), cover = 0.58, thick = 0.4, sun = 30, ambient = c(150, 100, 90),
				tint = c(255, 232, 218), rich = 0.25, stars = 500,
			},
			[5] = { -- Aurora: a clear starry night with moving curtains of light
				time = 0, ambient = c(70, 125, 115), tint = c(215, 255, 240), rich = 0.2, stars = 5000, sun = 0,
			},
			[6] = { -- Sunny: deep blue with big white clouds
				time = 13.5, air = c(190, 222, 255), far = c(90, 140, 220), density = 0.26, haze = 0.3, glare = 0.3,
				cloud = c(255, 255, 255), cover = 0.55, thick = 0.22, sun = 16, ambient = c(150, 165, 185),
				tint = c(255, 250, 240), rich = 0.3, stars = 0,
			},
			[7] = { -- Sunrise: peach horizon under a cool blue
				time = 6.35, air = c(255, 200, 155), far = c(115, 140, 215), density = 0.33, haze = 2.2, glare = 1.1,
				cloud = c(255, 200, 185), cover = 0.52, thick = 0.26, sun = 26, ambient = c(140, 130, 160),
				tint = c(255, 240, 232), rich = 0.18, stars = 800,
			},
		}
		local look = looks[world.sky]
		world.clock = look.time
		sky.StarCount, sky.SunAngularSize = look.stars, look.sun
		if look.air then add("Atmosphere", {
			Color = look.air, Decay = look.far, Density = look.density, Haze = look.haze, Glare = look.glare,
			Offset = 0.2,
		}, Lighting) end
		if look.cloud then add("Clouds", {
			Name = "AdamsHubClouds", Color = look.cloud, Cover = look.cover, Density = look.thick,
		}, workspace.Terrain) end
		if world.sky == 5 then world.aurora = buildAurora(add) end
		set(Lighting, "OutdoorAmbient", look.ambient)
		add("ColorCorrectionEffect", { TintColor = look.tint, Saturation = look.rich, Contrast = 0.05 }, Lighting)
		-- Realistic and Bright already bring their own glow
		if world.graphics == 1 then
			add("BloomEffect", { Intensity = 0.55, Size = 28, Threshold = 1.6 }, Lighting)
			add("SunRaysEffect", { Intensity = 0.15, Spread = 0.9 }, Lighting)
		end
	end
	add("Sky", sky, Lighting)
	set(Lighting, "ClockTime", world.clock)
end

local function setGraphics(index)
	if index == world.graphics then return end
	world.graphics = index
	if boostWatch then boostWatch:Disconnect(); boostWatch = nil end
	boostChanges.undo()
	applyLighting()
	if index == 4 then
		for _, object in ipairs(workspace:GetDescendants()) do boost(object) end
		boostChanges.set(workspace.Terrain, "WaterWaveSize", 0)
		boostChanges.set(workspace.Terrain, "WaterReflectance", 0)
		boostWatch = workspace.DescendantAdded:Connect(boost)
	end
end

local function restoreWorld()
	setGraphics(1)
	world.sky = 1
	applyLighting()
end

connect(RunService.Heartbeat, function()
	-- Some games keep moving the time of day, so hold it
	if world.clock then Lighting.ClockTime = world.clock end
	if world.aurora then world.aurora() end
end)
gui.Destroying:Connect(restoreWorld)

-- A row of choices where one is lit
local function picker(frame, names, perRow, y, choose)
	local chips = {}
	local function paint(chosen)
		for index, chip in ipairs(chips) do chip.BackgroundColor3 = index == chosen and THEME.Accent or THEME.Background end
	end
	for index, name in ipairs(names) do
		local column, line = (index - 1) % perRow, (index - 1) // perRow
		chips[index] = button({
			Name = "pick" .. name, Text = name, BackgroundColor3 = THEME.Background,
			Position = UDim2.new(column / perRow, column == 0 and 12 or 4, 0, y + line * 34),
			Size = UDim2.new(1 / perRow, -12, 0, 30),
		}, frame)
		connect(chips[index].Activated, function()
			paint(index)
			choose(index)
		end)
	end
	paint(1)
	return paint
end

---------------------------------------------------------------- Visuals
do
	local page = addTab("Visuals", 2)
	local show = { chams = false, skeleton = false, tracers = false, tags = false, radar = false, aura = false, wings = false, halo = false }
	local PURPLE = Color3.fromRGB(150, 90, 255)
	local colors = { chams = PURPLE, skeleton = PURPLE, tracers = PURPLE, tags = PURPLE, radar = PURPLE, aura = PURPLE, wings = PURPLE, halo = PURPLE }
	-- The number of the chosen style chip for each feature
	local style = { chams = 2, skeleton = 2, tracers = 1, tags = 2, radar = 2, aura = 1, wings = 2, halo = 2 }
	local BONES = {
		{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
		{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
		{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
		{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
		{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
		-- R6
		{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
		{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
	}
	local tracerGui = create("ScreenGui", {
		Name = "AdamsHubTracers", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 7,
	}, playerGui)
	local marks = {} -- [player] = their highlight, skeleton lines and tracer

	local function clear(other)
		local mark = marks[other]
		if not mark then return end
		if mark.highlight then mark.highlight:Destroy() end
		if mark.tracer then mark.tracer:Destroy() end
		for _, line in pairs(mark.bones) do line:Destroy() end
		if mark.tag then mark.tag:Destroy() end
		if mark.dot then mark.dot:Destroy() end
		marks[other] = nil
	end

	local RADAR, REACH = 160, 150 -- pixels across, studs from the middle to the edge
	local radar = create("Frame", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 158), Size = UDim2.fromOffset(RADAR, RADAR),
		BackgroundColor3 = THEME.Background, BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false,
	}, gui)
	create("UICorner", { CornerRadius = UDim.new(1, 0) }, radar)
	create("UIStroke", { Color = THEME.Accent, Thickness = 2 }, radar)
	local me = create("Frame", { -- you are the white dot
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
	}, radar)
	corner(me, 4)

	local function makeTag()
		local tag = create("BillboardGui", {
			Size = UDim2.fromOffset(180, 30), StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0), AlwaysOnTop = true,
		}, gui)
		local text = label({
			Text = "", TextSize = 13, Size = UDim2.new(1, 0, 0, 18), TextStrokeTransparency = 0.4,
		}, tag)
		local back = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 21), Size = UDim2.fromOffset(80, 5),
			BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0,
		}, tag)
		local health = create("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, back)
		return tag, text, health
	end

	-- Your own aura. It is made on your screen, so other players do not see it
	local aura -- the parts of the aura that is on right now
	local function removeAura()
		if not aura then return end
		for _, piece in ipairs(aura.pieces) do piece:Destroy() end
		aura = nil
	end

	local function updateAura()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not (show.aura and root) then
			removeAura()
			return
		end
		local color, kind = colors.aura, style.aura
		if not (aura and aura.root == root and aura.kind == kind and aura.color == color
			and aura.pieces[1].Parent) then
			removeAura()
			aura = { root = root, kind = kind, color = color, pieces = {} }
			local light = create("PointLight", { Color = color, Range = 12, Brightness = 2 }, root)
			table.insert(aura.pieces, light)
			if kind == 3 then
				for index = 1, 2 do
					local ring = create("CylinderHandleAdornment", {
						Adornee = root, Color3 = color, Height = 0.12, Transparency = 0.2,
					}, gui)
					table.insert(aura.pieces, ring)
				end
			else
				local flames = kind == 2
				local emitter = create("ParticleEmitter", {
					Texture = flames and "rbxasset://textures/particles/fire_main.dds"
						or "rbxasset://textures/particles/sparkles_main.dds",
					Color = ColorSequence.new(color), LightEmission = 1, LockedToPart = true,
					Rate = flames and 60 or 35, Lifetime = NumberRange.new(0.6, 1.1),
					Speed = NumberRange.new(flames and 1 or 2), SpreadAngle = Vector2.new(180, 180),
					Acceleration = Vector3.new(0, flames and 8 or 1, 0),
					Size = NumberSequence.new(flames and 2.2 or 0.7, 0),
					Transparency = NumberSequence.new(flames and 0.35 or 0, 1),
					Shape = Enum.ParticleEmitterShape.Sphere,
				}, root)
				table.insert(aura.pieces, emitter)
			end
		end
		if kind == 3 then
			-- Two rings that rise and fall around you
			for index = 2, 3 do
				local ring = aura.pieces[index]
				local wave = math.sin(os.clock() * 2 + index * math.pi)
				ring.Radius, ring.InnerRadius = 3, 2.75
				ring.CFrame = CFrame.new(0, wave * 2.5, 0) * CFrame.Angles(math.rad(90), 0, 0)
			end
		end
	end

	-- Wings and halo, made from glowing parts. Only you see them
	local worn = {}
	local function takeOff(key)
		if not worn[key] then return end
		for _, piece in ipairs(worn[key].pieces) do piece.part:Destroy() end
		worn[key] = nil
	end
	local function piece(list, base, size, offset, color, side, pivot)
		local part = create("Part", {
			Name = "AdamsHubCosmetic", Size = size, Color = color, Material = Enum.Material.Neon,
			CanCollide = false, CanQuery = false, CanTouch = false, Massless = true, CastShadow = false,
			CFrame = base.CFrame * offset,
		})
		local weld = create("Weld", { Part0 = base, Part1 = part, C0 = offset }, part)
		part.Parent = base.Parent
		table.insert(list, { part = part, weld = weld, offset = offset, side = side, pivot = pivot })
	end
	local function updateCosmetics()
		local character = player.Character
		for _, key in ipairs({ "wings", "halo" }) do
			local base = character and (key == "halo" and character:FindFirstChild("Head")
				or key == "wings" and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")))
			if not (show[key] and base) then
				takeOff(key)
				continue
			end
			local item = worn[key]
			if not (item and item.base == base and item.color == colors[key] and item.size == style[key]
				and item.pieces[1].part.Parent) then
				takeOff(key)
				item = { base = base, color = colors[key], size = style[key], pieces = {} }
				worn[key] = item
				local big = ({ 0.7, 1, 1.4 })[style[key]]
				if key == "halo" then
					local radius = 0.8 * big
					for index = 1, 20 do
						local angle = index / 20 * math.pi * 2
						piece(item.pieces, base, Vector3.new(radius * 0.34, 0.12, 0.12),
							CFrame.new(math.cos(angle) * radius, base.Size.Y / 2 + 0.7, math.sin(angle) * radius)
								* CFrame.Angles(0, -angle + math.pi / 2, 0), colors[key])
					end
				else
					for _, side in ipairs({ -1, 1 }) do
						local pivot = CFrame.new(side * 0.4, 0.4, base.Size.Z / 2 + 0.15)
						for feather = 1, 6 do
							local length = (4.2 - feather * 0.4) * big
							local offset = pivot * CFrame.Angles(0, 0, side * math.rad(50 - feather * 17))
								* CFrame.new(side * length / 2, 0, feather * 0.02)
							piece(item.pieces, base, Vector3.new(length, 0.35 * big, 0.12), offset, colors[key], side, pivot)
						end
					end
				end
			end
			if key == "wings" then
				local flap = math.sin(os.clock() * 3) * 0.3
				for _, entry in ipairs(item.pieces) do
					entry.weld.C0 = entry.pivot * CFrame.Angles(0, -entry.side * (0.35 + flap), 0)
						* entry.pivot:Inverse() * entry.offset
				end
			end
		end
	end

	local function update()
		updateAura()
		updateCosmetics()
		local camera = workspace.CurrentCamera
		if not camera then return end
		for _, other in ipairs(Players:GetPlayers()) do
			local character = other ~= player and other.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if not (root and humanoid and humanoid.Health > 0) then
				clear(other)
				continue
			end
			local mark = marks[other]
			if mark and mark.character ~= character then
				clear(other)
				mark = nil
			end
			if not mark then
				mark = { character = character, bones = {} }
				marks[other] = mark
			end

			if show.chams then
				if not (mark.highlight and mark.highlight.Parent) then
					mark.highlight = create("Highlight", {
						Adornee = character, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
					}, gui)
				end
				mark.highlight.FillColor, mark.highlight.OutlineColor = colors.chams, colors.chams
				mark.highlight.FillTransparency = ({ 0.75, 0.45, 0.1 })[style.chams]
			elseif mark.highlight then
				mark.highlight:Destroy()
				mark.highlight = nil
			end

			for index, bone in ipairs(BONES) do
				local a, b = character:FindFirstChild(bone[1]), character:FindFirstChild(bone[2])
				local line = mark.bones[index]
				if show.skeleton and a and b then
					if not line then
						line = create("LineHandleAdornment", {
							Adornee = workspace.Terrain, AlwaysOnTop = true, ZIndex = 5,
						}, gui)
						mark.bones[index] = line
					end
					line.Color3, line.Visible = colors.skeleton, true
					line.Thickness = ({ 1, 3, 6 })[style.skeleton]
					line.CFrame = CFrame.lookAt(a.Position, b.Position)
					line.Length = (b.Position - a.Position).Magnitude
				elseif line then
					line.Visible = false
				end
			end

			local mine = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local head = character:FindFirstChild("Head") or root
			if show.tags then
				if not mark.tag then mark.tag, mark.text, mark.health = makeTag() end
				local away = mine and math.floor((mine.Position - root.Position).Magnitude) or 0
				local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
				mark.tag.Adornee = head
				mark.text.Text, mark.text.TextColor3 = other.DisplayName .. " [" .. away .. "]", colors.tags
				mark.text.TextSize = ({ 11, 13, 16 })[style.tags]
				mark.health.Size = UDim2.fromScale(ratio, 1)
				mark.health.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 120), ratio)
			elseif mark.tag then
				mark.tag:Destroy()
				mark.tag = nil
			end

			if show.radar and mine then
				if not mark.dot then
					mark.dot = create("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(9, 9), BorderSizePixel = 0,
					}, radar)
					corner(mark.dot, 5)
				end
				-- Up on the radar is the way your camera faces
				local look = camera.CFrame.LookVector
				local flat = Vector2.new(look.X, look.Z)
				flat = flat.Magnitude > 0.001 and flat.Unit or Vector2.new(0, -1)
				local dx, dz = root.Position.X - mine.Position.X, root.Position.Z - mine.Position.Z
				local spot = Vector2.new(dz * flat.X - dx * flat.Y, -(dx * flat.X + dz * flat.Y)) / REACH
				if spot.Magnitude > 1 then spot = spot.Unit end
				mark.dot.Position = UDim2.fromScale(0.5 + spot.X * 0.46, 0.5 + spot.Y * 0.46)
				mark.dot.BackgroundColor3 = colors.radar
			elseif mark.dot then
				mark.dot:Destroy()
				mark.dot = nil
			end

			local point = camera:WorldToViewportPoint(root.Position)
			if show.tracers and point.Z > 0 then
				if not mark.tracer then
					mark.tracer = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0 }, tracerGui)
				end
				local height = camera.ViewportSize.Y * ({ 1, 0.5, 0 })[style.tracers]
				local from = Vector2.new(camera.ViewportSize.X / 2, height)
				local offset = Vector2.new(point.X, point.Y) - from
				local middle = from + offset / 2
				mark.tracer.Position = UDim2.fromOffset(middle.X, middle.Y)
				mark.tracer.Size = UDim2.fromOffset(offset.Magnitude, 2)
				mark.tracer.Rotation = math.deg(math.atan2(offset.Y, offset.X))
				mark.tracer.BackgroundColor3, mark.tracer.Visible = colors.tracers, true
			elseif mark.tracer then
				mark.tracer.Visible = false
			end
		end
	end

	local loop
	local function refresh()
		radar.Visible = show.radar
		updateAura()
		updateCosmetics()
		if show.chams or show.skeleton or show.tracers or show.tags or show.radar or show.aura
			or show.wings or show.halo then
			if not loop then loop = RunService.RenderStepped:Connect(update) end
		else
			if loop then loop:Disconnect(); loop = nil end
			for other in pairs(marks) do clear(other) end
		end
	end
	connect(Players.PlayerRemoving, clear)

	-- Compact cards: click a name to open its colors and style
	local COLORS = {
		PURPLE, Color3.fromRGB(255, 60, 90), Color3.fromRGB(60, 255, 130),
		Color3.fromRGB(60, 190, 255), Color3.fromRGB(255, 200, 40), Color3.fromRGB(255, 80, 200),
	}
	local CLOSED, OPEN = 46, 128
	local opened = nil -- only one card is open at a time

	local function setOpen(panel, value)
		tween(panel.frame, 0.2, { Size = UDim2.new(1, 0, 0, value and OPEN or CLOSED) })
		panel.arrow.Text = value and "▲" or "▼"
	end

	local function section(order, text)
		label({
			Text = text, TextSize = 11, TextColor3 = THEME.Muted, LayoutOrder = order,
			TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 16),
		}, page)
	end

	local function feature(order, key, name, styleName, choices)
		local frame = card(order, CLOSED, page)
		frame.ClipsDescendants = true
		local header = create("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, CLOSED) }, frame)
		words(frame, name, 14, 14, 14, -110, 18)
		local arrow = label({
			Text = "▼", TextSize = 10, TextColor3 = THEME.Muted,
			Position = UDim2.new(1, -90, 0, 0), Size = UDim2.fromOffset(20, CLOSED),
		}, frame)
		-- The small dot shows this feature's color while the card is closed
		local swatch = create("Frame", {
			Position = UDim2.new(1, -106, 0, 18), Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = colors[key], BorderSizePixel = 0,
		}, frame)
		corner(swatch, 5)
		swatch:SetAttribute("Swatch", true)

		local switch = button({
			Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12),
			Size = UDim2.fromOffset(44, 22), BackgroundColor3 = THEME.Background, ZIndex = 2,
		}, frame)
		switch:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		local knob = create("Frame", {
			Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2,
		}, switch)
		corner(knob, 8)
		local function flip()
			show[key] = not show[key]
			tween(knob, 0.15, { Position = UDim2.fromOffset(show[key] and 25 or 3, 3) })
			tween(switch, 0.15, { BackgroundColor3 = show[key] and colors[key] or THEME.Background })
			refresh()
		end
		connect(switch.Activated, flip)
		table.insert(hub.switches, { name = name, flip = flip, isOn = function() return show[key] == true end })

		local panel = { frame = frame, arrow = arrow }
		connect(header.Activated, function()
			local opening = opened ~= panel
			if opened then setOpen(opened, false) end
			opened = opening and panel or nil
			if opening then setOpen(panel, true) end
		end)

		-- Color circles
		words(frame, "Color", 11, 14, 56, 0, 14, THEME.Muted).Size = UDim2.fromOffset(50, 14)
		local rings = {}
		for index, choice in ipairs(COLORS) do
			local dot = create("TextButton", {
				Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = choice,
				Position = UDim2.fromOffset(70 + (index - 1) * 32, 52), Size = UDim2.fromOffset(22, 22),
			}, frame)
			corner(dot, 11)
			dot:SetAttribute("Swatch", true)
			rings[index] = create("UIStroke", {
				Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = index == 1 and 0 or 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}, dot)
			connect(dot.Activated, function()
				colors[key], swatch.BackgroundColor3 = choice, choice
				if show[key] then switch.BackgroundColor3 = choice end
				for i, ring in ipairs(rings) do ring.Transparency = i == index and 0 or 1 end
			end)
		end
		table.insert(hub.values, {
			get = function() return colors[key] end,
			set = function(value)
				colors[key], swatch.BackgroundColor3 = value, value
				if show[key] then switch.BackgroundColor3 = value end
				for i, ring in ipairs(rings) do ring.Transparency = COLORS[i] == value and 0 or 1 end
			end,
		})

		-- Style chips
		words(frame, styleName, 11, 14, 96, 0, 14, THEME.Muted).Size = UDim2.fromOffset(50, 14)
		local chips = {}
		local function paintChips()
			for index, chip in ipairs(chips) do
				chip.BackgroundColor3 = index == style[key] and THEME.Accent or THEME.Background
			end
		end
		for index, choice in ipairs(choices) do
			chips[index] = button({
				Text = choice, Position = UDim2.fromOffset(70 + (index - 1) * 76, 90),
				Size = UDim2.fromOffset(70, 26), BackgroundColor3 = THEME.Background,
			}, frame)
			connect(chips[index].Activated, function()
				style[key] = index
				paintChips()
				if key == "radar" then
					local size = ({ 120, 160, 220 })[index]
					radar.Size = UDim2.fromOffset(size, size)
				end
			end)
		end
		paintChips()
		table.insert(hub.values, {
			get = function() return style[key] end,
			set = function(value)
				style[key] = value
				paintChips()
				if key == "radar" then
					local size = ({ 120, 160, 220 })[value]
					radar.Size = UDim2.fromOffset(size, size)
				end
			end,
		})
	end

	section(1, "PLAYER ESP")
	feature(2, "chams", "Chams", "Fill", { "Light", "Medium", "Solid" })
	feature(3, "skeleton", "Skeleton", "Lines", { "Thin", "Medium", "Thick" })
	feature(4, "tags", "Name Tags", "Text", { "Small", "Medium", "Large" })
	section(5, "TRACKING")
	feature(6, "tracers", "Line Tracers", "From", { "Bottom", "Center", "Top" })
	feature(7, "radar", "Radar", "Size", { "Small", "Medium", "Large" })
	section(8, "YOUR CHARACTER")
	feature(9, "aura", "Aura", "Style", { "Sparkle", "Flames", "Rings" })
	section(20, "COSMETICS")
	feature(21, "wings", "Wings", "Size", { "Small", "Medium", "Large" })
	feature(22, "halo", "Halo", "Size", { "Small", "Medium", "Large" })
	gui.Destroying:Connect(function()
		takeOff("wings")
		takeOff("halo")
	end)

	-- Keystroke display
	do
		local shown = false
		local pad = create("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -14), Size = UDim2.fromOffset(128, 126),
			BackgroundTransparency = 1, Visible = false,
		}, gui)
		local caps = {}
		for _, entry in ipairs({
			{ "W", 44, 0, 40 }, { "A", 0, 44, 40 }, { "S", 44, 44, 40 }, { "D", 88, 44, 40 }, { "Space", 0, 88, 128 },
		}) do
			local cap = label({ Text = entry[1], Position = UDim2.fromOffset(entry[2], entry[3]),
				Size = UDim2.fromOffset(entry[4], 38) }, pad)
			cap.BackgroundColor3, cap.BackgroundTransparency = THEME.Background, 0.2
			corner(cap)
			caps[entry[1]] = cap
		end
		connect(RunService.RenderStepped, function()
			if not shown then return end
			local typing = UserInputService:GetFocusedTextBox() ~= nil
			for name, cap in pairs(caps) do
				local down = not typing and UserInputService:IsKeyDown(Enum.KeyCode[name])
				cap.BackgroundColor3 = down and THEME.Accent or THEME.Background
			end
		end)
		local frame = card(23, 46, page)
		words(frame, "Keystrokes", 14, 14, 14, -90, 18)
		local switch = button({
			Name = "KeysSwitch", Text = "Off", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9),
			Size = UDim2.fromOffset(56, 28), BackgroundColor3 = THEME.Background,
		}, frame)
		local function flip()
			shown = not shown
			pad.Visible = shown
			switch.Text = shown and "On" or "Off"
			switch.BackgroundColor3 = shown and THEME.Accent or THEME.Background
		end
		connect(switch.Activated, flip)
		table.insert(hub.switches, { name = "Keystrokes", flip = flip, isOn = function() return shown end })
	end

	-- First or third person
	do
		local before = { mode = player.CameraMode, low = player.CameraMinZoomDistance, high = player.CameraMaxZoomDistance }
		local chosen = 1
		local function choose(index)
			chosen = index
			player.CameraMode = before.mode
			player.CameraMaxZoomDistance = before.high
			player.CameraMinZoomDistance = before.low
			if index == 2 then
				player.CameraMode = Enum.CameraMode.LockFirstPerson
			elseif index == 3 then
				player.CameraMode = Enum.CameraMode.Classic
				player.CameraMaxZoomDistance = math.max(before.high, 12)
				player.CameraMinZoomDistance = 12
			end
		end
		local frame = card(24, 74, page)
		words(frame, "CAMERA", 11, 14, 10, -28, 14, THEME.Muted)
		local paint = picker(frame, { "Normal", "First Person", "Third Person" }, 3, 32, choose)
		table.insert(hub.values, { get = function() return chosen end, set = function(value) paint(value); choose(value) end })
		table.insert(hub.panic, function() paint(1); choose(1) end)
		gui.Destroying:Connect(function() choose(1) end)
	end

	section(10, "WORLD")

	-- X-Ray makes the map see-through. Players stay solid to your eyes
	do
		local xray, watch = false, nil
		local faded = {}
		local function fade(object)
			if not object:IsA("BasePart") or object:IsA("Terrain") then return end
			local model = object:FindFirstAncestorOfClass("Model")
			while model do
				if model:FindFirstChildOfClass("Humanoid") then return end
				model = model:FindFirstAncestorOfClass("Model")
			end
			faded[object] = true
			object.LocalTransparencyModifier = 0.7
		end
		local frame = card(11, 46, page)
		words(frame, "X-Ray", 14, 14, 14, -90, 18)
		local switch = button({
			Name = "xray", Text = "Off", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9),
			Size = UDim2.fromOffset(56, 28), BackgroundColor3 = THEME.Background,
		}, frame)
		local function flip()
			xray = not xray
			switch.Text = xray and "On" or "Off"
			switch.BackgroundColor3 = xray and GLOW_A or THEME.Background
			if xray then
				for _, object in ipairs(workspace:GetDescendants()) do fade(object) end
				watch = workspace.DescendantAdded:Connect(fade)
			else
				if watch then watch:Disconnect(); watch = nil end
				for object in pairs(faded) do object.LocalTransparencyModifier = 0 end
				table.clear(faded)
			end
		end
		connect(switch.Activated, flip)
		table.insert(hub.switches, { name = "X-Ray", flip = flip, isOn = function() return xray end })
		gui.Destroying:Connect(function()
			if xray then flip() end
		end)
	end

	local skyCard = card(12, 136, page)
	words(skyCard, "SKY", 11, 14, 10, -28, 14, THEME.Muted)
	local function setSky(index)
		world.sky = index
		applyLighting()
	end
	local paintSky = picker(skyCard, { "Default", "Galaxy", "Night", "Sunset", "Aurora", "Sunny", "Sunrise" }, 3, 30, setSky)
	table.insert(hub.values, {
		get = function() return world.sky end,
		set = function(value) paintSky(value); setSky(value) end,
	})
	table.insert(hub.panic, function() paintSky(1); setSky(1) end)

	gui.Destroying:Connect(function()
		if loop then loop:Disconnect() end
		for other in pairs(marks) do clear(other) end
		removeAura()
		tracerGui:Destroy()
	end)
end

---------------------------------------------------------------- Player Features
do
	local page = addTab("Player Features", 3)
	local combat = addTab("Combat", 4)
	local IN_COMBAT = {
		aim = true, aimcircle = true, autoattack = true, autododge = true, lifesteal = true, firehits = true,
		freezehits = true, slam = true, fireball = true, laser = true, shield = true, numbers = true, streaks = true,
	}
	local on = {
		speed = false, noclip = false, fly = false, antifling = false, infjump = false, superjump = false,
		clicktp = false, dash = false, climb = false, airwalk = false, antiragdoll = false, bhop = false, aim = false,
	}
	local jumpPower, dashUntil = 120, 0
	local circleSize = 120 -- aimbot circle radius in pixels
	local walkSpeed, flySpeed = 20, 60
	local switched = {} -- what to do when a switch changes

	local function feature(order, key, name, hint)
		local frame = card(order, 58, IN_COMBAT[key] and combat or page)
		words(frame, name, 14, 14, 11, -90, 18)
		words(frame, hint, 11, 14, 32, -90, 14, THEME.Muted)
		local switch = button({
			Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 18),
			Size = UDim2.fromOffset(44, 22), BackgroundColor3 = THEME.Background,
		}, frame)
		switch.Name = key
		switch:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		local knob = create("Frame", {
			Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		}, switch)
		corner(knob, 8)
		local function flip()
			on[key] = not on[key]
			tween(knob, 0.15, { Position = UDim2.fromOffset(on[key] and 25 or 3, 3) })
			tween(switch, 0.15, { BackgroundColor3 = on[key] and GLOW_A or THEME.Background })
			if switched[key] then switched[key](on[key]) end
		end
		connect(switch.Activated, flip)
		table.insert(hub.switches, { name = name, flip = flip, isOn = function() return on[key] end })
		return frame
	end

	local function slider(frame, lowest, highest, start, changed)
		frame.Size = UDim2.new(1, 0, 0, 92)
		local number = words(frame, tostring(start), 14, 0, 11, 0, 18)
		number.Position, number.Size = UDim2.new(1, -120, 0, 20), UDim2.fromOffset(48, 18)
		number.TextXAlignment, number.Font = Enum.TextXAlignment.Right, Enum.Font.Code
		local track = create("TextButton", {
			Name = "Slider", Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, 58), Size = UDim2.new(1, -36, 0, 24),
		}, frame)
		local bar = create("Frame", {
			Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
		}, track)
		corner(bar, 3)
		local alpha = (start - lowest) / (highest - lowest)
		local fill = create("Frame", {
			Size = UDim2.fromScale(alpha, 1), BackgroundColor3 = GLOW_A, BorderSizePixel = 0,
		}, bar)
		corner(fill, 3)
		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(alpha, 0.5), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		}, track)
		corner(knob, 8)

		local current = start
		local function show(value)
			current = value
			local part = (value - lowest) / (highest - lowest)
			number.Text = tostring(value)
			fill.Size, knob.Position = UDim2.fromScale(part, 1), UDim2.fromScale(part, 0.5)
			changed(value)
		end
		local function set(x)
			local part = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			show(math.floor(lowest + (highest - lowest) * part + 0.5))
		end
		table.insert(hub.values, { get = function() return current end, set = show })
		local holding
		connect(track.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = input
				(frame.Parent :: ScrollingFrame).ScrollingEnabled = false
				set(input.Position.X)
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if holding and (input == holding or input.UserInputType == Enum.UserInputType.MouseMovement) then
				set(input.Position.X)
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if holding and (input == holding or input.UserInputType == Enum.UserInputType.MouseButton1) then
				holding = nil
				(frame.Parent :: ScrollingFrame).ScrollingEnabled = true
			end
		end)
		return function(value) show(math.clamp(value, lowest, highest)) end
	end

	local function myParts()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		return character, root, humanoid
	end

	-- Normal or CFrame. CFrame moves your character's position directly, a little each frame
	local byCFrame = { speed = false, fly = false }
	local function modes(frame, key)
		frame.Size = UDim2.new(1, 0, 0, 126)
		words(frame, "Mode", 11, 14, 94, 0, 14, THEME.Muted).Size = UDim2.fromOffset(40, 14)
		local chips = {}
		local function paint()
			for index, chip in ipairs(chips) do
				chip.BackgroundColor3 = (index == 2) == byCFrame[key] and THEME.Accent or THEME.Background
			end
		end
		for index, text in ipairs({ "Normal", "CFrame" }) do
			chips[index] = button({
				Name = key .. text, Text = text, BackgroundColor3 = THEME.Background,
				Position = UDim2.fromOffset(64 + (index - 1) * 96, 88), Size = UDim2.fromOffset(90, 26),
			}, frame)
			connect(chips[index].Activated, function()
				byCFrame[key] = index == 2
				paint()
			end)
		end
		paint()
		table.insert(hub.values, {
			get = function() return byCFrame[key] end,
			set = function(value)
				byCFrame[key] = value
				paint()
			end,
		})
	end

	-- Speed
	local speedCard = feature(1, "speed", "Speed", "Run faster, from 20 up to 180")
	hub.numbers.speed = slider(speedCard, 20, 180, walkSpeed, function(value)
		walkSpeed = value
	end)
	modes(speedCard, "speed")
	local normal -- your humanoid and the speed it had before
	local function restoreSpeed()
		if normal then normal.humanoid.WalkSpeed = normal.speed end
		normal = nil
	end
	switched.speed = function(value)
		if not value then restoreSpeed() end
	end

	-- Noclip and anti fling both switch collisions off, and remember what to switch back
	local function passThrough(character, changed)
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") and part.CanCollide then
				changed[part] = true
				part.CanCollide = false
			end
		end
	end
	local function solidAgain(changed)
		for part in pairs(changed) do part.CanCollide = true end
		table.clear(changed)
	end

	local mineChanged, othersChanged = {}, {}
	feature(2, "noclip", "No Clip", "Walk through walls")
	switched.noclip = function(value)
		if not value then solidAgain(mineChanged) end
	end

	-- Fly
	local flyCard = feature(3, "fly", "Fly", "Move where you look. Space goes up, Ctrl or Q goes down")
	hub.numbers.flyspeed = slider(flyCard, 20, 180, flySpeed, function(value)
		flySpeed = value
	end)
	modes(flyCard, "fly")
	local flight -- the forces that hold you in the air
	local function land()
		if not flight then return end
		for _, force in ipairs(flight.forces) do force:Destroy() end
		if flight.humanoid.Parent then
			flight.humanoid.PlatformStand = false
			flight.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		flight = nil
	end
	switched.fly = function(value)
		if not value then land() end
	end

	local function steer(humanoid, camera)
		local look, right = camera.CFrame.LookVector, camera.CFrame.RightVector
		local forward, side, up = 0, 0, 0
		if not UserInputService:GetFocusedTextBox() then
			local function held(key) return UserInputService:IsKeyDown(Enum.KeyCode[key]) and 1 or 0 end
			forward, side = held("W") - held("S"), held("D") - held("A")
			up = held("Space") - math.max(held("LeftControl"), held("Q"))
		end
		if forward == 0 and side == 0 then
			-- Phones and controllers: turn the stick's direction into forward and sideways
			local move = humanoid.MoveDirection
			local flatLook, flatRight = Vector3.new(look.X, 0, look.Z), Vector3.new(right.X, 0, right.Z)
			if move.Magnitude > 0.1 and flatLook.Magnitude > 0.001 then
				forward, side = move:Dot(flatLook.Unit), move:Dot(flatRight.Unit)
			end
		end
		local direction = look * forward + right * side + Vector3.new(0, up, 0)
		if direction.Magnitude > 1 then direction = direction.Unit end
		return direction, look
	end

	local function updateFlight(delta)
		local _, root, humanoid = myParts()
		local camera = workspace.CurrentCamera
		if not (on.fly and root and humanoid and camera and humanoid.Health > 0) then
			land()
			return
		end
		local mode = byCFrame.fly
		if not (flight and flight.root == root and flight.byCFrame == mode
			and (mode or flight.velocity.Parent)) then
			land()
			flight = { root = root, humanoid = humanoid, byCFrame = mode, forces = {}, place = root.Position }
			if not mode then
				local attachment = create("Attachment", {}, root)
				flight.velocity = create("LinearVelocity", {
					Attachment0 = attachment, MaxForce = math.huge, VectorVelocity = Vector3.zero,
				}, root)
				flight.turn = create("AlignOrientation", {
					Attachment0 = attachment, Mode = Enum.OrientationAlignmentMode.OneAttachment,
					MaxTorque = math.huge, Responsiveness = 100,
				}, root)
				flight.forces = { flight.velocity, flight.turn, attachment }
			end
		end
		humanoid.PlatformStand = true
		local direction, look = steer(humanoid, camera)
		local flat = Vector3.new(look.X, 0, look.Z)
		if mode then
			-- If something else moved you a long way, carry on from there
			if (root.Position - flight.place).Magnitude > 20 then flight.place = root.Position end
			flight.place += direction * flySpeed * delta
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			if flat.Magnitude > 0.001 then
				root.CFrame = CFrame.lookAt(flight.place, flight.place + flat)
			end
		else
			flight.velocity.VectorVelocity = direction * flySpeed
			if flat.Magnitude > 0.001 then flight.turn.CFrame = CFrame.lookAt(Vector3.zero, flat) end
		end
	end

	-- Ragdoll and tripping stay off while either protection is on
	local function setSturdy()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		local allowed = not (on.antiragdoll or on.antifling)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, allowed)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, allowed)
	end

	-- Anti fling: pass through players, remove pushing forces and undo sudden launches
	feature(4, "antifling", "Anti Fling", "Blocks player bumps, launches, spins and pushing forces")
	local safe -- where you last were while moving normally
	switched.antifling = function(value)
		safe = nil
		setSturdy()
		if not value then solidAgain(othersChanged) end
	end

	local FORCES = {
		BodyVelocity = true, BodyAngularVelocity = true, BodyForce = true, BodyThrust = true, BodyPosition = true,
		BodyGyro = true, RocketPropulsion = true, LinearVelocity = true, AngularVelocity = true,
		VectorForce = true, Torque = true, LineForce = true,
	}

	local function stopFling()
		local character, root, humanoid = myParts()
		if not (on.antifling and root and humanoid) then return end

		-- Forces put on your body by something else
		for _, object in ipairs(character:GetDescendants()) do
			if FORCES[object.ClassName] and not (flight and table.find(flight.forces, object)) then
				object:Destroy()
			end
		end

		-- The limits follow your own speed settings, so your features do not set it off
		local fastest = math.max(humanoid.WalkSpeed, on.fly and flySpeed or 0, on.speed and walkSpeed or 0)
		local sideLimit = os.clock() < dashUntil and 250 or fastest + 60
		local upLimit = math.max(120, on.superjump and jumpPower + 40 or 0, on.fly and flySpeed + 40 or 0)

		local velocity = root.AssemblyLinearVelocity
		local sideways = math.sqrt(velocity.X ^ 2 + velocity.Z ^ 2)
		local spin = root.AssemblyAngularVelocity.Magnitude
		if sideways > sideLimit or velocity.Y > upLimit or spin > 20 then
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			if safe and safe.root == root and os.clock() - safe.time < 2 then root.CFrame = safe.place end
		elseif math.abs(velocity.Y) < 60 and spin < 10 then
			safe = { root = root, place = root.CFrame, time = os.clock() }
		end
	end

	-- Pick a player, then teleport to them or lie down on their head
	local target, laying = nil, false
	local layChanged = {}
	local targets = card(0, 124, page)
	words(targets, "PICK A PLAYER", 11, 14, 10, -28, 14, THEME.Muted)
	local function targetButton(name, text, position, size)
		return button({
			Name = name, Text = text, BackgroundColor3 = THEME.Background, Position = position, Size = size,
		}, targets)
	end
	local previousButton = targetButton("previousPlayer", "<", UDim2.fromOffset(14, 32), UDim2.fromOffset(34, 32))
	local nextButton = targetButton("nextPlayer", ">", UDim2.new(1, -48, 0, 32), UDim2.fromOffset(34, 32))
	local targetName = label({
		Text = "", TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(56, 32), Size = UDim2.new(1, -112, 0, 32),
	}, targets)
	local teleportButton = targetButton("teleportTo", "Teleport to Them", UDim2.fromOffset(14, 76), UDim2.new(0.5, -18, 0, 34))
	local layButton = targetButton("layOnHead", "Lay on Head: Off", UDim2.new(0.5, 4, 0, 76), UDim2.new(0.5, -18, 0, 34))

	local function others(leaving)
		local list = {}
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player and other ~= leaving then table.insert(list, other) end
		end
		table.sort(list, function(a, b) return a.Name < b.Name end)
		return list
	end
	local function showTarget()
		targetName.Text = target and (target.DisplayName .. "  (@" .. target.Name .. ")") or "No other players"
	end

	local function stopLaying()
		if not laying then return end
		laying = false
		layButton.Text, layButton.BackgroundColor3 = "Lay on Head: Off", THEME.Background
		solidAgain(layChanged)
		local _, root, humanoid = myParts()
		if root and humanoid then
			-- Stand back up just above where you were
			root.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
			humanoid.PlatformStand = false
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	local function cycle(step, leaving)
		local list = others(leaving)
		local index = table.find(list, target)
		if #list == 0 then
			target = nil
		elseif index then
			target = list[(index - 1 + step) % #list + 1]
		else
			target = list[1]
		end
		showTarget()
	end
	connect(previousButton.Activated, function() cycle(-1) end)
	connect(nextButton.Activated, function() cycle(1) end)
	connect(Players.PlayerAdded, function()
		if not target then cycle(0) end
	end)
	connect(Players.PlayerRemoving, function(leaving)
		if leaving == target then
			stopLaying()
			cycle(1, leaving)
		end
	end)
	cycle(0)

	local function theirParts()
		local character = target and target.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local head = character and character:FindFirstChild("Head") :: BasePart?
		return root, head
	end

	connect(teleportButton.Activated, function()
		stopLaying()
		local _, root = myParts()
		local theirs = theirParts()
		if not (root and theirs) then
			notify("Can't reach them. They may be too far away or respawning", Color3.fromRGB(255, 90, 120))
			return
		end
		-- Land a few studs behind them
		root.CFrame = theirs.CFrame * CFrame.new(0, 0, 4)
		root.AssemblyLinearVelocity = Vector3.zero
		if flight then flight.place = root.Position end
		safe = nil
	end)

	connect(layButton.Activated, function()
		if laying then
			stopLaying()
			return
		end
		local theirs, head = theirParts()
		if not (theirs and head) then
			notify("Can't reach them. They may be too far away or respawning", Color3.fromRGB(255, 90, 120))
			return
		end
		laying = true
		layButton.Text, layButton.BackgroundColor3 = "Lay on Head: On", THEME.Accent
	end)

	local function updateLay()
		local _, root, humanoid = myParts()
		local theirs, head = theirParts()
		if not (root and humanoid and humanoid.Health > 0 and theirs and head) then
			stopLaying()
			return
		end
		land() -- flying would fight with this
		humanoid.PlatformStand = true
		local top = head.Position + Vector3.new(0, head.Size.Y / 2 + 0.6, 0)
		local look = theirs.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.001 then flat = Vector3.new(0, 0, -1) end
		-- Tip your character onto its back
		root.CFrame = CFrame.lookAt(top, top + flat) * CFrame.Angles(math.rad(90), 0, 0)
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end

	-- Movement extras
	do
		local normalJump, platform, level, sturdy, nextJump = nil, nil, nil, nil, 0

		feature(5, "infjump", "Infinite Jump", "Jump again while you are in the air")
		connect(UserInputService.JumpRequest, function()
			local _, _, humanoid = myParts()
			if on.infjump and humanoid and humanoid.Health > 0 and os.clock() >= nextJump then
				nextJump = os.clock() + 0.2
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)

		local jumpCard = feature(6, "superjump", "Super Jump", "Jump much higher")
		hub.numbers.jump = slider(jumpCard, 50, 300, jumpPower, function(value) jumpPower = value end)
		local function restoreJump()
			if normalJump and normalJump.humanoid.Parent then
				normalJump.humanoid.UseJumpPower = normalJump.use
				normalJump.humanoid.JumpPower = normalJump.power
			end
			normalJump = nil
		end
		switched.superjump = function(value)
			if not value then restoreJump() end
		end

		feature(7, "clicktp", "Click TP", "Hold T and click where you want to go")
		local mouse = player:GetMouse()
		connect(UserInputService.InputBegan, function(input, processed)
			if processed or not on.clicktp or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
			if not UserInputService:IsKeyDown(Enum.KeyCode.T) then return end
			local _, root = myParts()
			if not (root and mouse.Target) then return end
			root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) * root.CFrame.Rotation
			root.AssemblyLinearVelocity = Vector3.zero
			if flight then flight.place = root.Position end
			safe, level = nil, nil
		end)

		feature(8, "dash", "Dash", "Press F for a quick burst forward")
		local dashDirection
		connect(UserInputService.InputBegan, function(input)
			if not on.dash or input.KeyCode ~= Enum.KeyCode.F or UserInputService:GetFocusedTextBox() then return end
			local _, root, humanoid = myParts()
			if not (root and humanoid) then return end
			local move = humanoid.MoveDirection
			local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
			if move.Magnitude < 0.1 and look.Magnitude < 0.1 then return end
			dashDirection = move.Magnitude > 0.1 and move.Unit or look.Unit
			dashUntil = os.clock() + 0.18
		end)

		feature(9, "climb", "Wall Climb", "Walk into a wall to go up it")

		feature(10, "airwalk", "Walk on Air", "Jump to go higher, hold Q to go down")
		local function removePlatform()
			if platform then platform:Destroy() end
			platform, level = nil, nil
		end
		switched.airwalk = function(value)
			if not value then removePlatform() end
		end

		-- Walks toward where your camera faces. Press S to stop
		feature(12, "autowalk", "Auto Walk", "Walks where your camera faces. Press S to stop")
		local function walkStep()
			if UserInputService:IsKeyDown(Enum.KeyCode.S) and not UserInputService:GetFocusedTextBox() then
				for _, entry in ipairs(hub.switches) do
					if entry.name == "Auto Walk" and entry.isOn() then entry.flip() end
				end
				return
			end
			player:Move(Vector3.new(0, 0, -1), true)
		end
		switched.autowalk = function(value)
			if value then
				-- Just after the normal controls, so this wins
				RunService:BindToRenderStep("AdamsHubWalk", Enum.RenderPriority.Input.Value + 1, walkStep)
			else
				RunService:UnbindFromRenderStep("AdamsHubWalk")
				player:Move(Vector3.zero, true)
			end
		end
		gui.Destroying:Connect(function()
			RunService:UnbindFromRenderStep("AdamsHubWalk")
		end)

		-- Bunny hop: jumps again only when you land, and each hop in a row is a bit faster
		feature(13, "bhop", "Bunny Hop", "Hold Space to keep hopping and build speed")
		local hops, nextHop = 0, 0
		connect(RunService.Heartbeat, function()
			local _, root, humanoid = myParts()
			if not (on.bhop and root and humanoid and humanoid.Health > 0) or on.fly or laying then
				hops = 0
				return
			end
			local typing = UserInputService:GetFocusedTextBox() ~= nil
			local holding = not typing and (UserInputService:IsKeyDown(Enum.KeyCode.Space) or humanoid.Jump)
			local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
			if not holding then
				if grounded then hops = 0 end
				return
			end
			if grounded and os.clock() >= nextHop then
				nextHop = os.clock() + 0.25
				hops = math.min(hops + 1, 10)
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			end
			local move = humanoid.MoveDirection
			if hops > 1 and move.Magnitude > 0.1 then
				local speed = humanoid.WalkSpeed * math.min(1 + 0.08 * (hops - 1), 1.7)
				root.AssemblyLinearVelocity = Vector3.new(move.X * speed, root.AssemblyLinearVelocity.Y, move.Z * speed)
			end
		end)

		-- Gun aim: picks the head nearest your mouse. Your gun script reads player.LockTarget
		feature(14, "aim", "Gun Auto Aim", "While holding a gun, locks the head nearest your mouse")
		do
			local RANGE = 150
			local old = player:FindFirstChild("LockTarget")
			if old then old:Destroy() end
			-- Your gun LocalScript reads this: player.LockTarget.Value
			local locked = create("ObjectValue", { Name = "LockTarget" }, player)
			local marker, turned

			local function release()
				locked.Value = nil
				if marker then marker:Destroy(); marker = nil end
				if turned then turned.AutoRotate = true; turned = nil end
			end

			local function nearest(from, camera)
				local mouse = UserInputService:GetMouseLocation()
				local best, bestAway = nil, math.huge
				for _, other in ipairs(Players:GetPlayers()) do
					local character = other ~= player and other.Character
					local root = character and (character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart"))
					local humanoid = character and character:FindFirstChildOfClass("Humanoid")
					if root and humanoid and humanoid.Health > 0 and (root.Position - from).Magnitude <= RANGE
						and not character:FindFirstChildOfClass("ForceField")
						and (player.Team == nil or other.Team ~= player.Team) then
						local point, visible = camera:WorldToViewportPoint(root.Position)
						local away = (Vector2.new(point.X, point.Y) - mouse).Magnitude
						if visible and away < bestAway and (not on.aimcircle or away <= circleSize) then
							-- No locking onto players behind walls
							local params = RaycastParams.new()
							params.FilterType = Enum.RaycastFilterType.Exclude
							params.FilterDescendantsInstances = { player.Character, character }
							local start = camera.CFrame.Position
							local wall = workspace:Raycast(start, root.Position - start, params)
							if not wall or wall.Instance.Transparency > 0.5 then best, bestAway = root, away end
						end
					end
				end
				return best
			end

			connect(RunService.Heartbeat, function()
				local _, root, humanoid = myParts()
				local camera = workspace.CurrentCamera
				if not ((on.aim or on.aimcircle) and root and humanoid and camera and humanoid.Health > 0)
					or on.fly or laying or humanoid.Sit
					or not player.Character:FindFirstChildOfClass("Tool") then
					release()
					return
				end
				local target_ = nearest(root.Position, camera)
				if not target_ then
					release()
					return
				end
				locked.Value = target_
				if not marker then
					marker = create("BillboardGui", {
						Size = UDim2.fromOffset(90, 24), AlwaysOnTop = true, StudsOffsetWorldSpace = Vector3.new(0, 4.5, 0),
					}, gui)
					label({
						Text = "▼ AIM", TextSize = 15, TextColor3 = Color3.fromRGB(255, 220, 60),
						Size = UDim2.fromScale(1, 1), TextStrokeTransparency = 0.4,
					}, marker)
				end
				marker.Adornee = target_
				local look = Vector3.new(target_.Position.X, root.Position.Y, target_.Position.Z)
				if (look - root.Position).Magnitude > 0.1 then
					humanoid.AutoRotate = false
					turned = humanoid
					root.CFrame = CFrame.lookAt(root.Position, look)
				end
			end)
			gui.Destroying:Connect(release)
		end

		feature(11, "antiragdoll", "Anti Ragdoll", "Stops you being knocked down")
		switched.antiragdoll = setSturdy

		connect(RunService.Heartbeat, function(delta)
			local character, root, humanoid = myParts()
			if not (character and root and humanoid and humanoid.Health > 0) then return end

			if humanoid ~= sturdy then -- a new character after respawning
				sturdy, level = humanoid, nil
				setSturdy()
			end

			if on.superjump then
				if not (normalJump and normalJump.humanoid == humanoid) then
					normalJump = { humanoid = humanoid, use = humanoid.UseJumpPower, power = humanoid.JumpPower }
				end
				humanoid.UseJumpPower, humanoid.JumpPower = true, jumpPower
			end

			if os.clock() < dashUntil and dashDirection then
				local current = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(dashDirection.X * 150, current.Y, dashDirection.Z * 150)
			elseif dashDirection then
				root.AssemblyLinearVelocity *= Vector3.new(0, 1, 0)
				dashDirection = nil
			end

			if on.climb and not on.fly and humanoid.MoveDirection.Magnitude > 0.1 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { character }
				local wall = workspace:Raycast(root.Position, humanoid.MoveDirection.Unit * 2.5, params)
				if wall and wall.Instance.CanCollide then
					local current = root.AssemblyLinearVelocity
					root.AssemblyLinearVelocity = Vector3.new(current.X, 30, current.Z)
				end
			end

			if on.airwalk and not on.fly and not laying then
				local height = humanoid.RigType == Enum.HumanoidRigType.R6 and 3 or humanoid.HipHeight + root.Size.Y / 2
				local feet = root.Position.Y - height
				if not level or feet > level + 0.5 then level = feet end
				if UserInputService:IsKeyDown(Enum.KeyCode.Q) and not UserInputService:GetFocusedTextBox() then
					level -= 30 * delta
				end
				if not (platform and platform.Parent) then
					platform = create("Part", {
						Name = "AdamsHubPlatform", Anchored = true, Transparency = 1, Size = Vector3.new(8, 1, 8),
					}, workspace)
				end
				platform.CFrame = CFrame.new(root.Position.X, level - 0.5, root.Position.Z)
			elseif platform then
				removePlatform()
			end

			if on.antiragdoll and not on.fly and not laying then
				if humanoid.PlatformStand then
					humanoid.PlatformStand = false
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
				for _, joint in ipairs(character:GetDescendants()) do
					if joint:IsA("Motor6D") and not joint.Enabled then joint.Enabled = true end
				end
			end
		end)

		gui.Destroying:Connect(function()
			on.infjump, on.superjump, on.clicktp, on.dash = false, false, false, false
			on.climb, on.airwalk, on.antiragdoll = false, false, false
			restoreJump()
			removePlatform()
			setSturdy()
		end)
	end

	table.insert(hub.panic, stopLaying)

	local function extras()
		feature(20, "sit", "Sit Anywhere", "Sit down where you are. Jump to get up")
		switched.sit = function(value)
			local _, _, humanoid = myParts()
			if humanoid then humanoid.Sit = value end
		end

		feature(21, "autoattack", "Auto Attack", "Swings or fires the tool you are holding")
		feature(22, "autododge", "Auto Dodge", "Hops aside when an enemy with a tool gets close")
		local orbitCard = feature(23, "orbit", "Orbit Player", "Circles the player picked at the top. Slider sets speed")
		local orbitSpeed = 5
		slider(orbitCard, 1, 20, orbitSpeed, function(value) orbitSpeed = value end)
		switched.orbit = function(value)
			if value and not target then notify("No player to orbit", Color3.fromRGB(255, 90, 120)) end
		end

		feature(24, "tpbehind", "Teleport Behind", "Press G to appear behind the picked player")
		connect(UserInputService.InputBegan, function(input)
			if not on.tpbehind or input.KeyCode ~= Enum.KeyCode.G or UserInputService:GetFocusedTextBox() then return end
			local _, root = myParts()
			local theirs = theirParts()
			if not (root and theirs) then
				notify("Can't reach them. Pick a player first", Color3.fromRGB(255, 90, 120))
				return
			end
			stopLaying()
			root.CFrame = theirs.CFrame * CFrame.new(0, 0, 4)
			root.AssemblyLinearVelocity = Vector3.zero
			if flight then flight.place = root.Position end
			safe = nil
		end)

		feature(25, "spin", "Spin", "Spins your character round and round")
		local spun -- the humanoid that had turning switched off
		local function stopSpin()
			if spun then spun.AutoRotate = true end
			spun = nil
		end
		switched.spin = function(value)
			if not value then stopSpin() end
		end

		local circleCard = feature(26, "aimcircle", "Aimbot Circle", "Hold a tool. Locks only onto heads inside the ring")
		hub.numbers.circle = slider(circleCard, 40, 300, circleSize, function(value) circleSize = value end)
		local ringGui = create("ScreenGui", {
			Name = "AdamsHubCircle", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 8,
		}, playerGui)
		local ring = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Visible = false,
		}, ringGui)
		create("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
		create("UIStroke", { Color = Color3.fromRGB(255, 220, 60), Thickness = 1.5 }, ring)
		connect(RunService.RenderStepped, function()
			ring.Visible = on.aimcircle == true
			if not ring.Visible then return end
			local mouse = UserInputService:GetMouseLocation()
			ring.Position = UDim2.fromOffset(mouse.X, mouse.Y)
			ring.Size = UDim2.fromOffset(circleSize * 2, circleSize * 2)
		end)

		local nextSwing, nextDodge, dodgeUntil, dodgeWay, angle = 0, 0, 0, nil, 0

		-- Someone on another team, holding a tool, within 10 studs
		local function threat(from)
			for _, other in ipairs(Players:GetPlayers()) do
				local character = other ~= player and other.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if root and humanoid and humanoid.Health > 0 and character:FindFirstChildOfClass("Tool")
					and (player.Team == nil or other.Team ~= player.Team) and (root.Position - from).Magnitude < 10 then
					return root
				end
			end
			return nil
		end

		connect(RunService.Heartbeat, function(delta)
			local character, root, humanoid = myParts()
			if not (character and root and humanoid and humanoid.Health > 0) then return end
			local now = os.clock()

			-- Jumping stands you up, so the switch follows
			if on.sit and not humanoid.Sit then
				for _, entry in ipairs(hub.switches) do
					if entry.name == "Sit Anywhere" then entry.flip() end
				end
			end

			if on.autoattack and now >= nextSwing then
				local tool = character:FindFirstChildOfClass("Tool")
				if tool then
					nextSwing = now + 0.3
					tool:Activate()
				end
			end

			if on.autododge and not on.fly and not laying and not on.orbit and now >= nextDodge then
				local enemy = threat(root.Position)
				if enemy then
					local away = (root.Position - enemy.Position) * Vector3.new(1, 0, 1)
					away = away.Magnitude > 0.1 and away.Unit or Vector3.new(1, 0, 0)
					local side = Vector3.new(-away.Z, 0, away.X) * (math.random(2) == 1 and 1 or -1)
					dodgeWay = (side + away).Unit
					nextDodge, dodgeUntil = now + 1, now + 0.25
					dashUntil = math.max(dashUntil, dodgeUntil) -- so Anti Fling allows it
					humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end
			if dodgeWay then
				if now < dodgeUntil then
					root.AssemblyLinearVelocity = Vector3.new(
						dodgeWay.X * 60, root.AssemblyLinearVelocity.Y, dodgeWay.Z * 60)
				else
					dodgeWay = nil
				end
			end

			local theirs = theirParts()
			if on.orbit and theirs and not laying then
				angle = (angle + delta * orbitSpeed * 0.5) % (math.pi * 2)
				local spot = theirs.Position + Vector3.new(math.cos(angle) * 8, 1, math.sin(angle) * 8)
				root.CFrame = CFrame.lookAt(spot, Vector3.new(theirs.Position.X, spot.Y, theirs.Position.Z))
				root.AssemblyLinearVelocity = Vector3.zero
				if flight then flight.place = spot end
				safe = nil
			end

			local locked = player:FindFirstChild("LockTarget")
			if on.spin and not on.fly and not laying and not (locked and locked.Value) then
				spun = humanoid
				humanoid.AutoRotate = false
				root.CFrame *= CFrame.Angles(0, delta * 18, 0)
			end
		end)

		gui.Destroying:Connect(function()
			on.sit, on.autoattack, on.autododge, on.orbit = false, false, false, false
			on.tpbehind, on.aimcircle, on.spin = false, false, false
			stopSpin()
			ringGui:Destroy()
		end)
	end
	extras()

	local function combatPowers()
		local RED = Color3.fromRGB(255, 90, 120)
		local remote
		local TOGGLES = { "lifesteal", "firehits", "freezehits", "numbers", "streaks" }
		local boost = 1

		local function send(...)
			if remote then
				remote:FireServer(...)
			else
				notify("Combat needs AdamsHub_combat in ServerScriptService", RED)
			end
		end

		local function toggle(order, key, name, hint)
			feature(order, key, name, hint)
			switched[key] = function(value) send("set", key, value) end
		end

		local boostCard = card(30, 74, combat)
		words(boostCard, "DAMAGE BOOST", 11, 14, 10, -28, 14, THEME.Muted)
		local function chooseBoost(index)
			boost = ({ 1, 2, 5 })[index]
			if remote or boost > 1 then send("set", "boost", boost) end
		end
		local paintBoost = picker(boostCard, { "Normal", "2x", "5x" }, 3, 32, chooseBoost)
		table.insert(hub.values, {
			get = function() return table.find({ 1, 2, 5 }, boost) end,
			set = function(value) paintBoost(value); chooseBoost(value) end,
		})
		table.insert(hub.panic, function() paintBoost(1); chooseBoost(1) end)

		toggle(31, "lifesteal", "Life Steal", "Heal for part of the damage you do")
		toggle(32, "firehits", "Fire Hits", "Your hits set targets on fire")
		toggle(33, "freezehits", "Freeze Hits", "Your hits slow targets down")
		feature(34, "slam", "Ground Slam", "Press X to leap and crash down")
		feature(35, "fireball", "Fireball", "Click to shoot a fireball")
		feature(36, "laser", "Laser Beam", "Hold R to fire at your mouse")
		feature(37, "shield", "Shield", "Press C to block all damage for 5 seconds")
		toggle(38, "numbers", "Damage Numbers", "Shows how much each hit did")
		toggle(39, "streaks", "Kill Streaks", "Announces your streaks")

		local mouse = player:GetMouse()
		local slamming, nextLaser = false, 0

		local function slam()
			local _, root, humanoid = myParts()
			if slamming or not (root and humanoid and humanoid.Health > 0) then return end
			slamming = true
			humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
			root.AssemblyLinearVelocity = Vector3.new(0, 80, 0)
			task.delay(0.35, function()
				if root.Parent then root.AssemblyLinearVelocity = Vector3.new(0, -120, 0) end
				local begun = os.clock()
				repeat task.wait() until humanoid.FloorMaterial ~= Enum.Material.Air or os.clock() - begun > 2
				if root.Parent and humanoid.Health > 0 then send("slam") end
				slamming = false
			end)
		end

		connect(UserInputService.InputBegan, function(input, processed)
			if UserInputService:GetFocusedTextBox() then return end
			if input.KeyCode == Enum.KeyCode.X and on.slam then
				slam()
			elseif input.KeyCode == Enum.KeyCode.C and on.shield then
				send("shield")
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 and on.fireball and not processed
				and not UserInputService:IsKeyDown(Enum.KeyCode.T) then
				send("fireball", mouse.Hit.Position)
			end
		end)
		connect(RunService.Heartbeat, function()
			if not on.laser or os.clock() < nextLaser or UserInputService:GetFocusedTextBox()
				or not UserInputService:IsKeyDown(Enum.KeyCode.R) then return end
			nextLaser = os.clock() + 0.1
			send("laser", mouse.Hit.Position)
		end)

		local function floating(part, amount)
			local tag = create("BillboardGui", {
				Adornee = part, Size = UDim2.fromOffset(80, 24), AlwaysOnTop = true,
				StudsOffsetWorldSpace = Vector3.new(math.random(-10, 10) / 10, 2, 0),
			}, gui)
			label({
				Text = tostring(math.ceil(amount)), TextSize = 18, TextColor3 = Color3.fromRGB(255, 200, 40),
				Size = UDim2.fromScale(1, 1), TextStrokeTransparency = 0.3,
			}, tag)
			tween(tag, 0.8, { StudsOffsetWorldSpace = tag.StudsOffsetWorldSpace + Vector3.new(0, 2, 0) })
			task.delay(0.8, function() tag:Destroy() end)
		end

		task.spawn(function()
			local found = game:GetService("ReplicatedStorage"):WaitForChild("AdamsHubCombat", 10)
			if not found then return end
			connect(found.OnClientEvent, function(kind, a, b)
				if kind == "damage" and a then
					floating(a, b)
				elseif kind == "streak" then
					notify("Kill streak: " .. a, Color3.fromRGB(255, 200, 40))
				elseif kind == "denied" then
					notify("Combat powers are for admins only", RED)
				end
			end)
			remote = found
			-- Send anything already switched on
			for _, key in ipairs(TOGGLES) do
				if on[key] then remote:FireServer("set", key, true) end
			end
			if boost > 1 then remote:FireServer("set", "boost", boost) end
		end)

		gui.Destroying:Connect(function()
			on.slam, on.fireball, on.laser, on.shield = false, false, false, false
			if remote then remote:FireServer("reset") end
		end)
	end
	combatPowers()

	connect(RunService.Stepped, function()
		stopFling() -- checked before physics as well as after
		if laying and player.Character then passThrough(player.Character, layChanged) end
		if on.noclip and player.Character then passThrough(player.Character, mineChanged) end
		if on.antifling then
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player and other.Character then passThrough(other.Character, othersChanged) end
			end
		end
	end)
	connect(RunService.Heartbeat, function(delta)
		local _, root, humanoid = myParts()
		if on.speed and humanoid then
			if not (normal and normal.humanoid == humanoid) then
				normal = { humanoid = humanoid, speed = humanoid.WalkSpeed }
			end
			if byCFrame.speed then
				-- Keep your usual walking and add the rest of the distance yourself
				humanoid.WalkSpeed = normal.speed
				local extra = math.max(walkSpeed - normal.speed, 0)
				if root and not on.fly and not laying then root.CFrame += humanoid.MoveDirection * extra * delta end
			else
				humanoid.WalkSpeed = walkSpeed
			end
		end
		if laying then updateLay() else updateFlight(delta) end
		stopFling()
	end)

	gui.Destroying:Connect(function()
		on.speed, on.noclip, on.fly, on.antifling = false, false, false, false
		restoreSpeed()
		stopLaying()
		land()
		solidAgain(mineChanged)
		solidAgain(othersChanged)
	end)
end

---------------------------------------------------------------- Home: session stats and player list
do
	local stats = card(8, 62)
	local function column(title, x)
		words(stats, title, 11, 0, 10, 0, 14, THEME.Muted).Position = UDim2.new(x, 12, 0, 10)
		local value = words(stats, "0", 17, 0, 30, 0, 20)
		value.Position, value.Size = UDim2.new(x, 12, 0, 30), UDim2.new(1 / 3, -16, 0, 20)
		return value
	end
	local distanceText = column("DISTANCE", 0)
	local topText = column("TOP SPEED", 1 / 3)
	local respawnText = column("RESPAWNS", 2 / 3)

	local distance, top, respawns, lastPosition = 0, 0, 0, nil
	connect(player.CharacterAdded, function()
		respawns += 1
		lastPosition = nil
		respawnText.Text = tostring(respawns)
	end)

	local listCard = card(9, 250)
	words(listCard, "PLAYERS  |  click one to see their avatar", 11, 12, 10, -24, 14, THEME.Muted)
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 1, -38), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Muted,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, listCard)
	create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.Name }, list)

	local rows, watching = {}, nil

	-- Click a player and the menu grows to the right to show their avatar
	local SIDE = 220 -- how much wider the menu gets
	local preview = create("Frame", {
		Position = UDim2.fromOffset(CONFIG.Width, 44), Size = UDim2.new(0, SIDE - 8, 1, -52),
		BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0, Visible = false,
	}, window)
	corner(preview)
	local heading = words(preview, "", 14, 10, 10, -52, 18)
	local note = words(preview, "", 11, 10, 30, -20, 14, THEME.Muted)
	local view = create("ViewportFrame", {
		Position = UDim2.fromOffset(8, 50), Size = UDim2.new(1, -16, 1, -58),
		BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
		Ambient = Color3.fromRGB(200, 200, 200), LightColor = Color3.new(1, 1, 1),
	}, preview)
	corner(view, 10)
	local viewCamera = create("Camera", { FieldOfView = 40 }, view)
	view.CurrentCamera = viewCamera
	local closePreview = button({
		Text = "X", BackgroundColor3 = THEME.Panel,
		Position = UDim2.new(1, -34, 0, 8), Size = UDim2.fromOffset(26, 26),
	}, preview)

	-- Grows or shrinks the window, keeping the wider one on your screen
	local windowScale = window:FindFirstChildOfClass("UIScale") :: UIScale
	local expanded, shift = false, 0
	local function setExpanded(value)
		if value == expanded then return end
		expanded = value
		preview.Visible = value
		if not value then
			window.Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height)
			window.Position = moved(window.Position, Vector2.new(shift, 0))
			windowScale.Scale, shift = scale, 0
			return
		end
		local screen = workspace.CurrentCamera.ViewportSize
		local wide = CONFIG.Width + SIDE
		windowScale.Scale = math.min(scale, (screen.X - 16) / wide)
		local left = window.Position.X.Scale * screen.X + window.Position.X.Offset
		shift = math.clamp(left + wide * windowScale.Scale - (screen.X - 8), 0, math.max(left - 8, 0))
		window.Position = moved(window.Position, Vector2.new(-shift, 0))
		tween(window, 0.2, { Size = UDim2.fromOffset(wide, CONFIG.Height) })
	end

	local shown -- { player, world, centre, front, distance, begun }
	local function clearModel()
		if shown and shown.world then shown.world:Destroy() end
		shown = nil
	end
	local function hidePreview()
		clearModel()
		setExpanded(false)
	end

	local function showPreview(other)
		clearModel()
		shown = { player = other }
		setExpanded(true)
		heading.Text = other.DisplayName .. "  (@" .. other.Name .. ")"
		local character = other.Character
		if not (character and character:FindFirstChild("HumanoidRootPart")) then
			note.Text = "Their character is not loaded. They may be too far away or respawning"
			return
		end
		-- Characters cannot be copied unless Archivable is on
		local before = character.Archivable
		character.Archivable = true
		local copy = character:Clone()
		character.Archivable = before
		if not copy then
			note.Text = "Could not copy this avatar"
			return
		end
		for _, item in ipairs(copy:GetDescendants()) do
			if item:IsA("LuaSourceContainer") then
				item:Destroy()
			elseif item:IsA("Humanoid") then
				item.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
		local world = create("WorldModel", {}, view)
		copy.Parent = world
		local centre, size = copy:GetBoundingBox()
		local root = copy:FindFirstChild("HumanoidRootPart") :: BasePart
		shown.world, shown.centre, shown.begun = world, centre.Position, os.clock()
		shown.front = root.CFrame.LookVector
		shown.distance = math.max(size.X, size.Y, size.Z) * 1.7
		note.Text = "Age " .. describe(other.AccountAge)
	end
	connect(closePreview.Activated, hidePreview)
	connect(minimizeButton.Activated, hidePreview)
	connect((home :: any):GetPropertyChangedSignal("Visible"), function()
		if not (home :: any).Visible then hidePreview() end
	end)
	connect(RunService.RenderStepped, function()
		if not (shown and shown.world) then return end
		local turn = CFrame.Angles(0, (os.clock() - shown.begun) * 0.8, 0)
		local from = shown.centre + turn:VectorToWorldSpace(shown.front) * shown.distance
		viewCamera.CFrame = CFrame.lookAt(from, shown.centre)
	end)

	local function ownHumanoid()
		return player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	end

	local function stopWatching()
		if watching and rows[watching] then rows[watching].watch.Text = "Spectate" end
		watching = nil
		local mine = ownHumanoid()
		if mine then workspace.CurrentCamera.CameraSubject = mine end
	end

	-- partial means they were here before you, so the real time is longer
	local function addPlayer(other, partial)
		if rows[other] then return end
		local frame = create("Frame", {
			Name = other.Name, Size = UDim2.new(1, -8, 0, 52), BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
		}, list)
		corner(frame, 10)
		local open = create("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, frame)
		open.Activated:Connect(function() showPreview(other) end)
		local face = create("ImageLabel", {
			Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = THEME.Panel, BorderSizePixel = 0, Image = "",
		}, frame)
		corner(face, 20)
		words(frame, other.DisplayName .. "  (@" .. other.Name .. ")", 13, 54, 8, -144, 16)
		local info = words(frame, "", 11, 54, 28, -144, 14, THEME.Muted)
		local watch = button({
			Text = "Spectate", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(76, 30), BackgroundColor3 = THEME.Panel, Visible = other ~= player, ZIndex = 2,
		}, frame)
		watch.Activated:Connect(function()
			if watching == other then
				stopWatching()
			else
				stopWatching()
				watching = other
				watch.Text = "Stop"
			end
		end)
		rows[other] = { frame = frame, info = info, watch = watch, since = os.clock(), partial = partial }
		task.spawn(function()
			local ok, image = pcall(function()
				return Players:GetUserThumbnailAsync(other.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			end)
			if ok and face.Parent then face.Image = image end
		end)
	end

	for _, other in ipairs(Players:GetPlayers()) do addPlayer(other, true) end
	connect(Players.PlayerAdded, function(other) addPlayer(other, false) end)
	connect(Players.PlayerRemoving, function(other)
		if watching == other then stopWatching() end
		if shown and shown.player == other then hidePreview() end
		if rows[other] then
			rows[other].frame:Destroy()
			rows[other] = nil
		end
	end)

	local nextText = 0
	connect(RunService.Heartbeat, function(delta)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local velocity = root.AssemblyLinearVelocity
			top = math.max(top, math.sqrt(velocity.X ^ 2 + velocity.Z ^ 2))
			if lastPosition then
				local step = (root.Position - lastPosition).Magnitude
				if step < 200 * delta then distance += step end -- teleports do not count
			end
			lastPosition = root.Position
		end
		if watching then
			local theirs = watching.Character and watching.Character:FindFirstChildOfClass("Humanoid")
			if theirs then workspace.CurrentCamera.CameraSubject = theirs end
		end
		if os.clock() < nextText then return end
		nextText = os.clock() + 0.5
		distanceText.Text = string.format("%d studs", math.floor(distance))
		topText.Text = string.format("%.1f", top)
		for other, entry in pairs(rows) do
			entry.info.Text = string.format("Here %s%s  |  Age %s",
				duration(os.clock() - entry.since), entry.partial and "+" or "", describe(other.AccountAge))
		end
	end)

	table.insert(hub.panic, stopWatching)
	gui.Destroying:Connect(stopWatching)
	gui.Destroying:Connect(hidePreview)
end

---------------------------------------------------------------- Home: friends and join log
do
	local friendsCard = card(10, 78)
	words(friendsCard, "FRIENDS HERE", 11, 12, 10, -24, 14, THEME.Muted)
	local friendsText = words(friendsCard, "Checking...", 14, 12, 28, -24, 40)
	friendsText.TextWrapped, friendsText.TextYAlignment = true, Enum.TextYAlignment.Top

	local friends = {} -- [player] = true
	local function showFriends()
		local names = {}
		for friend in pairs(friends) do table.insert(names, friend.DisplayName) end
		table.sort(names)
		friendsText.Text = #names == 0 and "No friends in this server" or table.concat(names, ", ")
	end

	local logCard = card(11, 180)
	words(logCard, "JOIN LOG", 11, 12, 10, -24, 14, THEME.Muted)
	local log = create("ScrollingFrame", {
		Name = "JoinLog", Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 1, -40), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Muted,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, logCard)
	create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, log)
	local entries, count = {}, 0
	local function record(other, what, color)
		count += 1
		local line = label({
			Text = os.date("%I:%M %p") .. "   " .. other.DisplayName .. " (@" .. other.Name .. ") " .. what,
			TextSize = 12, TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = -count, Size = UDim2.new(1, -6, 0, 18),
		}, log)
		table.insert(entries, line)
		if #entries > 60 then table.remove(entries, 1):Destroy() end -- newest sixty are kept
	end

	local function check(other)
		if other == player then return end
		task.spawn(function()
			local ok, friend = pcall(function() return player:IsFriendsWithAsync(other.UserId) end)
			if ok and friend and other.Parent then friends[other] = true end
			showFriends()
		end)
	end
	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then record(other, "was already here", THEME.Muted) end
		check(other)
	end
	showFriends()
	connect(Players.PlayerAdded, function(other)
		record(other, "joined", Color3.fromRGB(100, 255, 160))
		check(other)
	end)
	connect(Players.PlayerRemoving, function(other)
		record(other, "left", Color3.fromRGB(255, 90, 120))
		friends[other] = nil
		showFriends()
	end)
end

---------------------------------------------------------------- Misc
do
	local page = addTab("Misc", 5)
	local purple = Color3.fromRGB(150, 90, 255)

	local function tile(parent, text, x, y, width, height)
		return button({
			Text = text, Position = UDim2.new(x, 4, 0, y), Size = UDim2.new(width, -8, 0, height or 30),
			BackgroundColor3 = THEME.Background,
		}, parent)
	end

	local function headed(order, height, title)
		local frame = card(order, height, page)
		words(frame, title, 11, 14, 10, -28, 14, THEME.Muted)
		return frame
	end

	local function switchCard(order, height, name, hint, changed)
		local frame = card(order, height, page)
		words(frame, name, 14, 14, 11, -90, 18)
		words(frame, hint, 11, 14, 32, -90, 14, THEME.Muted)
		local switch = button({
			Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 18),
			Size = UDim2.fromOffset(44, 22), BackgroundColor3 = THEME.Background,
		}, frame)
		switch:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		local knob = create("Frame", {
			Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		}, switch)
		corner(knob, 8)
		local on = false
		local function flip()
			on = not on
			tween(knob, 0.15, { Position = UDim2.fromOffset(on and 25 or 3, 3) })
			tween(switch, 0.15, { BackgroundColor3 = on and GLOW_A or THEME.Background })
			changed(on)
		end
		connect(switch.Activated, flip)
		table.insert(hub.switches, { name = name, flip = flip, isOn = function() return on end })
		return frame
	end

	local function myParts()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		return root, humanoid
	end

	-- Meme moves: all made in code
	local moves = headed(1, 106, "MEME MOVES  |  press Griddy or T-Pose again to stop")
	local move = nil

	local function endMove()
		if not move then return end
		if move.root.Parent then
			move.root.CFrame = CFrame.new(move.root.Position) * move.base
			move.root.AssemblyAngularVelocity = Vector3.zero
			move.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		move = nil
	end

	-- Griddy and T-Pose move your joints directly, so no Roblox animations are needed
	local pose, poseBegun, posed = nil, 0, {}

	local function stopPose()
		pose = nil
		for motor in pairs(posed) do motor.Transform = CFrame.identity end
		table.clear(posed)
	end

	local function togglePose(name)
		local same = pose == name
		stopPose()
		if not same then pose, poseBegun = name, os.clock() end
	end

	-- Angles are in degrees: x swings forward, z swings out to the side
	local function bend(x, z)
		return CFrame.Angles(math.rad(x), 0, math.rad(z or 0))
	end

	local function joints(t)
		if pose == "tpose" then
			return {
				RightShoulder = bend(0, 90), LeftShoulder = bend(0, -90),
				RightElbow = CFrame.identity, LeftElbow = CFrame.identity, Neck = CFrame.identity,
				RightHip = CFrame.identity, LeftHip = CFrame.identity,
				RightKnee = CFrame.identity, LeftKnee = CFrame.identity, Waist = CFrame.identity,
			}
		end
		-- Griddy: heels tap forward one at a time while the arms pump
		local beat = t * 9
		local swing = math.sin(beat)
		local right, left = math.max(swing, 0), math.max(-swing, 0)
		return {
			Root = CFrame.new(0, math.abs(math.cos(beat)) * 0.25 - 0.1, 0),
			Waist = bend(-12, swing * 6),
			Neck = bend(math.sin(beat * 2) * 6),
			RightShoulder = bend(35 + swing * 55, 15), LeftShoulder = bend(35 - swing * 55, -15),
			RightElbow = bend(75), LeftElbow = bend(75),
			RightHip = bend(right * 45), LeftHip = bend(left * 45),
			RightKnee = bend(-left * 55), LeftKnee = bend(-right * 55),
		}
	end

	-- R6 rigs use different joint names
	local R6_NAMES = {
		["Right Shoulder"] = "RightShoulder", ["Left Shoulder"] = "LeftShoulder",
		["Right Hip"] = "RightHip", ["Left Hip"] = "LeftHip", RootJoint = "Root",
	}

	-- Stepped runs after animations, so this pose replaces whatever was playing
	connect(RunService.Stepped, function()
		if not pose then return end
		local root, humanoid = myParts()
		if not (root and humanoid and humanoid.Health > 0) then
			stopPose()
			return
		end
		local wanted = joints(os.clock() - poseBegun)
		for _, motor in ipairs(player.Character:GetDescendants()) do
			if motor:IsA("Motor6D") then
				local turn = wanted[R6_NAMES[motor.Name] or motor.Name]
				if turn then
					local axes = motor.C0.Rotation
					motor.Transform = axes:Inverse() * turn * axes
					posed[motor] = true
				end
			end
		end
	end)

	local function start(kind, length)
		endMove()
		local root, humanoid = myParts()
		if not (root and humanoid and humanoid.Health > 0) then return end
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		if look.Magnitude < 0.1 then return end
		move = {
			kind = kind, root = root, humanoid = humanoid, length = length, begun = os.clock(),
			base = CFrame.lookAt(Vector3.zero, look), direction = look.Unit,
		}
		if kind == "back" or kind == "front" then
			root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 55, root.AssemblyLinearVelocity.Z)
		end
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
	end

	connect(RunService.Heartbeat, function()
		if not move then return end
		local t = (os.clock() - move.begun) / move.length
		local root = move.root
		if t >= 1 or not root.Parent or move.humanoid.Health <= 0 then
			endMove()
			return
		end
		local tilt, turn = 0, 0
		if move.kind == "back" then
			tilt = math.pi * 2 * t
		elseif move.kind == "front" then
			tilt = -math.pi * 2 * t
		elseif move.kind == "spin" then
			turn = math.pi * 8 * t
		else -- slide: lean back and glide forward, slowing down
			tilt = math.rad(70)
			local speed = 70 * (1 - 0.6 * t)
			root.AssemblyLinearVelocity = Vector3.new(
				move.direction.X * speed, root.AssemblyLinearVelocity.Y, move.direction.Z * speed)
		end
		root.CFrame = CFrame.new(root.Position) * move.base * CFrame.Angles(0, turn, 0) * CFrame.Angles(tilt, 0, 0)
		root.AssemblyAngularVelocity = Vector3.zero
	end)

	for index, entry in ipairs({
		{ "Griddy", function() togglePose("griddy") end }, { "T-Pose", function() togglePose("tpose") end },
		{ "Spin", function() start("spin", 1.6) end }, { "Back Flip", function() start("back", 0.6) end },
		{ "Front Flip", function() start("front", 0.6) end }, { "Slide", function() start("slide", 0.9) end },
	}) do
		local column, row = (index - 1) % 4, (index - 1) // 4
		connect(tile(moves, entry[1], column / 4, 30 + row * 34, 1 / 4).Activated, entry[2])
	end

	-- Freecam: the camera flies while your character is held still
	local camSaved, camPlace, camPitch, camYaw = nil, nil, 0, 0
	local function stopFreecam()
		if not camSaved then return end
		RunService:UnbindFromRenderStep("AdamsHubFreecam")
		local camera = workspace.CurrentCamera
		camera.CameraType = camSaved.type
		local _, humanoid = myParts()
		if humanoid then camera.CameraSubject = humanoid end
		if camSaved.root and camSaved.root.Parent then camSaved.root.Anchored = camSaved.anchored end
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		camSaved = nil
	end
	switchCard(2, 58, "Freecam", "WASD, Space and Ctrl to fly. Hold right click to look", function(value)
		if not value then
			stopFreecam()
			return
		end
		for _, entry in ipairs(hub.switches) do
			if entry.name == "Fly" and entry.isOn() then entry.flip() end
		end
		local camera = workspace.CurrentCamera
		local root = myParts()
		camSaved = { type = camera.CameraType, root = root, anchored = root and root.Anchored }
		if root then root.Anchored = true end
		camPlace = camera.CFrame.Position
		camPitch, camYaw = camera.CFrame:ToEulerAnglesYXZ()
		camera.CameraType = Enum.CameraType.Scriptable
		RunService:BindToRenderStep("AdamsHubFreecam", Enum.RenderPriority.Camera.Value + 1, function(delta)
			local looking = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			UserInputService.MouseBehavior = looking and Enum.MouseBehavior.LockCurrentPosition or Enum.MouseBehavior.Default
			if looking then
				local mouse = UserInputService:GetMouseDelta()
				camYaw -= mouse.X * 0.004
				camPitch = math.clamp(camPitch - mouse.Y * 0.004, -1.4, 1.4)
			end
			local turned = CFrame.fromEulerAnglesYXZ(camPitch, camYaw, 0)
			if not UserInputService:GetFocusedTextBox() then
				local function held(key) return UserInputService:IsKeyDown(Enum.KeyCode[key]) and 1 or 0 end
				local direction = turned.LookVector * (held("W") - held("S"))
					+ turned.RightVector * (held("D") - held("A"))
					+ Vector3.new(0, held("Space") - held("LeftControl"), 0)
				camPlace += direction * (held("LeftShift") == 1 and 150 or 60) * delta
			end
			workspace.CurrentCamera.CFrame = CFrame.new(camPlace) * turned
		end)
	end)

	-- Field of view
	local fov, fovOn, fovBefore = 90, false, nil
	local fovCard = switchCard(3, 96, "Custom FOV", "See more of the world", function(value)
		fovOn = value
		local camera = workspace.CurrentCamera
		if value then
			fovBefore = camera.FieldOfView
		elseif fovBefore then
			camera.FieldOfView = fovBefore
		end
	end)
	local number = words(fovCard, "90", 14, 0, 60, 0, 18)
	number.Position, number.Size = UDim2.new(1, -54, 0, 62), UDim2.fromOffset(40, 18)
	local function setFov(value)
		fov = math.clamp(value, 40, 120)
		number.Text = tostring(fov)
	end
	connect(tile(fovCard, "-", 0, 58, 0.2, 28).Activated, function() setFov(fov - 5) end)
	connect(tile(fovCard, "+", 0.2, 58, 0.2, 28).Activated, function() setFov(fov + 5) end)
	connect(tile(fovCard, "Reset", 0.4, 58, 0.25, 28).Activated, function() setFov(70) end)
	table.insert(hub.values, { get = function() return fov end, set = setFov })
	connect(RunService.RenderStepped, function()
		if fovOn then workspace.CurrentCamera.FieldOfView = fov end
	end)

	-- Weather, only on your screen
	local weatherCard = headed(4, 70, "WEATHER")
	local weather, cloud, chips = 1, nil, {}
	local STYLES = {
		false,
		{ color = Color3.new(1, 1, 1), size = 0.35, speed = 8, life = 8, rate = 250, stretch = 0 },
		{ color = Color3.fromRGB(150, 190, 255), size = 0.25, speed = 70, life = 1.4, rate = 500, stretch = 3 },
		{ color = Color3.fromRGB(255, 225, 120), size = 0.8, speed = 14, life = 5, rate = 80, stretch = 0 },
	}
	local function setWeather(index)
		weather = index
		if cloud then cloud:Destroy(); cloud = nil end
		for i, chip in ipairs(chips) do chip.BackgroundColor3 = i == index and THEME.Accent or THEME.Background end
		local style = STYLES[index]
		if not style then return end
		cloud = create("Part", {
			Name = "AdamsHubWeather", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
			Transparency = 1, Size = Vector3.new(120, 1, 120),
		}, workspace)
		create("ParticleEmitter", {
			Color = ColorSequence.new(style.color), Size = NumberSequence.new(style.size),
			Speed = NumberRange.new(style.speed), Lifetime = NumberRange.new(style.life), Rate = style.rate,
			EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.8, Squash = NumberSequence.new(style.stretch),
			Orientation = style.stretch > 0 and Enum.ParticleOrientation.FacingCameraWorldUp
				or Enum.ParticleOrientation.FacingCamera,
		}, cloud)
	end
	for index, name in ipairs({ "Off", "Snow", "Rain", "Stars" }) do
		chips[index] = tile(weatherCard, name, (index - 1) / 4, 30, 1 / 4)
		connect(chips[index].Activated, function() setWeather(index) end)
	end
	setWeather(1)
	table.insert(hub.values, { get = function() return weather end, set = setWeather })
	connect(RunService.RenderStepped, function()
		if cloud then cloud.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position + Vector3.new(0, 35, 0)) end
	end)

	-- Graphics: nicer lighting, or less of everything for more FPS
	do
		local graphicsCard = headed(7, 86, "GRAPHICS  |  only on your screen")
		local paint = picker(graphicsCard, { "Normal", "Realistic", "Bright", "FPS Boost" }, 4, 36, setGraphics)
		table.insert(hub.values, {
			get = function() return world.graphics end,
			set = function(value) paint(value); setGraphics(value) end,
		})
		table.insert(hub.panic, function() paint(1); setGraphics(1) end)
	end

	-- Anti AFK: Roblox kicks after 20 idle minutes, so rejoin just before that
	do
		local TeleportService = game:GetService("TeleportService")
		local enabled, lastTry = false, -math.huge
		switchCard(8, 58, "Anti AFK", "Rejoins the game at 19 idle minutes, before the kick", function(value)
			enabled = value
			pcall(function() TeleportService:SetTeleportSetting("AdamsHubAntiAFK", value) end)
		end)
		connect(player.Idled, function(idle)
			if not enabled or idle < 19 * 60 or os.clock() - lastTry < 30 or RunService:IsStudio() then return end
			lastTry = os.clock()
			notify("Rejoining so you are not kicked for being idle", purple)
			local ok, err = pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
			if not ok then warn("[Adam's Hub] Anti AFK: " .. tostring(err)) end
		end)
		-- Stays on after it rejoins for you
		local ok, was = pcall(function() return TeleportService:GetTeleportSetting("AdamsHubAntiAFK") end)
		if ok and was then
			for _, entry in ipairs(hub.switches) do
				if entry.name == "Anti AFK" then entry.flip() end
			end
		end
	end

	-- Snake: eat the apples, do not hit the walls or yourself
	do
		local ContextActionService = game:GetService("ContextActionService")
		local COLUMNS, ROWS, CELL, STEP = 17, 15, 20, 0.13
		local frame = headed(9, 388, "SNAKE  |  arrows or WASD, swipe on phones")
		local scoreText = words(frame, "", 13, 14, 30, -28, 18)
		local board = create("TextButton", {
			Name = "SnakeBoard", Text = "", AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true,
			BackgroundColor3 = Color3.fromRGB(170, 215, 81),
			Position = UDim2.new(0.5, -COLUMNS * CELL / 2, 0, 52), Size = UDim2.fromOffset(COLUMNS * CELL, ROWS * CELL),
		}, frame)
		for row = 0, ROWS - 1 do
			for column = row % 2, COLUMNS - 1, 2 do
				create("Frame", {
					Position = UDim2.fromOffset(column * CELL, row * CELL), Size = UDim2.fromOffset(CELL, CELL),
					BackgroundColor3 = Color3.fromRGB(162, 209, 73), BorderSizePixel = 0,
				}, board)
			end
		end
		local apple = create("Frame", {
			Size = UDim2.fromOffset(CELL - 4, CELL - 4), BackgroundColor3 = Color3.fromRGB(231, 71, 29),
			BorderSizePixel = 0, ZIndex = 2,
		}, board)
		create("UICorner", { CornerRadius = UDim.new(1, 0) }, apple)
		local leaf = create("Frame", {
			Position = UDim2.fromOffset(8, -3), Size = UDim2.fromOffset(7, 5), Rotation = -30,
			BackgroundColor3 = Color3.fromRGB(60, 140, 40), BorderSizePixel = 0, ZIndex = 2,
		}, apple)
		corner(leaf, 3)
		local overlay = button({
			Name = "SnakePlay", Text = "Play", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(200, 44), BackgroundColor3 = THEME.Background, ZIndex = 5,
		}, board)

		local snake, parts, food = {}, {}, { x = 12, y = 7 }
		local heading, queued = { x = 1, y = 0 }, {}
		local score, best, running, waited = 0, 0, false, 0
		local DIRECTIONS = {
			Up = { x = 0, y = -1 }, W = { x = 0, y = -1 }, Down = { x = 0, y = 1 }, S = { x = 0, y = 1 },
			Left = { x = -1, y = 0 }, A = { x = -1, y = 0 }, Right = { x = 1, y = 0 }, D = { x = 1, y = 0 },
		}

		local function spot(cell, inset)
			return UDim2.fromOffset(cell.x * CELL + inset, cell.y * CELL + inset)
		end
		local function makePart(cell)
			local part = create("Frame", {
				Position = spot(cell, 1), Size = UDim2.fromOffset(CELL - 2, CELL - 2),
				BackgroundColor3 = Color3.fromRGB(70, 115, 232), BorderSizePixel = 0, ZIndex = 3,
			}, board)
			corner(part, 6)
			return part
		end
		local function draw()
			for index, cell in ipairs(snake) do
				if not parts[index] then parts[index] = makePart(cell) end
				TweenService:Create(parts[index], TweenInfo.new(STEP, Enum.EasingStyle.Linear), { Position = spot(cell, 1) }):Play()
				parts[index].BackgroundColor3 = index == 1 and Color3.fromRGB(45, 80, 190) or Color3.fromRGB(70, 115, 232)
			end
			apple.Position = spot(food, 2)
			scoreText.Text = "Apples: " .. score .. "     Best: " .. best
		end
		local function occupied(x, y, upTo)
			for index = 1, upTo do
				if snake[index].x == x and snake[index].y == y then return true end
			end
			return false
		end
		local function placeApple()
			local free = {}
			for x = 0, COLUMNS - 1 do
				for y = 0, ROWS - 1 do
					if not occupied(x, y, #snake) then table.insert(free, { x = x, y = y }) end
				end
			end
			if #free == 0 then return false end
			food = free[math.random(1, #free)]
			return true
		end

		local function turn(name)
			local wanted = DIRECTIONS[name]
			local last = queued[#queued] or heading
			-- Only quarter turns count, so you cannot reverse into yourself
			if wanted and #queued < 3 and wanted.x * last.x + wanted.y * last.y == 0 then
				table.insert(queued, wanted)
			end
		end

		-- While a game runs, the keys steer the snake and not your character
		local function keys(_, state, input)
			if state == Enum.UserInputState.Begin then turn(input.KeyCode.Name) end
			return Enum.ContextActionResult.Sink
		end
		local function stop(message)
			if not running then return end
			running = false
			ContextActionService:UnbindAction("AdamsHubSnake")
			overlay.Text, overlay.Visible = message, true
		end
		local function start()
			for _, part in ipairs(parts) do part:Destroy() end
			table.clear(parts)
			table.clear(queued)
			snake = { { x = 4, y = 7 }, { x = 3, y = 7 }, { x = 2, y = 7 } }
			food, heading = { x = 12, y = 7 }, { x = 1, y = 0 }
			score, waited, running = 0, 0, true
			overlay.Visible = false
			ContextActionService:BindActionAtPriority("AdamsHubSnake", keys, false, 3000,
				Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
				Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.Left, Enum.KeyCode.Right)
			draw()
		end

		local function advance()
			heading = table.remove(queued, 1) or heading
			local x, y = snake[1].x + heading.x, snake[1].y + heading.y
			local eating = x == food.x and y == food.y
			-- The tail moves out of the way unless you are growing
			if x < 0 or y < 0 or x >= COLUMNS or y >= ROWS or occupied(x, y, eating and #snake or #snake - 1) then
				stop("Game over: " .. score .. "  |  Play again")
				return
			end
			table.insert(snake, 1, { x = x, y = y })
			if eating then
				score += 1
				best = math.max(best, score)
				if not placeApple() then stop("You win!  |  Play again") end
			else
				table.remove(snake)
			end
			draw()
		end

		connect(overlay.Activated, start)
		connect(RunService.Heartbeat, function(delta)
			if not running then return end
			if not ((window :: any).Visible and (page :: any).Visible) then
				stop("Paused game ended  |  Play again")
				return
			end
			waited += delta
			if waited >= STEP then
				waited = math.min(waited - STEP, STEP)
				advance()
			end
		end)
		local swipeFrom
		local function pointer(input)
			return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
		end
		connect(board.InputBegan, function(input)
			if pointer(input) then
				swipeFrom = input.Position
				page.ScrollingEnabled = false
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if not (swipeFrom and pointer(input)) then return end
			local moved_ = input.Position - swipeFrom
			swipeFrom, page.ScrollingEnabled = nil, true
			if moved_.Magnitude < 20 then return end
			if math.abs(moved_.X) > math.abs(moved_.Y) then
				turn(moved_.X > 0 and "Right" or "Left")
			else
				turn(moved_.Y > 0 and "Down" or "Up")
			end
		end)
		draw()
		gui.Destroying:Connect(function()
			ContextActionService:UnbindAction("AdamsHubSnake")
		end)
	end

	-- Panic: every switch off, every effect stopped, menu hidden
	local function panic()
		for _, entry in ipairs(hub.switches) do
			if entry.isOn() then
				local ok, err = pcall(entry.flip)
				if not ok then warn("[Adam's Hub] Panic: " .. tostring(err)) end
			end
		end
		for _, stop in ipairs(hub.panic) do pcall(stop) end
		endMove()
		stopPose()
		setWeather(1)
		window.Visible = false
	end

	-- Hotkeys
	local RESERVED = {
		W = true, A = true, S = true, D = true, Q = true, T = true, F = true, Space = true, LeftControl = true,
		Escape = true, G = true, R = true, X = true, C = true, Unknown = true, Up = true, Down = true, Left = true, Right = true
	}
	hub.runPanic = panic -- the button and key are in Settings
	local binds = {}
	function hub.keyUsed(key)
		for _, bind in ipairs(binds) do
			if bind.key == key then return true end
		end
		return RESERVED[key.Name] == true or key == CONFIG.ToggleKey
	end
	for _, entry in ipairs(hub.switches) do
		table.insert(binds, { name = entry.name, run = entry.flip })
	end
	local keys = headed(5, 190, "HOTKEYS  |  click, then press a key. Backspace clears")
	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 1, -38), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Muted,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, keys)
	create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	local waiting = nil
	local function paint(bind)
		bind.button.Text = bind.name .. ": " .. (bind.key and bind.key.Name or "none")
	end
	for index, bind in ipairs(binds) do
		bind.button = button({
			Text = "", LayoutOrder = index, Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = THEME.Background,
		}, list)
		paint(bind)
		connect(bind.button.Activated, function()
			if waiting then paint(waiting) end
			waiting = bind
			bind.button.Text = bind.name .. ": press a key..."
		end)
	end
	connect(UserInputService.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
		local key = input.KeyCode
		if waiting then
			if RESERVED[key.Name] or key == hub.panicKey or key == CONFIG.ToggleKey then return end
			if key == Enum.KeyCode.Backspace then
				waiting.key = nil
			else
				for _, other in ipairs(binds) do -- one key does one thing
					if other.key == key then other.key = nil; paint(other) end
				end
				waiting.key = key
			end
			paint(waiting)
			waiting = nil
			return
		end
		for _, bind in ipairs(binds) do
			if bind.key == key then bind.run() end
		end
	end)

	-- Configs, kept until you leave
	local configCard = headed(6, 126, "CONFIGS  |  kept until you leave")
	local nameBox = create("TextBox", {
		Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 28), BackgroundColor3 = THEME.Background,
		BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = THEME.Text,
		PlaceholderText = "Config name...", Text = "", ClearTextOnFocus = false,
	}, configCard)
	corner(nameBox)
	local status = words(configCard, "No configs yet", 11, 14, 104, -28, 14, THEME.Muted)
	local configs = {}

	local function save()
		local data = { switches = {}, values = {}, keys = {} }
		for _, entry in ipairs(hub.switches) do data.switches[entry.name] = entry.isOn() end
		for index, value in ipairs(hub.values) do data.values[index] = value.get() end
		for _, bind in ipairs(binds) do data.keys[bind.name] = bind.key or false end
		return data
	end
	local function load(data)
		for index, value in ipairs(hub.values) do value.set(data.values[index]) end
		for _, entry in ipairs(hub.switches) do
			if entry.name ~= "Freecam" and entry.isOn() ~= data.switches[entry.name] then entry.flip() end
		end
		for _, bind in ipairs(binds) do
			bind.key = data.keys[bind.name] or nil
			paint(bind)
		end
	end
	local function named()
		local name = string.match(nameBox.Text, "^%s*(.-)%s*$")
		if name == "" then status.Text = "Type a name first"; return nil end
		return name
	end
	for index, text in ipairs({ "Save", "Load", "Delete" }) do
		connect(tile(configCard, text, (index - 1) / 3, 66, 1 / 3).Activated, function()
			local name = named()
			if not name then return end
			if text == "Save" then
				configs[name] = save()
				status.Text = "Saved '" .. name .. "'"
			elseif not configs[name] then
				status.Text = "No config called '" .. name .. "'"
			elseif text == "Load" then
				load(configs[name])
				status.Text = "Loaded '" .. name .. "'"
			else
				configs[name] = nil
				status.Text = "Deleted '" .. name .. "'"
			end
		end)
	end

	gui.Destroying:Connect(function()
		endMove()
		stopPose()
		stopFreecam()
		setWeather(1)
	end)
end

---------------------------------------------------------------- Settings
do
	local page = addTab("Settings", 6)

	local function slider(parent, name, y, lowest, highest, start, unit, changed)
		local number = label({
			Text = start .. unit, TextSize = 12, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, y - 18), Size = UDim2.fromOffset(60, 14),
		}, parent)
		local track = create("TextButton", {
			Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
			Position = UDim2.fromOffset(18, y), Size = UDim2.new(1, -36, 0, 22),
		}, parent)
		local bar = create("Frame", {
			Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
		}, track)
		corner(bar, 3)
		local fill = create("Frame", { BackgroundColor3 = GLOW_A, BorderSizePixel = 0 }, bar)
		corner(fill, 3)
		local knob = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		}, track)
		corner(knob, 8)

		local current = start
		local function show(value)
			current = value
			local part = (value - lowest) / (highest - lowest)
			number.Text = value .. unit
			fill.Size, knob.Position = UDim2.fromScale(part, 1), UDim2.fromScale(part, 0.5)
		end
		show(start)
		local function set(x)
			local part = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			show(math.floor(lowest + (highest - lowest) * part + 0.5))
			changed(current)
		end
		local holding
		connect(track.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				holding = input
				page.ScrollingEnabled = false
				-- The size slider would move under the mouse, so it applies when you let go
				if name ~= "MenuSize" then set(input.Position.X) end
			end
		end)
		connect(UserInputService.InputChanged, function(input)
			if holding and name ~= "MenuSize" and (input == holding or input.UserInputType == Enum.UserInputType.MouseMovement) then
				set(input.Position.X)
			end
		end)
		connect(UserInputService.InputEnded, function(input)
			if holding and (input == holding or input.UserInputType == Enum.UserInputType.MouseButton1) then
				if name == "MenuSize" then set(input.Position.X) end
				holding = nil
				page.ScrollingEnabled = true
			end
		end)
		table.insert(hub.values, {
			get = function() return current end,
			set = function(value) show(value); changed(value) end,
		})
	end
	local frame = card(1, 122, page)
	words(frame, "PANIC", 11, 14, 10, -28, 14, THEME.Muted)
	words(frame, "Turns everything off and hides the menu", 11, 14, 26, -28, 14, THEME.Muted)
	local run = button({
		Name = "PanicButton", Text = "Panic", BackgroundColor3 = Color3.fromRGB(140, 35, 50),
		Position = UDim2.fromOffset(12, 46), Size = UDim2.new(1, -24, 0, 32),
	}, frame)
	local change = button({
		Name = "PanicKey", Text = "", BackgroundColor3 = THEME.Background,
		Position = UDim2.fromOffset(12, 82), Size = UDim2.new(1, -24, 0, 30),
	}, frame)

	-- Walking cat on or off
	do
		hub.cat = true
		local catCard = card(2, 58, page)
		catCard.ClipsDescendants = true
		local header = create("TextButton", {
			Name = "CatHeader", Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 58),
		}, catCard)
		words(catCard, "Walking Cat", 14, 14, 11, -110, 18)
		words(catCard, "Click here for cat settings", 11, 14, 32, -110, 14, THEME.Muted)
		local arrow = label({
			Text = "▼", TextSize = 10, TextColor3 = THEME.Muted,
			Position = UDim2.new(1, -90, 0, 0), Size = UDim2.fromOffset(20, 58),
		}, catCard)
		local open = false
		connect(header.Activated, function()
			open = not open
			arrow.Text = open and "▲" or "▼"
			tween(catCard, 0.2, { Size = UDim2.new(1, 0, 0, open and 232 or 58) })
		end)

		hub.catSpeed, hub.catColor = 45, 1
		words(catCard, "Speed", 11, 14, 64, -28, 14, THEME.Muted)
		slider(catCard, "CatSpeed", 82, 10, 150, 45, "", function(value) hub.catSpeed = value end)
		words(catCard, "Color", 11, 14, 112, -28, 14, THEME.Muted)
		local tints = { "White", "Orange", "Black", "Gray", "Pink", "Blue" }
		local function setColor(index)
			hub.catColor = index
			if hub.paintCat then hub.paintCat() end
		end
		local paint = picker(catCard, tints, 3, 132, setColor)
		table.insert(hub.values, {
			get = function() return hub.catColor end,
			set = function(value) paint(value); setColor(value) end,
		})
		local switch = button({
			Name = "CatSwitch", Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 18),
			Size = UDim2.fromOffset(44, 22), BackgroundColor3 = THEME.Background, ZIndex = 2,
		}, catCard)
		switch:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
		local knob = create("Frame", {
			Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2,
		}, switch)
		corner(knob, 8)
		local function show(value)
			hub.cat = value
			tween(knob, 0.15, { Position = UDim2.fromOffset(value and 25 or 3, 3) })
			tween(switch, 0.15, { BackgroundColor3 = value and GLOW_A or THEME.Background })
		end
		show(true)
		connect(switch.Activated, function() show(not hub.cat) end)
		table.insert(hub.values, { get = function() return hub.cat end, set = show })
	end

	hub.panicKey = Enum.KeyCode.P
	local waiting = false
	local function paint()
		change.Text = waiting and "Press a key... Backspace clears"
			or "Panic key: " .. (hub.panicKey and hub.panicKey.Name or "none") .. "  (click to change)"
	end
	paint()
	table.insert(hub.values, {
		get = function() return hub.panicKey or false end,
		set = function(value) hub.panicKey = value or nil; paint() end,
	})
	connect(run.Activated, function()
		if hub.runPanic then hub.runPanic() end
	end)
	connect(change.Activated, function()
		waiting = not waiting
		paint()
	end)
	connect(UserInputService.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or UserInputService:GetFocusedTextBox() then return end
		local key = input.KeyCode
		if waiting then
			if key == Enum.KeyCode.Backspace then
				hub.panicKey, waiting = nil, false
			elseif not (hub.keyUsed and hub.keyUsed(key)) then
				hub.panicKey, waiting = key, false
			end
			paint()
		elseif key == hub.panicKey and hub.runPanic then
			hub.runPanic()
		end
	end)

	-- Themes: swaps the two highlight colors everywhere in the menu
	do
		local c = Color3.fromRGB
		local themes = {
			{ name = "Purple", a = GLOW_A, b = GLOW_B },
			{ name = "Red", a = c(255, 65, 85), b = c(255, 165, 60) },
			{ name = "Blue", a = c(50, 125, 255), b = c(90, 240, 255) },
			{ name = "Green", a = c(35, 195, 115), b = c(175, 255, 90) },
			{ name = "Pink", a = c(255, 85, 185), b = c(255, 175, 225) },
			{ name = "Rainbow" },
		}
		local function id(color)
			return math.floor(color.R * 255 + 0.5) .. "," .. math.floor(color.G * 255 + 0.5)
				.. "," .. math.floor(color.B * 255 + 0.5)
		end
		-- Every color a theme can use, so we know what to replace
		local known = {}
		for _, theme in ipairs(themes) do
			if theme.a then known[id(theme.a)], known[id(theme.b)] = "a", "b" end
		end
		local wheel = {}
		for step = 0, 29 do
			local pair = { a = Color3.fromHSV(step / 30, 0.65, 1), b = Color3.fromHSV((step / 30 + 0.2) % 1, 0.5, 1) }
			wheel[step + 1] = pair
			known[id(pair.a)], known[id(pair.b)] = "a", "b"
		end

		local function swap(color)
			local role = known[id(color)]
			if role == "a" then return GLOW_A elseif role == "b" then return GLOW_B end
			return nil
		end
		local function change(object, property)
			local new = swap((object :: any)[property])
			if new then (object :: any)[property] = new end
		end
		local function recolor(object)
			if object.Name == "Cat" or object:GetAttribute("Swatch") then return end
			if object:IsA("UIStroke") then
				change(object, "Color")
			elseif object:IsA("UIGradient") then
				local points, changed = {}, false
				for index, point in ipairs(object.Color.Keypoints) do
					local new = swap(point.Value)
					changed = changed or new ~= nil
					points[index] = ColorSequenceKeypoint.new(point.Time, new or point.Value)
				end
				if changed then object.Color = ColorSequence.new(points) end
			elseif object:IsA("GuiObject") then
				change(object, "BackgroundColor3")
				if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
					change(object, "TextColor3")
				elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
					change(object, "ImageColor3")
				elseif object:IsA("ScrollingFrame") then
					change(object, "ScrollBarImageColor3")
				end
			end
			for _, child in ipairs(object:GetChildren()) do recolor(child) end
		end
		local function use(pair)
			GLOW_A, GLOW_B = pair.a, pair.b
			for _, child in ipairs(gui:GetChildren()) do recolor(child) end
		end

		local chosen = 1
		local function choose(index)
			chosen = index
			if themes[index].a then use(themes[index]) end
		end
		local themeCard = card(3, 104, page)
		words(themeCard, "THEME", 11, 14, 10, -28, 14, THEME.Muted)
		local names = {}
		for index, theme in ipairs(themes) do names[index] = theme.name end
		local paint = picker(themeCard, names, 3, 30, choose)
		table.insert(hub.values, {
			get = function() return chosen end,
			set = function(value) paint(value); choose(value) end,
		})

		local wait, step = 0, 0
		connect(RunService.Heartbeat, function(delta)
			if themes[chosen].a then return end
			wait += delta
			if wait < 0.2 then return end
			wait = 0
			step = step % #wheel + 1
			use(wheel[step])
		end)
	end

	-- Menu size and see-through
	do
		local menuCard = card(4, 130, page)
		words(menuCard, "Menu Size", 11, 14, 12, -90, 14, THEME.Muted)
		local zoom = window:FindFirstChildOfClass("UIScale")
		slider(menuCard, "MenuSize", 30, 60, 130, 100, "%", function(value) zoom.Scale = scale * value / 100 end)
		words(menuCard, "Transparency", 11, 14, 72, -90, 14, THEME.Muted)
		slider(menuCard, "MenuFade", 90, 0, 70, 0, "%", function(value)
			local amount = value / 100
			window.BackgroundTransparency = amount
			sidebar.BackgroundTransparency, content.BackgroundTransparency = amount, amount
			for _, pop in ipairs(pops) do pop.Parent.BackgroundTransparency = amount end
		end)
	end

	-- The key that opens and closes the menu
	do
		local keyCard = card(5, 70, page)
		words(keyCard, "OPEN / CLOSE KEY", 11, 14, 10, -28, 14, THEME.Muted)
		local pick = button({
			Name = "OpenKey", Text = "", BackgroundColor3 = THEME.Background,
			Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 30),
		}, keyCard)
		local waiting = false
		local function paint()
			pick.Text = waiting and "Press a key..." or "Open key: " .. CONFIG.ToggleKey.Name .. "  (click to change)"
		end
		paint()
		connect(pick.Activated, function()
			waiting = not waiting
			paint()
		end)
		connect(UserInputService.InputBegan, function(input)
			if not waiting or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			local key = input.KeyCode
			waiting = false
			if key ~= hub.panicKey and not (hub.keyUsed and hub.keyUsed(key)) then
				-- A moment later, so this same press does not also close the menu
				task.defer(function()
					CONFIG.ToggleKey = key
					paint()
				end)
			end
			paint()
		end)
		table.insert(hub.values, {
			get = function() return CONFIG.ToggleKey end,
			set = function(value) CONFIG.ToggleKey = value; paint() end,
		})
	end
end

---------------------------------------------------------------- HUD
do
	local hud = create("Frame", {
		Name = "Hud", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(220, 138), BackgroundColor3 = THEME.Background, BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
	}, gui)
	corner(hud, 10)
	create("UIStroke", { Color = THEME.Accent, Thickness = 1 }, hud)
	local function line(y)
		return label({
			Text = "", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 16),
		}, hud)
	end
	local health = line(8)
	local back = create("Frame", {
		Position = UDim2.fromOffset(12, 27), Size = UDim2.new(1, -24, 0, 8),
		BackgroundColor3 = THEME.Panel, BorderSizePixel = 0,
	}, hud)
	corner(back, 4)
	local bar = create("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, back)
	corner(bar, 4)
	local speed, ping, fps, people, region = line(42), line(60), line(78), line(96), line(114)

	-- Four signal bars for the lag meter
	local signal = {}
	for index = 1, 4 do
		signal[index] = create("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(1, -44 + index * 7, 0, 75),
			Size = UDim2.fromOffset(5, 3 + index * 3), BorderSizePixel = 0,
		}, hud)
	end

	-- Roblox does not tell the menu where the server is, so this is your own region
	region.Text = "Your region: checking..."
	task.spawn(function()
		local ok, code = pcall(function()
			return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(player)
		end)
		region.Text = "Your region: " .. (ok and code or "unknown")
	end)

	local frames, since = 0, os.clock()
	connect(RunService.RenderStepped, function()
		frames += 1
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid then
			local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
			health.Text = string.format("Health: %d / %d", math.ceil(humanoid.Health), humanoid.MaxHealth)
			bar.Size = UDim2.fromScale(ratio, 1)
			bar.BackgroundColor3 = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(60, 255, 120), ratio)
		end
		local velocity = root and root.AssemblyLinearVelocity or Vector3.zero
		speed.Text = string.format("Speed: %.1f studs/s", math.sqrt(velocity.X ^ 2 + velocity.Z ^ 2))

		local elapsed = os.clock() - since
		if elapsed < 0.5 then return end
		local delay = math.floor(player:GetNetworkPing() * 1000 + 0.5)
		local strength = delay < 80 and 4 or delay < 140 and 3 or delay < 220 and 2 or 1
		local color = strength >= 3 and Color3.fromRGB(60, 255, 120)
			or strength == 2 and Color3.fromRGB(255, 200, 40) or Color3.fromRGB(255, 60, 60)
		local words_ = strength == 4 and "Great" or strength == 3 and "Good" or strength == 2 and "Okay" or "Laggy"
		ping.Text = string.format("Lag: %d ms (%s)", delay, words_)
		for index, piece in ipairs(signal) do
			piece.BackgroundColor3 = index <= strength and color or THEME.Panel
		end
		fps.Text = string.format("Your FPS: %d", math.floor(frames / elapsed + 0.5))
		people.Text = string.format("Players: %d / %d", #Players:GetPlayers(), Players.MaxPlayers)
		frames, since = 0, os.clock()
	end)

	local shown = true
	local frame = card(6, 46, tabs["Settings"].page)
	words(frame, "HUD", 14, 14, 14, -90, 18)
	local switch = button({
		Name = "HudSwitch", Text = "On", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9),
		Size = UDim2.fromOffset(56, 28), BackgroundColor3 = THEME.Accent,
	}, frame)
	local function flip()
		shown = not shown
		hud.Visible = shown
		switch.Text = shown and "On" or "Off"
		switch.BackgroundColor3 = shown and THEME.Accent or THEME.Background
	end
	connect(switch.Activated, flip)
	table.insert(hub.switches, { name = "HUD", flip = flip, isOn = function() return shown end })
end

---------------------------------------------------------------- Notification settings
do
	local frame = card(7, 140, tabs["Settings"].page)
	words(frame, "NOTIFICATIONS", 11, 14, 10, -28, 14, THEME.Muted)
	local function option(key, text, x)
		local chip = button({
			Name = "note" .. key, Text = "", Position = UDim2.new(x, x == 0 and 12 or 4, 0, 30),
			Size = UDim2.new(0.5, -16, 0, 30), BackgroundColor3 = THEME.Background,
		}, frame)
		local function set(value)
			hub.notes[key] = value
			chip.Text = text .. (value and ": On" or ": Off")
			chip.BackgroundColor3 = value and THEME.Accent or THEME.Background
		end
		set(true)
		connect(chip.Activated, function() set(not hub.notes[key]) end)
		table.insert(hub.values, { get = function() return hub.notes[key] end, set = set })
	end
	option("join", "Join pop-ups", 0)
	option("leave", "Leave pop-ups", 0.5)
	words(frame, "How long pop-ups stay", 11, 14, 72, -28, 14, THEME.Muted)
	local TIMES = { 2, 4, 8 }
	local chosen = 2
	local function choose(index)
		chosen = index
		hub.notes.time = TIMES[index]
	end
	local paint = picker(frame, { "Short", "Normal", "Long" }, 3, 94, choose)
	paint(2)
	table.insert(hub.values, { get = function() return chosen end, set = function(value) paint(value); choose(value) end })
end

---------------------------------------------------------------- Active features list
do
	local shown = true
	local box = label({
		Text = "", TextSize = 13, AutomaticSize = Enum.AutomaticSize.XY, Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(0, 0), TextXAlignment = Enum.TextXAlignment.Left, Visible = false,
	}, gui)
	box.BackgroundColor3, box.BackgroundTransparency = THEME.Background, 0.2
	corner(box)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, box)

	local frame = card(8, 46, tabs["Settings"].page)
	words(frame, "Active Features", 14, 14, 14, -90, 18)
	local switch = button({
		Name = "ActiveSwitch", Text = "On", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9),
		Size = UDim2.fromOffset(56, 28), BackgroundColor3 = THEME.Accent,
	}, frame)
	local function flip()
		shown = not shown
		switch.Text = shown and "On" or "Off"
		switch.BackgroundColor3 = shown and THEME.Accent or THEME.Background
	end
	connect(switch.Activated, flip)
	table.insert(hub.switches, { name = "Active Features", flip = flip, isOn = function() return shown end })

	local wait = 0
	connect(RunService.Heartbeat, function(delta)
		wait += delta
		if wait < 0.2 then return end
		wait = 0
		local names = {}
		for _, entry in ipairs(hub.switches) do
			if entry.name ~= "HUD" and entry.name ~= "Active Features" and entry.isOn() then
				table.insert(names, entry.name)
			end
		end
		box.Visible = shown and #names > 0
		box.Text = "ACTIVE\n" .. table.concat(names, "\n")
	end)
end

---------------------------------------------------------------- Chat commands
do
	local TextChatService = game:GetService("TextChatService")
	local SHORT = {
		sit = "sitanywhere", aim = "gunautoaim", circle = "aimbotcircle", orbit = "orbitplayer",
		attack = "autoattack", dodge = "autododge", behind = "teleportbehind", keys = "keystrokes",
	}
	local function plain(text)
		return (string.gsub(string.lower(text), "[^%w]", ""))
	end
	local RED = Color3.fromRGB(255, 90, 120)

	local function run(message)
		local command, rest = string.match(message, "^;(%S+)%s*(.-)%s*$")
		if not command then return end
		command = string.lower(command)
		if command == "help" then
			notify(";fly ;noclip ;spin (any switch name)", GLOW_B)
			notify(";speed 50  ;flyspeed 80  ;jump 150", GLOW_B)
			notify(";circle  ;tp name  ;panic", GLOW_B)
		elseif command == "panic" then
			if hub.runPanic then hub.runPanic() end
		elseif command == "tp" then
			local wanted = string.lower(rest)
			for _, other in ipairs(Players:GetPlayers()) do
				local theirs = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
				local mine = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if wanted ~= "" and theirs and mine and (string.sub(string.lower(other.Name), 1, #wanted) == wanted
					or string.sub(string.lower(other.DisplayName), 1, #wanted) == wanted) then
					mine.CFrame = theirs.CFrame * CFrame.new(0, 0, 4)
					return
				end
			end
			notify("No player found called " .. rest, RED)
		elseif tonumber(rest) and hub.numbers[command] then
			hub.numbers[command](math.floor(tonumber(rest)))
			notify(command .. " set to " .. rest, GLOW_B)
		else
			local name = SHORT[command] or command
			for _, entry in ipairs(hub.switches) do
				if plain(entry.name) == name then
					entry.flip()
					notify(entry.name .. (entry.isOn() and " on" or " off"), GLOW_B)
					return
				end
			end
			notify("Unknown command. Type ;help", RED)
		end
	end

	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		connect(TextChatService.SendingMessage, function(message) run(message.Text) end)
	else
		connect(player.Chatted, run)
	end
end

---------------------------------------------------------------- Hover tips
do
	local TIPS = {
		["Speed"] = "Run faster", ["No Clip"] = "Walk through walls", ["Fly"] = "Move freely through the air",
		["Anti Fling"] = "Stops others launching you", ["Infinite Jump"] = "Keep jumping in mid-air",
		["Super Jump"] = "Jump much higher", ["Click TP"] = "Hold T and click to teleport",
		["Dash"] = "Press F to burst forward", ["Wall Climb"] = "Walk into a wall to climb it",
		["Walk on Air"] = "Invisible floor under your feet", ["Anti Ragdoll"] = "Stops knockdowns",
		["Auto Walk"] = "Walks where you look", ["Bunny Hop"] = "Hold Space to build speed",
		["Gun Auto Aim"] = "Locks the head nearest your mouse", ["Sit Anywhere"] = "Sit without a seat",
		["Auto Attack"] = "Uses your held tool over and over", ["Auto Dodge"] = "Hops away from armed enemies",
		["Orbit Player"] = "Circle the picked player", ["Teleport Behind"] = "Press G",
		["Spin"] = "Spin on the spot", ["Aimbot Circle"] = "Drag the slider to resize the ring",
		["Chams"] = "Highlights players", ["Skeleton"] = "Draws player bones", ["Name Tags"] = "Names and health",
		["Line Tracers"] = "Lines to players", ["Radar"] = "Small map of players", ["Aura"] = "Effect around you",
		["Wings"] = "Glowing wings only you see", ["Halo"] = "Glowing halo only you see",
		["X-Ray"] = "See through the map", ["Keystrokes"] = "Shows the keys you press",
		["CAMERA"] = "Choose your view", ["SKY"] = "Change the sky on your screen",
		["Follower Cat"] = "A pet that follows you", ["Walking Cat"] = "The cat on top of the menu",
		["Freecam"] = "Fly the camera around", ["Custom FOV"] = "Wider or narrower view",
		["Anti AFK"] = "Rejoins before the idle kick", ["HUD"] = "Health, speed and lag box",
		["NOTIFICATIONS"] = "Join and leave pop-ups", ["Active Features"] = "Lists what is switched on",
		["PANIC"] = "Turns everything off", ["THEME"] = "Menu colors",
		["DAMAGE BOOST"] = "Makes your hits stronger", ["Life Steal"] = "Heal when you hit",
		["Fire Hits"] = "Targets burn", ["Freeze Hits"] = "Targets slow down", ["Ground Slam"] = "Press X",
		["Fireball"] = "Click to shoot", ["Laser Beam"] = "Hold R", ["Shield"] = "Press C",
		["Damage Numbers"] = "See your damage", ["Kill Streaks"] = "Counts defeats in a row",
	}
	local GuiService = game:GetService("GuiService")
	local tip = label({
		Text = "", TextSize = 12, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24),
		ZIndex = 50, Visible = false,
	}, gui)
	tip.BackgroundColor3, tip.BackgroundTransparency = THEME.Background, 0
	corner(tip, 6)
	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, tip)
	local over
	for _, tab in pairs(tabs) do
		for _, holder in ipairs(tab.page:GetChildren()) do
			if not holder:IsA("GuiObject") then continue end
			for _, child in ipairs(holder:GetChildren()) do
				local text = child:IsA("TextLabel") and TIPS[child.Text]
				if text then
					connect(holder.MouseEnter, function() over, tip.Text = holder, text end)
					connect(holder.MouseLeave, function()
						if over == holder then over = nil end
					end)
					break
				end
			end
		end
	end
	connect(RunService.RenderStepped, function()
		local page = over and over.Parent :: any
		tip.Visible = over ~= nil and window.Visible and page.Visible and page.Parent.Visible
		if not tip.Visible then return end
		local mouse = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()
		tip.Position = UDim2.fromOffset(mouse.X + 14, mouse.Y + 14)
	end)
end

---------------------------------------------------------------- Search bar
do
	local search = create("TextBox", {
		Name = "Search", Position = UDim2.new(1, -300, 0, 7), Size = UDim2.fromOffset(218, 26),
		BackgroundColor3 = THEME.Panel, BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 13,
		TextColor3 = THEME.Text, PlaceholderText = "Search features...", PlaceholderColor3 = THEME.Muted,
		Text = "", ClearTextOnFocus = false,
	}, titleBar)
	corner(search)
	local results = create("Frame", {
		Position = UDim2.new(1, -300, 0, 40), Size = UDim2.fromOffset(218, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0, Visible = false, ZIndex = 20,
	}, window)
	corner(results)
	create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, results)

	local function open(tabName, target)
		selectTab(tabName)
		search.Text = ""
		task.wait() -- let the tab lay itself out first
		local page = tabs[tabName].page
		local zoom = window:FindFirstChildOfClass("UIScale").Scale
		local down = (target.AbsolutePosition.Y - page.AbsolutePosition.Y) / zoom + page.CanvasPosition.Y
		page.CanvasPosition = Vector2.new(0, math.max(down - 8, 0))
	end

	local function find(query)
		for _, child in ipairs(results:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		local count, seen = 0, {}
		for tabName, tab in pairs(tabs) do
			for _, holder in ipairs(tab.page:GetChildren()) do
				if holder:IsA("GuiObject") then
					for _, object in ipairs(holder:GetDescendants()) do
						local text = (object:IsA("TextLabel") or object:IsA("TextButton")) and object.Text or ""
						if count < 8 and not seen[holder] and string.find(string.lower(text), query, 1, true) then
							seen[holder] = true
							count += 1
							local choice = button({
								Text = "  " .. text .. "  |  " .. tabName, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = count,
								TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
								BackgroundColor3 = THEME.Panel, ZIndex = 21,
							}, results)
							choice.Activated:Connect(function() open(tabName, holder) end)
						end
					end
				end
			end
		end
		results.Visible = count > 0
	end

	connect(search:GetPropertyChangedSignal("Text"), function()
		local query = string.lower(search.Text)
		if query == "" then
			results.Visible = false
		else
			find(query)
		end
	end)
	connect(minimizeButton.Activated, function()
		search.Text = ""
	end)
end

---------------------------------------------------------------- Menu button and window controls
-- A plain square with no border
local openButton = create("TextButton", {
	Text = "MENU", Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = THEME.Text,
	BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, AutoButtonColor = false, Visible = false,
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(56, 56),
}, gui)

local loaded = false
local function toggle()
	if loaded then window.Visible = not window.Visible end
end

local buttonStart, dragged
draggable(openButton, function()
	buttonStart, dragged = openButton.Position, false
end, function(delta)
	if delta.Magnitude > 6 then dragged = true end
	if dragged then openButton.Position = moved(buttonStart, delta) end
end)
connect(openButton.Activated, function()
	if not dragged then toggle() end
	dragged = false
end)
connect(closeButton.Activated, toggle)
connect(UserInputService.InputBegan, function(input)
	if input.KeyCode == CONFIG.ToggleKey and not UserInputService:GetFocusedTextBox() then toggle() end
end)

local windowStart
draggable(titleBar, function() windowStart = window.Position end, function(delta)
	window.Position = moved(windowStart, delta)
end)

local minimized = false
connect(minimizeButton.Activated, function()
	minimized = not minimized
	sidebar.Visible, content.Visible = not minimized, not minimized
	window.Size = UDim2.fromOffset(CONFIG.Width, minimized and 40 or CONFIG.Height)
	minimizeButton.Text = minimized and "+" or "–"
end)

gui.Destroying:Connect(function()
	for _, connection in ipairs(connections) do connection:Disconnect() end
end)

---------------------------------------------------------------- Walking cat
-- Drawn from small rectangles, so nothing needs uploading
do
	local WIDTH, HEIGHT = 61, 89
	local COLORS = {
		Color3.fromRGB(254, 254, 253), Color3.fromRGB(196, 195, 194), Color3.fromRGB(228, 227, 226), Color3.fromRGB(160, 159, 158), Color3.fromRGB(122, 122, 121), Color3.fromRGB(92, 92, 89), Color3.fromRGB(38, 38, 37), Color3.fromRGB(232, 158, 170), Color3.fromRGB(168, 172, 70)
	}
	-- The animation is 20 frames long. ORDER says which picture each one uses
	local ORDER = { 1, 2, 3, 4, 5, 6, 7, 8, 1, 9, 10, 4, 11, 6, 12, 13, 1, 2, 10, 4 }
	-- Five characters make one rectangle
	local FRAMES = {
		[====[3($$.1)$$+2)$$-3)&$/6)$$00*$$-1*%0#3*$$'4*$$%5*$$-6*%$/8*$$0/+$$00+$$%3+&/#6+$$%7+$$-8+%$/:+$$.X+&$0/,$$/0,$$'6,$-#7,$$%8,$$-9,%$/;,$$0R,$$.S,$$0T,,$/],$$0/-$)-0-$(#7-$*#8-$$%9-%$-;-%$/=-$$.E-%$.P-$$0Q-&$/T-($-Y-$$+Z-&$-]-$$/^-$$08.$)#9.$$%:.%$-<.%$/>.$$.D.$$.E.$%/F.$$.N.$$0O.%$/Q.%&-S.$$+T.%$-V.$$+W.$$)X.$$%Y.%$'[.%,#].$$'^.$$-_.$$09/$'#:/$$);/&$->/$$/?/$$.B/$$.C/$$0D/$$/F/&$0L/$$.M/%$/O/$1-P/$&-S/%$-U/$$)V/$$'W/'.#]/$)#^/$$)_/$$/:0$&#;0$$+<0&--?0'$/C0),-I0'$/M0%$-S0$$+T0$$'U0%+#^0$$#_0$$*;1$%%?1$$/@1&*-I1%+-K1%$/M1$$+N1$.-Q1$$+R1$$%S1%'#^1$$'_1$$,02$%'?2$+-K2&+-P2$$+Q2$$'R2$%#^2$$#_2$$$/3$$/93$$':3$$);3$$+P3$$)Q3$$#^3$$'_3$$*/4$%004$$%74$$'84$$)94$$+:4%(-P4$$+Q4$$)R4$$'^4$$+05$$+75$$+85%&-P5%,-R5$$+S5$$'T5$%#]5$$'^5$%0/6$$.06$$-66$$)76$'-R6$+-S6$$+]6$$+07$$/17$$'27%%#47$$#57$$)67$'-S7$*-T7$$)[7$$#\7$$%]7$$/08$%018$$)48$$)58$$-88$%-98$$/@8%$+B8$&-T8$)-U8$$)V8$$#[8$$'\8$%/]8$$019$$/29$$'39$$+49$$/59$$+99$$-:9%$/@9$$'A9$$%C9'$-G9&$/J9$%-U9$(-V9$$%[9$$-1:$$02:'$-7:$%/8:$$+9:$$%::$$);:$%+<:%$->:$$+?:$$%@:$(#A:$$'C:%$-E:$$/F:$$+G:$$)H:$%3I:$$-K:$$+L:%%-V:$'-W:$$'X:%%#Z:$$)[:$$/2;($/8;%$/:;$$+<;$$/=;$$)>;$$'?;$$#A;$'#B;$$)C;$$-D;$$/E;$$+F;$$%G;$$3I;$$+J;$%/K;$$-W;$$+Z;$$/[;$$00<$$01<$$/2<$$+3<($)8<%$+:<%$-<<$$)=<%%#?<$$'B<$&#C<$$)D<$$-E<($/K<'$/W<&$-Z<$$0/=$$00=$$-1=$$%2=*5#9=$$':=$$%;=%%#?=$$#C=$&#D=$$%E=$$)F=$$+G=+$-O=$$+W=$$-X=%$/.>$$0/>$$-0>%2#9>$$-:>$$)=>$$)>>$$-?>$$+D>$$#E>$$'F>$Y#G>'$'K>%$%M>'$'Q>%$%S>$$)T>&$+W>$$%X>$$+Y>$$0-?$$0.?$$//?$$'9?$$):?$&-;?$$+<?%$->?$$)??%$-A?$$)B?$$'D?$$)E?$$+G?22#V?%-#X?$$)Y?$,/-@$$/.@$$)/@$.#9@$3#;@$$-<@%%1>@%$'@@$$)A@$$/B@%%-D@$$-E@$$%X@$$%,A$$0-A$$-.A$,#;A$$)>A$$1?A$$%@A$$'AA$$%DA$$'EA$W#XA$(',B$%/-B$$%:B$$);B$$/<B$$+=B&$)@B$%+AB$$-BB$$%CB%$#ZB$'0-C$$':C$0#;C$$)<C'$-AC$$'BC$2#CC$$'DC$V#+D$'0,D$%--D$&#;D*/#CD$V#,F$&/XF$$%-G$$'XG$$)-H$$)XH$$+YH$$0,I$$0-I$$-VI$&#WI$$'XI$%/YI$$.-J$%/.J$$)WJ$$+.K$%//K$$'WK$$-XK$$0-L$$./L$$-VL$$%WL$$/.M$$./M$$/0M$$-1M$$'VM$$-WM$$0/N$$.0N$$/1N$$-GN)1#MN)&#SN%$#UN$$-VN$$/1O%$/3O$$%4O($#SO$$#TO$$-UO$$/2P$$03P$$/4P$$-5P$$%6P&$#9P%$';P&$%>P$$'?P&$#SP$$+TP$$/4Q$$05Q$$/6Q$$+7Q&$):Q%$%<Q%$)>Q$%-?Q$$'@Q%$#MQ'$#QQ$$'RQ$$-SQ$$/6R$$07R$$+8R$$'9R%'#;R&$#?R$%%@R$$#AR%$'MR%$#OR$$+PR$%-QR%%/4S$$.5S$$+6S$$'7S%(#;S$$'<S$$+=S$$'>S$$+@S$$+AS$$-BS$$'MS$$)NS$$-OS$$/SS$$/TS$$03T$$.4T$$%5T%*#;T$$#<T$$%=T$$/>T$$)?T%<#AT$$'BT$G#MT%$%OT%(#QT%$'ST$$%TT$$+UT$$/VT$$02U$$03U$$%4U$)#;U$$'<U%$+>U$<#AU$F#MU%'#QU''#UU$$'VU$$+WU$$/1V$%.2V$$)3V$'#9V$$#:V$%+;V$$-<V$$)=V$=#UV%)#WV$$)XV$$/2W$$'9W$%+;W$$'<W$<#WW$*#XW$$-YW$$01X$$-2X$$#7X$%#8X$$):X%;#XX$$%YX$$/1Y$$/2Y$$%8Y$$'9Y$9#MY$%#NY$$'OY$$)PY$$+QY$$)RY&$#XY$'#YY$$-1Z$$02Z$$-3Z$$'7Z$$'8Z$8#NZ$$+OZ$&/PZ%$0RZ$$/SZ$$)TZ$$#YZ$$+2[$$03[$$-4[$$)5[$$%6[$$-7[$%)M[$$'N[$.-P[$$.S[$$/T[$$+Y[$$)Z[$$04\$$05\%$/G\$:#H\&%#K\$$#L\$$'M\$$+P\$$0T\$$/U\$$%V\$&#Y\$$+5]$$/6]$(-7]$&+K]$$'L]$$+M]$/-O]$(-P]$)/T]$$0U]$%-X]$$'Y]$$-4^$$05^$)-H^$'#I^$$#J^$$%K^%1-T^$$.W^$$+X^$$/Y^$$.3_$$04_$%/I_$$'J_$$+U_$$0V_$$-W_$$.3`$&/7`$$)I`$$)J`$,-4a$$-7a$$%Ia$$+2b$%04b$$+6b$$+7b$0#Hb$$'Ib$(-Ob$(/3c$)-4c$%-6c$$%Hc$$%Pc$$02d$(/5d$$)6d$,#Hd$&'Pd$%.4e$$+5e$$'We%$.4f$$%5f$)#Nf$(/Vf$$0Wf$*-Xf$$+Yf$$)4g$$'Hg$.#Ig$$+Og$$0Ug$$.Vg$$/Xg$(-Yg$$+Zg$$*4h$$#Ih$$)Uh$$/Vh$)-Yh$%-Zh$%/2i$$.3i$%/4i$$'Ii$$'Ji$%+Mi$'/Oi$$,Ti$%/Ui$)-4j$$%Ij$)#Oj($/Yj$%/Zj$$.3k$%04k$$+Jk$$)Nk*(-4l$$/5l$$%Jl$%%Kl$%-Ll$&/Xl$$/Yl$$04m$$05m$$/6m$$'?m$$)@m$$#Mm$'-Wm$$/Xm$$05n$$06n$$->n$$'?n$$/@n$$'Jn$$)Kn$&/Vn$$/Wn$$06o$$/7o$$-8o$$%9o$$'>o$$-?o$$+@o$-#Jo$$+Lo$%-Uo$$/Vo$$07p%$/9p$$+:p&$)=p$$+>p$$/?p$&#Ip$$%Jp$$/Np($-Sp%$/Up$$.8q$$09q%$/;q%$-=q$$/>q$$%Iq$$-Jq&$0Mq($/Rq$$09r$$0:r&$/=r$$->r$$#Hr$$)Ir$$08s$$.9s%$+;s$$)<s$$+=s$$/>s$%-?s$$'Gs$$%Hs$$/8t$$+9t($#?t$$)Ft$$'Gt$$/7u$%08u$$%9u)$'?u$'#Eu$$'Fu$$-Gu$$08v$$+9v$$#:v&%1=v$$'>v$&#Dv$$'Ev$$-Fv$$08w$$/9w$$'=w$%#Cw$$%Dw$$-Ew$$08x$$.9x$$-:x$$%;x%$#Ax$$%Bx$$-Cx$$/:y$$0;y%$+=y$$%>y$$)?y$$+@y$$-Ay%$0<z'$0]====],
		[====[1)$$-2)$$+3)%$/5)$$00*$$-1*%/#3*$$'4*$$)5*&$/8*$$.0+$$)3+%0#5+$$'6+$$+7+%$/9+$$0W+%$0/,$$.0,$$%5,%-#7,$$)8,$$-9,%$/R,$$0S,,$/\,$$0],$$./-$$-0-$(#7-$*#8-$$%9-$$-:-%$/<-$$0E-$$0F-$$.O-$$0P-'$/T-&%-W-%$-Y-&$+\-$$-]-%$//.$$+8.$)#9.$$%:.$$-;.%$/=.$$0D.$$0E.$%/N.&$/Q.&%-W.$$)X.$$'Y.',#].$$'^.$$/_.$%0//$&-9/$'#:/$$);/%$-=/%$/?/$$.C/$$0D/$/-F/&$.L/$$.M/%$/O/$1-P/$&-T/$$-U/$$)V/$$'W/%.#]/$)#^/$$%:0$$';0$$+<0&--?0%%/A0$$/B0%.-E0%--G0%$/I0%$0K0$%/L0&/-Q0%$-S0$$)T0$$'U0%+#^0$$#_0$$$:1$%#;1$%%A1$*-G1&+-J1$$/Q1$$-R1$$%S1%'#^1$$'_1$$,/2$%/02$$'?2%)-J2%+-P2$$)Q2$$'R2$%#^2$$#03$$%93$$':3$$);3$$+P3$$'Q3$$#^3$$'/4$%004$$+74$$'84$$)94&(-P4$,-Q4$$)R4$$%^4$$+05$$-75$$)85$'-Q5%+-S5$$%T5$%#]5$$'^5$$.06$$/16$%'26$&#56$$'66$$)76$'-S6$$+]6$$+07$$057$$+67$(-S7$*-T7$$%Y7%&#[7$$#\7$$%]7$$018$$)38$$#48$$)58$'-?8$$-@8%$)T8$)-U8$$%V8$$#[8$$'\8$$/19$$/29$$'39$$-49$$/89%$+:9$$-;9$$/?9$$+@9$(#A9$%'G9$$-H9$%3I9$$/U9$(-V9$$%[9$$-\9$$01:$$.2:%%/4:$$+7:$$/8:$$+9:%$%;:$$)<:$%/=:$$->:$$)?:$&#E:$%-F:$$)G:$%3I:$$3J:$&/K:$$-V:$'-W:$$%X:%$#Z:$$%[:$$/1;$$04;$$/7;$$-8;%$/:;$$-;;$%+=;$$)>;$%#A;$'#B;$$)C;$$-D;$$/F;$$3H;%$-K;$$/W;$%-X;$$'Y;$$#Z;$$//<$$.0<$$/1<$$+2<$$%3<$$'4<'$%8<%$):<$$+<<$$%=<$%#B<$&#C<$$%D<$$+E<&$/H<$$-I<$$/K<$$-L<&$/X<$$-Y<$$+Z<$$0/=$$/0=$$%1=+4#9=$$':=$$);=%$#>=$$)?=$$'C=%$#E=%$%G=$$)H=-$+R=$$-W=$$+X=$$/Y=$$0.>$$./>$$%0>$2#9>$$+:>$%-;>$$'<>$$)=>$$+>>%$-@>$$)C>$$#D>%$'F>'D#J>$$'K>$B#L>%$'N>%7#P>)$'V>$$%W>$$'X>$$)Y>$&/-?$$0.?$$)/?$0#9?$$';?$$/<?$$+=?$%1>?$$'??$&%@?%$-B?$$%C?$$'D?$$-E?$$%J?$B#L?%7#P?*1#W?$/#X?$$'-@$$/.@$$'9@$3#:@$%);@$$+<@$$1>@$$%@@%$%B@$%-C@$$/D@$$)E@$Y#X@$+#Z@$&0,A$%0-A$$+.A$,#;A$$/<A$$)=A$$%>A$$'@A$$%AA$%)CA$$%DA$Y#YA$$--B$$%:B$$';B$$+<B$$/=B'$-BB$$'CB$Y#YB$'),C$$--C$$':C%0#<C$$'=C&$%@C$$'AC%2#ZC$$/+D$'0,D$%+-D$'#<D(/#ZD$'0,F$$-YF$%+,G$&/-H$$%XH$$%YH$%/-I$$+XI$$+,J$$.-J$$/.J$$'XJ$%/YJ$$.-K$$0.K$$+WK$$%.L$$//L$$)WL$$-XL$$0.M$$./M$$/0M$$)PM'&#TM%$#VM$$)WM$$//N$$.0N$$/1N$$+2N*$#TN$$#UN$$'VN$$/0O$$.1O$$/2O$$+3O)$#TO$$'UO$$/VO$$02P$$03P$$-4P$$%5P'$#9P$%%:P&$)=P$$+>P$$%?P%$#PP&$#SP$$)TP$$-UP$$04Q%$/6Q$$)7Q$$%8Q$$):Q$$%;Q%$#=Q$$'>Q$$+?Q$$%@Q$$#PQ$$#QQ$$'RQ$$-SQ$$05R$$06R$$/7R$$)8R$$'9R%'#;R%$'=R$$#>R$$-?R$$)@R$$%AR$$'BR$$#NR$$'OR$$)PR$%-QR$$/RR$$04S$$05S$$+6S$$'7S%(#;S$$'<S$$+=S$$)>S$$+?S$$%@S$$)AS$$-BS$$)LS$,#MS$$%NS$$+OS$$-QS$$+RS$$)SS$$-TS$$0US$$.3T$$-4T$$'5T%*#;T$$#<T$$'=T$$->T$$%?T%<#AT$$'BT$G#MT%$'OT((#TT$$%UT$$-VT$$/2U$$-3U$$'4U$)#;U$$'<U$$+=U$$%>U$=#AU$G#MU%(#TU%(#VU$$%WU$$/1V$$.2V$&%3V$'#9V$$#:V$$);V$$+<V$$%=V$=#VV$+#WV$$%XV$$/1W$$,9W%$+;W%<#WW$(#XW$$)YW$$/1X$%07X$%#8X$$'9X$$%:X$;#XX$(#YX$$-ZX$'02Y$$+8Y%(#OY$$)PY$$+QY$$)RY$$%SY$$#YY$$)2Z$$/3Z$$)7Z$$'MZ$%#NZ$$)OZ$$/PZ%$0RZ$$/SZ$$-TZ$$'UZ$$#YZ$&%3[$$04[$$/5[$$)6[$$-7[$(+N[$$+O[$)-P[$$0S[$$0T[$$-U[$$'5\%$/L\$$'M\$$+N\$.-P\$)/T\$$0U\$$)W\$$'4]$$.5]$$/6]$(-K]$$'L]$$+M]$0-U]$$-W]$$#X]$$'Y]$$+4^$%/5^$$-8^$$'9^$4#J^$$%K^%1-U^$$/V^%$%X^$$/Y^$$.3_$$05_$$+8_$3#F_%7#H_$'#I_$$'J_$.-V_$$-W_$$.3`$$/4`%%-7`$$)I`$%)3a$,-7a$$%Oa$)/2b$$04b$$+5b$%-6b$$+7b$0#Ib$$+Pb$%02c$'/4c$%-6c$$'Hc$('Ic$'-5d$$%6d$,#Pd$$.Wd$$.4e$$)5e$*#Ue$$.Ve$$-We$$/Xe$$,4f$$'Uf$$-Vf$$+Wf%(-Yf$$,2g$%04g$&#Ig$$+Ng$'/Og$&0Tg$$.Ug$%/Vg$$-Yg$'/Hh$-#Ih$$)Th$$0Vh$%+Ii$$'Si$$0Ti$$/Ui$'-3j$$/4j$$%Ij$)#Jj$$+Mj$&/Oj($/Tj$(-Vj$'-3k$$04k$$-Jk$%)Nk)(-Wk$$+Xk$$-Yk$$04l$$/5l$$)Kl$%-Ll$&/Wl$$-Xl$$/4m$$05m$$/6m$$'?m$$)@m$%'Jm$%%Mm$'-Um$$+Wm$$/5n$$06n$$-?n$%-Kn$'/Un%$/Wn$$.6o$$07o$%/8o$$%9o$$'>o$$'@o$-#Jo$$+Lo$%-To$$/Uo$$08p$%/9p%$+;p$$)<p$$+=p$$)>p$$-?p$$+Ip$$'Jp$%/Np%$-Pp$$/Qp$$-Rp%$/Tp$$.9q$$/:q'$->q$$/?q$$'Iq$$+Lq&$/Oq&$09r$$.:r%$/<r$$-=r$%/>r$$-?r$+#Hr$$'Ir$$/Jr$$.<s$$0>s$$%Fs$%#Gs$$'Hs$$/Is$$0;t$$.<t$$-=t$$%>t$&#Gt$$+Ht$$0:u$$0;u$$)<u%%#Fu$$)Gu$$09v$$0:v$$+;v$$#Ev$$)Fv$$/9w$%/:w%$%<w$$'=w$$#>w$$'Dw$$)Ew$$/:x$$+;x$%-<x$$#=x%$%Bx$$%Cx$$-Dx$$09y$$.:y$$/<y$$'=y$$->y$$%@y$$%Ay$$-By%$0;z$$0<z$$-=z%$/?z$$-@z$$0]====],
		[====[2($$04($$.1)$$/2)$$)3)$$+4)%$/6)$$07)$$.0*$$01*$$%2*%1#4*$$%5*$$+6*&$/0+$$+1+$-#4+%/#6+$$%7+$$-8+%$/:+$$.T+%$0V+$$.W+($/\+$$0/,$%.0,$$)6,$-#7,$$%8,$$+9,$$-:,%$/Q,$$.R,'$/V,)$-\,%$/^,$$00-$'%7-%*#9-$$+:-$%-;-%$/=-$$.D-%$0O-$$0P-%$/R-%&-T-$$+U-&$-X-$$+Y-$$)Z-'$%^-$$-_-$%0/.$$09.$$';.%%-=.$$/>.$$0C.$$0D.$$/E.$$0M.$$0N.$$/O.$2-P.%&-T.$$-U.$$+V.$$)W.$$'X.'-#\.%(#^.$$%//$'/9/$'#:/$$%=/$/->/$$/?/$$0B/$$0C/$$/D/$0-E/$$/F/$$0G/$$.L/%$/N/$0-T/$$%U/$$'V/%-#^/$%'_/$%*:0$&#;0$$%<0$$->0$--?0&$/B0%,-E0%--G0($/L0%.-R0$$)S0$$'T0%)#01$%);1$$#<1$%+?1$$/@1%)-G1(*-P1$$+Q1$$%R1%%#^1$$%;2$$'?2$*-P2$$'Q2$%#^2$$+/3$$003$$+93$$':3$$);3$$+<3$,-P3$$%R3$$#S3$$'\3$%#]3$$%^3$%004$$-74$$#84$$%94&(-P4$,-Q4$$+R4$$'S4$$#]4$$+05$$/15$$%75$$)85$*-Q5$+-R5$$+S5$$'\5$$']5$$-06$%016$$)66$$%76$)-R6$*-S6$$+T6$$'U6$%#\6$$)]6$$017$$-47$$#57$$)67$&-@7$$-A7$$+S7$)-T7$$)\7$$-18$$/28%$'48$$+58$%-@8$$)A8$$%G8%%-I8$$+J8%&-T8$(-U8$$)X8%&#Z8$$#[8$$)\8$$019$$029$$)39$$+49$$/99%$/;9$$-?9$$%@9%%#B9$$+C9$%-I9$$-U9$(-V9$$%W9$$#Z9$$'[9$$.1:$$.2:%$/4:$$-5:%$/9:$%-::%$/>:$$%?:$&#B:$$)E:$%-F:'$/V:$&-W:$$%Z:$$+/;$$00;$$/1;$$+2;%$)4;&$+:;%$-=;$$%>;$%#@;$$'A;$&#B;$$'C;$$+F;$%-G;$$+H;&%-K;%$/M;$%-W;$$-X;$$'Y;$$)Z;$$0.<$$0/<$$-0<$$%1<(5#6<$$'7<($%<<%$#@<$%#B<%%#D<$$)E<$$+G<$$-K<$$-L<$$/N<$$/W<&$/-=$$0.=$$//=$$'0=$3#6='6#:=$%-;=$$'<=$$#==$$%>=$$)?=$$%D=%$#F=$$'G=$$%H='$)L=%$%N=)$)T=$$+V=$$+W=$$)X=$$/Y=$$0->$$/.>$$%/>$0#;>$%/<>$$+=>$$->>$$+?>%$-A>$$)B>$$'C>$$#D>$$+E>$%'F>24#U>%$'W>$0#X>$$)Y>$%/,?$%0-?$$-.?$-#:?$$'<?$%-=?$$%>?%$'@?$$)A?$%-B?$$/C?%$-U?%/#X?$$'-@$$%:@$3#;@$$'=@'$-B@$$+C@$$'D@%Y#X@$+#Y@$&-Z@$,0,A$%--A$$';A%2#=A$$'>A'$%BA%4#+B$(0-B$(#=B(1#,C$%+YC$%),E$$-YE$$+,F$&/YF$$--G$$)YG$&/-H$$-XH$$',I$$.-I$$/.I$$%XI$$)-J$$0.J$$+XJ$$-YJ$$0-K$$..K$$//K$$%UK$$'VK$$#WK$$)XK$$/.L$$0/L$%/UL$%#VL$$'WL$$/XL$$00M$$-VM$$-WM$$00N$$/1N$$-2N$$'3N&$#UN$$+VN$$/1O$$02O$$-3O$$%4O%$#FO*0#MO(%#RO%$#TO$$+UO$$/3P$$04P$$-5P$$)6P$$%7P$%)8P'$-<P$$+=P$$)>P'$#RP$$%SP$$-TP$$/5Q$$/6Q$$-8Q($%=Q$$+>Q$$)?Q&$#MQ&$#PQ$$%QQ$$-RQ$%04R$$,5R$$'6R&+#9R&&#<R$%'=R$$%>R$$-?R$$'@R&$%CR$$'MR$$#NR$%)OR$$-PR%$/SR$$03S$$/4S$$%5S$*#=S$$->S$$)?S$=#@S$$%AS$$)BS$$-CS$$%MS$$'OS$$%PS$$'QS$$%RS$$)SS$$+TS$$-US$$02T$$03T$$+4T$(#<T$$%=T$$+>T$?#@T'<#MT*(#TT$$'UT$$+VT$$/WT$$.2U$$-3U$&#9U$$':U$$);U$$+<U$$)=U$$'TU%)#VU$$%WU$$/XU$$01V$%02V$%+9V$$-:V$$+;V$$'<V%<#VV$+#WV$$%XV$$/9W$$':W%;#WW$*#XW$$)YW$$01X$$.2X$$/3X$$'9X$:#XX$%'YX$%/2Y$$03Y$$-4Y$$)MY$%#NY$$'OY$$)PY%$%RY%$#3Z$$04Z$$/5Z$$-6Z$$+7Z$$)8Z$$#NZ$$+OZ&$/RZ$$-SZ$$'XZ$&#YZ$&-5[$$.6[$$/7[$'-8[$''M[$$)N[%*-P[$+/R[$$0S[$$/T[$$'U[$%#5\$$06\$$-F\%:#H\'$#L\$$%M\$0-S\$$0T\$$+4]$$05]$$/6]$$+H]$$'I]%$#K]$$+L]$2-T]$$/U]$$%X]$$)Y]$$/4^$$/5^%'-H^$(#I^$$#J^$$)K^$3-T^$$0U^$$-V^$$'W^$$+X^$$/3_$$04_$(-7_$%+8_$3#I_$$%J_$--U_$$0V_$$/W_$$03`$&/I`$$)2a$(07a$$)Ia$&+5b$$-6b$$)7b$/#Nb$(-Ob$(/3c$$-5c$$)6c$-#Hc$''Pc$%03d$%/4d$$+5d$*#Id$&-Td$$.Ud$--Vd$$)Wd$$.4e$$'Pe$$.Te$$-Ve%*-Xe$$03f$$-4f$%#Tf$&/Xf$)/Yf$&03g$&/Hg$.#Ig$$+Ng$'/Og$&04h$$%Ih$$%4i$$+Ii$+#Ji$$+Mi$'/Ri$$.Si$$/Ti$)-Yi$%.3j$$04j$$-Jj$%%Oj$*-Pj&$/Sj$(-4k$$/5k$$%Nk$(-Pk&(-4l$$05l$$-Jl$&'Ll$&/Vl$$-Wl$$/Xl$$.5m$$/6m$$-?m$$%@m$$'Am&.#Mm$&-Vm$$/Wm$$06n$$/7n$$)?n$$+@n$%%Kn$&/Un$$/Vn$$07o$$/8o$$-9o$$%:o'$'?o$&-Jo$$)Lo$$-So$$/To$$0Uo$$.8p%$/:p&$-=p%$+@p$$'Jp$$+Lp&$/Pp%$/Rp$$0Sp$$.9q$$0:q$$/;q&$->q$%/@q$+#Iq$$%Jq$$/Lq'$0Pq$$.:r$$0;r%$/=r$$-?r$$+Hr$$'Ir$$-Jr$$0<s$$.=s$$/>s$$-?s$$'Fs$$'Gs$$#Hs$$+Is$$/<t$$0=t$$->t$$'?t$)#Ft$$#Gt$$'Ht$$/;u$$0<u$$+=u%%#Fu$$'Gu$$/Hu$$0:v$%0;v$$-<v$$#Dv$$#Ev$$%Fv$$/;w$$+<w%$'>w$$#Dw$$)Ew$$/:x$$.;x$$/<x$$'=x$$#>x$$%Ax%$#Cx$$)Dx$$0;y$$0<y&$+@y$$'Ay$$)By$$+Cy$$.<z$$0=z$$.>z$$/?z$$-@z$$/Az$$0]====],
		[====[3($$.1)$$+2)$$-3)&$/6)$$00*$$-1*%0#3*$$'4*$$%5*$$-6*%$/8*$$0/+$$00+$$%3+&/#6+$$%7+&$/:+$$.X+&$0/,$$/0,$$'6,$-#7,$$)8,$$-9,%$/;,$$0R,$$.S,$$0T,,$/],$$0/-$)-0-$(#7-$*#8-$$%9-%$-;-%$/=-$$.E-%$.P-$$0Q-&$/T-($-Y-%$+[-%$-]-$$/^-$$08.$)#9.$$):.%$-<.%$/>.$$0D.$$.E.$%/F.$$.N.$$0O.%$/Q.%&-S.$$+T.%$-V.$$+W.$$)X.$$%Y.&$'\.%*#^.$$-_.$$09/$'#:/$$);/&$->/$$/?/$$0B/$$.C/$$0D/$$/F/&$0L/$$0M/%$/O/$1-P/$&-S/%$-U/$$)V/$$'W/(,#^/$$)_/$$/:0$&#;0$$+<0&--?0'$/C0(,-H0($/M0%/-S0$$+T0$$'U0%+#^0$$#_0$$&;1$%%?1$$/@1&*-H1&+-K1%$/Q1$$+R1$$%S1%'#^1$$'_1$$,02$%'?2$+-K2%+-P2$$+Q2$$'R2$%#^2$$#_2$$$/3$$/93$$':3$$);3$)-P3$$)Q3$$#^3$$'_3$$,/4$&004$$%74$$'84$$)94%'-P4$$+Q4$$)R4$$'^4$$+05$$+75$$+85$(-P5%,-R5$$+S5$$'T5$%#\5$%#]5$$'^5$%006$$-66$$)76$'-R6$+-S6$$+]6$$-07$$/17$$'27%%#47$$#57$$)67$%-S7$*-T7$$)\7$$)]7$$/08$%018$$)48$$)58$%-98$$/:8$$-@8%$+B8$&-T8$)-U8$$)V8($#[8$$'\8$%/]8$$019$$/29$$'39$$)49$$/69$$+99$$-:9%$/@9$$'A9$%%C9&%-F9$$-G9%$/I9%$-U9$(-V9$$%W9'$#[9$$-1:$$02:&$-5:$%/6:$$-7:$$/8:$$+9:$$%::$$);:&$->:$$+?:$$'@:$(#F:&%3I:$$-J:$&/K:$$+L:$%-V:$'-W:$$'X:%$#Z:$$)[:$$/2;&$/6;$$/7;$$-8;%$/:;%$+<;$$/=;$$+>;$$'?;$&#A;$'#B;$$)C;$$-D;$%/E;$$+I;$$3K;$$-W;$$+X;$$#Y;$$'Z;$$/[;$$00<$$01<$$/2<$$+3<$$%4<'$)8<%$+:<%$-<<$$)=<%%#B<$'#C<$$)E<&$/H<$$-I<$$/K<&$/N<$%-W<$%-X<%$+Z<$$0/=$$00=$$-1=$$%2=*5#9=$$':=$$);=%%#C=$&#D=$$%E=$$)F=$$+G=$$-H=$$+I=($-O=$$+X=%$/.>$$0/>$$-0>%2#9>%$+=>$$)>>$$-?>$$)D>$$#E>$$'F>$[#G>&$'J>&$%M>'$'Q>%$%S>%$)U>%$+W>$$)X>$$-Y>$$0-?$$0.?$$//?$$'9?$$):?$$-;?$$)<?%$->?$$)??%$-A?$$)D?$$%E?$$+G?22#V?%-#X?$$)Y?$,/-@$$/.@$$)/@$.#9@$3#:@$$);@$$/<@$$+=@&$'@@$$)A@%$/C@$$-D@$$/E@$$%X@$$%,A$$0-A$$-.A$,#:A$2#;A$$%<A&$-?A%$+AA%$-CA$$%DA$$'EA$X#XA$(',B$&/-B$$%;B%1#=B$$%>B&$)AB$$%BB&3#ZB$'0-C$$'=C(0#+D$'0-D$&#,E$$-,F$&/XF$$%-G$$'XG$$)-H$$)XH$$+YH$$0,I$$0-I$$-VI$&#WI$$'XI$%/YI$$.-J$%/.J$$)WJ$$).K$%//K$$'WK$$-XK$$0-L$$./L$$-VL$$%WL$$/.M$$./M$$/0M$$-1M$$'VM$$-WM$$0/N$$.0N$$/1N$$-GN)1#MN)&#SN%$#UN$$-VN$$/1O%$/3O$$%4O($#SO$$#TO$$+UO$$/2P$$03P$$/4P$$-5P$$%6P&$#9P%$';P&$%>P$$'?P&$#SP$$+TP$$/4Q$$05Q$$/6Q$$+7Q%$)9Q$$+:Q$$);Q$$%<Q%$)>Q$%-?Q$$'@Q%$#MQ'$#QQ$$'RQ$$-SQ$$/6R$$07R$$+8R$$'9R%'#;R%$#=R$%'?R$%%@R&$'CR%H#MR$$#NR$$'OR$$)PR$%-QR%$/4S$$05S$$+6S$$'7S%(#;S$$'<S$$+>S$$+@S$$+AS$$-BS$$'MS$$)NS$$-OS$$/QS$$-RS%$/TS$$03T$$.4T$$%5T%*#;T$$#<T$$%=T$$/>T$$)?T$<#@T%$'BT$H#MT%$%OT%(#QT%$'ST$$%TT$$+UT$$/VT$$02U$$03U$$%4U$)#;U$$'<U%$+>U$>#@U%;#MU%'#QU''#UU$$'VU$$+WU$$/1V$%.2V$$)3V$'#9V$$#:V$$);V$$-<V$$%=V$<#UV%)#WV$$)XV$$/2W$%'9W%$+;W$$'<W$;#WW$*#XW$$-YW$$01X$%/7X$%#8X$$)9X$$+:X%:#XX$$%YX$$/2Y$$%8Y$$'9Y$9#MY$%#NY$$'OY$$)PY$$+QY$$)RY&$#XY$'#YY$$-1Z$$02Z$$-3Z$$'7Z$$'8Z$(#NZ$$+OZ$&/PZ%$0RZ$$/SZ$$)TZ$$#YZ$$+2[$$03[$$/4[$$)5[$$%6[$$-7[$$)M[$$'N[$%-P[$$.S[$$/T[$$+Y[$$)Z[$$04\$$05\%$/7\$$%G\$<#H\&%#K\$$#L\$$'M\$$+P\$$0T\$$/U\$$%V\$&#Y\$$+5]%'-7]$$)K]$$'L]$$+M]$/-N]$$+O]$(-P]$)/T]$$.U]$$+X]$$'Y]$$/4^$$07^$%+H^$'#I^$$#J^$$%K^%.-N^$,-T^$$0U^$$-W^$$+X^$$/Y^$$.3_$$04_$%/8_$$'I_$$'J_$$+U_$$0V_$$-W_$$.3`$'/7`$$)8`$2#I`$$)J`$,-4a$'-5a$$+6a$$-7a$$%Ia$$+2b$%05b$%-6b$$+7b$$'Hb$$'Ib$(-Ob$(/6c$$%7c$.#Hc$$%Pc$$02d$(/3d$(-5d$$)6d$,#Hd$&'Pd$%.4e$$+5e$$'We%$.4f$$%5f$)#Vf$$0Wf$$/Xf$$+Yf$$)4g$$'Hg$/#Ig$$+Ng$'/Og$$0Ug$$0Vg$$/Wg%(-Yg$$+Zg$$,4h$$#Ih$$%Uh$%/Vh$)-Yh$%-Zh$%/2i$$.3i$%/4i$%%Ii$,#Ji$$)Ki$%-Li$$+Mi$'/Oi$$,Ti$$/Jj$$%Lj$%-Oj($/Tj%(-Yj$%/Zj$$03k$%04k$$+Jk$$'Kk$&+Nk)(-4l$$/5l$$'Jl$&#Ll$&/Wl$$-Xl$$/Yl$$04m$$05m$$/6m$$'?m$$%@m$$'Am$/#Mm$%-Wm$$/Xm$$05n$$06n$$-7n$$'?n$%+@n$%%Kn$$-Vn$$/Wn$$06o$$07o$$/8o$$+9o$$%:o'$'Jo$$'Ko$%/Lo$%-Mo$$+To$$-Uo$$/Vo$$07p$$08p%$/:p$$+;p$%-<p&$+?p$%-@p$$'Jp$$%Mp($-Rp&$/Up$$.8q$$.9q%$/<q&$-@q$,#Jq$$-Kq%$0Mq($/Rq$$0:r$$0;r$$/<r$$-=r$$+>r$$/?r$$)Ir$$%Jr$$/;s$$0<s%$/>s$$-?s$$'Hs$$'Is$$/=t$$/>t$$%?t$'#Ht$$+It$$0=u$$+>u$'#Gu$$+Hu$$0<v$$/=v$$%Ev$$'Fv$$-Gv$$0;w$%0<w$$+=w$$'Cw$$#Dw$$'Ew$$-Fw$$0<x$$/=x$$)?x$%%Cx$$%Dx$$/Ex$$0<y$$0=y$$+>y$$)Ay$$'By$$+Cy$$/=z$$0>z$$/?z$$-@z$$+Az$$/Bz$$0?{%$0]====],
		[====[M'$$.N'$$0O'%$/Q'$$0I($$.J($$0K('$/O(%$-Q($$+R($$/S($$0G)$$.H)'$/L)$$-M)$$)N)$$'O)&/#R)$$%S)$$-F*$$0G*%$/I*%$-K*$$%L*&,#R*$)#S*$$)D+$$0E+$$/F+%%-H+$$-I+$$+J+$$'K+$+#S+$%%C,%$/E,$&-H,$$)I,%)#A-$$.B-%$/D-$&-F-$$-G-$$)H-$'#S-$%+@.$$0A.$$/B.%.-F.$$%G.$&#:/$%/;/$$.@/$%/A/$.-E/$$)F/$%#S/$$-*0$$.90$$.;0%$0=0$/->0%$/D0$%+E0$$#R0$$'S0$%/&1%$0(1*$//1$$001$$.91$$/:1$,-;1$$/<1$.->1&,-E1$$)F1%$%H1$$'R1$&%%2$$0&2$$-'2$$)(2%$%*2$$)+2$$+,2&$-/2&$/22%$072$$.82$$/92$+-;2$,-D2'+-H2$$+I2$$)J2$$'S2$$0%3$&+&3)'#,3$$'-3$$%.3$$)/3&$-23&$/53%$073$$/83$,-H3%*-J3$$+K3$$%L3$$'M3%$#S3$$,,4&+#/4$$'04$$)14'$-54%$/74$--J4&(-M4$$+N4$$'R4$%-$5$%0/5%'#15$$'25$$+35'$-M5$'-N5$$+O5$$'P5$$#Q5$%'%6$%-16$%#26$$'36$$+46&*-N6%&-P6$$%R6$$/&7$$''7(&#27$$)37$)-P7$$/Q7$$-R7$$.%8$%0&8$$%18$$%28$)-P8$$-Q8$$/R8$$0&9$$-/9$$#09$$%19$(-B9$$-C9$&/J9$$-K9&$+N9$$)O9$$%P9%$'R9$$/S9$$0&:$%0':$$)(:'%#/:$$'0:$(-9:%$+>:$%-?:$$/@:%%3B:$$)D:&$/G:$$-H:$$+I:$$)J:$$'K:*4#R:$$)S:$$/';$$-/;$$)9;%$';;$$+?;$$)B;$$/D;$$/E;$$-F;$$)G;$$'H;&6#R;$2#S;$$-T;$$0'<$$/(<$$))<($#.<$$'/<$(-8<$$)9<%'#;<$$'<<$$+=<%$/?<$%+@<%$/B<$$-C<$$+D<$$%E<$$'F<%7#S<$$%T<$$/'=$$0(=$$/)=$$'*=&%#-=$$#.=$$)3=%$/5=%$-8=$$%;=$'#<=$$'==$$%>=$$+@=$$%A=%$'C=&9#S=$.#T=$$-U=$%0(>$$0)>$$+->$%'.>$$+1>$$/2>$$+3>%$-5>$%/6>$%-7>$$+8>$&#<>*%#T>$$+)?$$/*?$$)+?%$#.?$&-0?$$/1?$$-2?$$%3?$$+4?$$)7?$$'T?$$)U?$*/*@$$/+@$$',@$$#-@$$+0@$%-1@&$/4@$$-5@$$+6@$$'7@$%#9@%$'<@%$#>@$$%?@$$+@@&7#T@$%'V@$$.*A$$.+A$$/,A$$%-A$$-/A$$/1A%$+3A$$%4A$$'5A%$#8A$$)9A&$-<A$$+=A$$)>A$$/?A$$)+B$$.,B%%/.B$$//B$$-0B$$%1B&4#4B$%%5B$$)6B$$#7B$$)8B$$-9B%$%;B%$)=B$$+>B$$-?B$Q#TB$%#.C$$+/C$$'0C$3#5C%$-7C$$+8C%$%:C%%1<C$$'=C$$->C$$)+D$$/,D$$)-D&/#4D$4#5D$$'6D$$-7D$$)8D$$'9D$$1<D$$-=D$$)>D$O#TD$$'*E$$0+E$$+,E$-#5E$3#6E$$)7E$$/8E%$+:E$$-;E$$/<E$$)=E$P#TE$$%*F$$/+F$$'6F$2#7F$$%8F$$+9F$$-:F$$);F$$'<F$O#TF$$-UF$%0)G$%0*G$$-+G$*#7G(1#TG$%/*H$$)SH$$))I$&/*I$%%SI$%/TI$$0RJ$$%*K$$)KK(%#PK$$#QK$$'RK$$/SK$$0)L$$0*L$$+PL$$'QL$$-RL$$0)M$$.*M$%/KM$$#LM$$%MM$$)NM%%+PM%$/RM$$.+N$$)HN$$#IN$$'JN$$)KN$$+LN$$-MN$$+PN$$+QN$$-RN%$/*O$$0+O$%/,O$$'HO$$%IO%$+KO$$'LO)(#RO$$%SO%$/,P$%/-P$$'.P%$#FP$$#GP$$+HP$$)IP$$'JP%(#RP$)#SP$$'TP$$/UP$'0+Q$$.-Q$%/.Q$$'/Q$$#FQ$$%GQ$$-HQ%%#SQ$%#TQ$$-,R$$..R$%//R$$%FR$%-GR$$'TR$&//S$$/0S$$)1S$$'2S%$#CS%$'ES$C#GS$$-HS$$%IS$%#SS$$'/T$$00T%$/2T$$)3T$$'@T$?#AT$$)BT$$-CT$$+DT$$'FT$$)GT$%/HT$$#LT%$'NT$$%OT&$#ST$$)1U$$02U&$/5U$$-6U$$+7U$$)8U$$%9U%$';U$$#AU&$'DU$A#FU$$%HU$$+IU$$)JU$%+KU$$/LU$$-MU%$+OU$$'PU%$#SU$%/TU$$04V'$08V$$.9V$$-:V$$/;V$$+AV&=#FV$B#GV$$)HV%$-KV$$)LV$$'MV&%#PV$$#QV$$'RV$$-:W$$-;W$$%GW'B#KW%&#PW$$%QW$$/RW$$08X$$09X$$-:X$$';X$<#MX$$#NX$$'OX$$)PX$$/QX$$07Y$$08Y$$-9Y$$':Y$:#MY$$%NY$$+OY$*/PY$$06Z$$07Z$$/8Z$$'9Z$9#KZ$%#LZ$$%MZ%*-PZ$$.6[$$/7[$$'8[$'#L[$$+P[$$,5\$$/6\$$%7\$$#K\$$%L\$)-P\$$.4]$$05]$$)6]$$#7]$$%K]$%)P]$%04^$$.5^$%'6^$$)7^$'-4_$$+6_$&/8_$$'K_$%+P_$4/4`%$)8`$%%O`$*-3a$$04a$$)5a$$-Ka$$%Ma%$+4b$$-5b$&/6b$%-7b$$+8b$$'Kb$$'Lb$$+Mb%%-Qb$$04c$(/7c$$)8c$/#Kc$9#Lc$$'Qc$$.6d$$+7d$$'Ld$7#Md$$)Nd$$-Qd$%05e$$-6e$$)7e$+#Me$$'Ne$$+3f$$05f$$+6f$$'Mf$1#Nf$$)Qf$$.3g$)/5g$$%6g$)#Ng$$'Og$&+Qg$$04h$$+5h$&#Nh$+#Qh$$.2i$$.4i$$%Qi($0Vi$$.2j$%04j$$)Oj$$)Qj*$/Xj$$04k$(-5k$$'Ok$%%Qk)'-Wk&$/Zk$$02l$'/5l$$+Wl&'-Zl%$/3m$%-5m$'-6m$$)7m$$'Om$$)Zm$)-[m$$/\m$$01n$$06n$'-7n$$+On$$-[n$%-\n$)/0o$$01o$%/3o$$/7o$&-8o$$)Oo$%/Qo($/Vo$$-]o$'0/p$$/0p$$-2p$$)3p$$%4p$$/8p$'-9p$$+:p$$'>p$$'?p$$)@p$$+Ap$$'Bp%$#Np$$%Pp$$0Tp$$.Up&$/Xp%&-[p$%+.q$$0/q$$+0q$$#1q%$'3q$$#4q$$)5q$$/9q$'-:q$$+;q$$'>q$$+?q&$/Bq$$%Cq$$#Nq$$+Oq$$0Vq$$0Wq$$/.r$%//r$%%0r$%'1r$$#2r&$'5r%$%7r$$+:r$%-;r$$)<r$$'=r$$->r$$/Br$$/Cr$$%Nr$%-Wr$&0[r$%-1s$$'2s$$%3s%$'5s%&#7s$$';s%$/=s$$0Cs$$/Ds$$-Es$$'Xs$$-Ys$%%Zs$$+/t$$-0t$$#1t%$13t$$'4t$&#7t$%#8t$%%:t$$/;t$$0Dt$$0Et$$-Mt$$'Nt$$.Xt$$/Zt$$)[t$$/\t$$0/u$$/0u$$%1u$$#2u$$%3u$%#9u$$/:u$$0Eu$$0Fu$$-Mu$$)Nu$$0Xu'$0/v$$00v$$/1v$$%2v$$#5v$$'6v$$%7v$$+8v$$/Fv$%0Gv$$+Hv&&#Mv$%-0w$$01w$$/2w$$-3w$$+4w$$-5w$$/6w%$0Gw$$)Fx$$.Gx$$%Lx$$)Mx$$0Fy$$0Gy$$/Hy$$%Iy%$'Ky$$%Ly$$/Gz$$0Hz$$-Iz$$+Jz%$/]====],
		[====[L%$$0M%'$/Q%$$0J&$$0K&%$/M&($-R&$$/G'$$.H'&$/K'%$-M'$$+N'$$)O'$$'P'%/#R'$$%S'$%,F($$0G(%$/I(%$-K($$+L($$)M($$'N(%.#R($$'E)%$/G)&$-J)$$)K)$$'L)%,#R)$$#S)$$*C*$$0D*%$/F*%$-H*$$+I*$$'J*%*#R*$('S*$)0B+$$0C+$$/D+%%-F+$$-G+$$)H+%(#A,$$0B,$$/C,$/-F,$$+G,$$':-$$,@-$$0A-$$/B-$--D-$$-E-$$+F-$$'G-$&#9.$$0:.$%/=.$$0>.$$.?.$$0@.$$/A.$,-D.$%+E.$$'F.$%#9/$$/;/$$0</%$/>/&--E/$$#R/$$%)0$$0,0&$090%%-;0$$/<0%,-D0$,-E0$$+F0$--G0$$)H0%$'R0$$)S0$$.&1$$0'1,$/01$$011$$.81$$/;1$,-E1$+-G1%+-I1$$+J1$$)K1$$'R1$$+%2$$/&2$$+'2&$%*2'$).2$$+/2%$-12&$/42$$062$$.72$$/82$,-92$$+:2$*-I2&)-L2$$)M2$$'R2$%-$3$'0%3$$-&3+'#.3$$'/3$$)03$$+13&$-43&$/73$.-93$)-L3%'-N3$$)O3$$'P3$$#Q3$$'%4$$).4%)#04$$'14$$)24&$-54$$/64$--N4$$-O4$$+P4$$'Q4$$%R4$$/%5$$+05%%#25$$%35&+-N5$$+O5%%-Q5$%/R5$$0%6$$-26$$)N6$$-R6$$/S6$$.%7$$/&7$$''7*%#07$$#17$$)27$)-A7%$/L7$$-M7$$+N7&$)Q7$$'R7$$)S7$$/%8$$0&8$$+08$$%18$)-A8$$+B8$&-C8$$/I8$$+J8$$)K8$$%L8%$'N8(5#S8$$-T8$$0&9$$-'9$$'(9)&#09$$+99%$+<9$%-=9$$+>9$$-?9$$/@9%$3C9$%-D9%$/G9$$+H9$$%I9(5#S9$$%T9$$/&:$$/':$$%.:$$#/:$$%0:$*-9:$$%::$$';:$$)=:$$->:$%/?:$$)@:$%-A:$$/D:$$-E:$$)F:$$'G:%7#S:$1#T:$$-U:$$0&;$$0';$$-.;$$'/;$$+8;$$+9;&(#<;$$'=;$$+?;$$-A;$$+B;$$)C;$$%D;$$'E;$[#F;$8#T;$$)U;$%/'<$$/(<$$%)<(%#.<$%%/<$(-8<$$)<<%'#><%$%@<(%#T<$-#V<$$.'=$$0(=$$-2=$$/3=$$-4=%$/8=$$%>=%$#U=$$-V=$&0(>$$/)>$$+*>'$#.>$$+1>$%/2>$$%3>%$)5>%$/7>$$%8>$&#>>$$#?>$$%@>$$'A>'7#U>$$+)?$$/*?$$++?%$#-?$$%.?$%-2?'$/6?$$%7?$%#>?$$)??$$-@?$S#U?$')*@$$/+@$$+,@$$#-@$$-1@%$-3@$$+4@$$)5@$$'6@$%#9@$$+:@$$-;@%%)=@$$+>@$$/?@$$%V@$&/+A$$/,A$$+-A%%//A$$/0A$$+1A$$'2A%5#4A$%'5A$$)7A$$'8A$$+9A%$)=A$$/>A$$+?A$S#,B$%0/B$$)0B%3#5B&$-8B$%)9B$$':B$$%;B$$)<B$$-=B$$+>B$R#-C$$+.C%0#4C%4#6C%$-9C%$-;C$$+<C$$%=C$R#UC$%+VC$&0+D$$/,D$$)-D$.#6D$$'7D&$%:D$$';D%4#*E$$0+E$$-,E$,#6E(2#UE$$-*F$$/+F$$%TF$$%UF$$/*G$'-+G$'#TG$$+UG$$0SH$$%TH$$/SI$$-NJ'$#RJ$$+SJ$$0*K$%/+K$$'IK&$#LK$$'MK$$)NK%$+PK$%)QK$$-RK$%/+L$$)IL$$#JL$$'KL$$+LL&$-OL$$)QL$$+SL$$/TL$$.*M$$0+M$%/IM$$)JM$$+KM$$)LM$$'MM((#RM$$'SM$$-TM$$/UM$$.,N$$+GN$$'HN$$+IN$$%JN&(#RN%)#TN$$+UN$(/+O$$0,O$%/-O$$%GO$%+HO$$%IO$'#TO$$'-P$%/.P$$%/P$$#FP$$'HP$$#TP$$#VP$$..Q$$//Q$$%FQ%$)HQ$$'TQ$$'.R$$./R$$/0R$$-1R$$%AR$@#BR$$'CR$$%DR$$)FR$$%GR$$/HR$$)MR%$'OR&$#TR$$)/S$$.0S%$/2S$$+3S$$%BS$$)CS$$-DS$$'FS$D#GS$$-HS$$+IS$$%JS$$)KS$$+LS%$-NS$$+OS$$'PS%%#TS$$/US$$01T$$.2T&$/5T$$-6T%$)8T$$'9T%$#BT&?#GT$$%HT%$-JT$$+KT%$%MT$$'NT%&#RT$$'ST$$-TT$$05U&$08U$$/9U'$-GU(D#LU%'#PU$$#QU$$'RU$$/SU$$09V$$0:V$$/;V$$)<V$$'PV$$'QV$$/RV$$09W$$/:W$$%;W%;#NW$$'OW$$%PW$*/QW$$08X$$09X$$):X$:#NX$$+OX$0-7Y$$08Y$$+9Y$)#LY$$#MY$$)NY$--7Z$$/8Z$$'LZ$$'MZ$*-QZ$$06[$$07[$$)8[$$#L[$%)Q[$$.6\$$-7\$$%8\$$'Q\$&05]$$06]$%%7]$$-8]$%)L]$%+5^$$.7^$%/P^$(-5_%$+8_$%+9_$$'L_$$)Q_$3/5`$$-6`$'/7`$&-9`$1#L`$$%5a$'/8a$$)La$$'Ma$$+8b$$%Lb$:#Mb$$%Rb$'07c$$+8c$-#Mc$6#Nc$$)Pc$$+4d$$.6d$$-7d$$%Nd$$'Pd$%-4e$$05e$%-6e$$+7e$*#Ne$0#Oe$$)4f$(/6f$$'Of$$'Pf$$+Rf$'/5g$$)6g$'#Og$+#Pg$%)Sg&$05h$$%Sh$$-Th&$/Wh$$03i$%05i$$'Pi$&%Si$$+Ti$(-Ui$$+Vi$(-Wi&$/Zi$$05j$$)Rj%%-Uj$'-Wj%'-Yj%$/[j$$03k$*/4k%*-6k$$'Yk%*-[k$$/\k$$06l$$+7l$$'Pl$$)Rl$$+Sl$$-[l$'-\l$%/]l$$.6m$(-7m$$+8m$$%Pm$$-Rm$$-Sm$$/]m$'07n%'-9n$$)Pn$%/Rn&$0Un&$/Xn$%-\n$%-9o$'-:o$$);o$$'<o$$#@o$$'Ao$$%Oo$$'Vo$$0Wo$$/:p$&-;p$$+<p$$'@p$$-Ap$$/Bp$$+Cp%$#Op$$)Pp$$0Wp$%0Xp$$/[p$$+\p$%/;q$&-<q$$)>q$$'?q$$-@q$$0Bq$$0Cq$$)Dq$$#Oq$%-Pq$$.Xq$$-[q$$-]q$$.2r$$03r$$-4r'$)8r$$+<r$%-=r$$%>r$$-?r$$0Cr$$/Dr$$%Nr$$'Wr$$/Xr$$+Yr$$#Zr$$+[r$%/\r$$01s$$/2s$$-3s('#8s$&#9s$$':s$$)=s$$/>s$$0Ds$$/Es$$%Ns$$%Os$%0Ws$$0Xs$$/Ys$$+Zs$$-0t$$01t$$-2t$$#9t%$#;t$$%<t$$/=t$$.Dt$$0Et$$-Ft$$'Nt$$)Xt%$00u$$.1u$$%2u$%'9u$$#:u$$%;u$$/<u$$0Eu$$0Fu$$+Nu$$+0v$%01v$%-8v$$'9v$$+:v$$/Fv$$-Gv$$'Hv'%#Mv$$'Nv$$.2w$$#3w$$%4w&$#7w$$)8w$$/9w$$0Fw$$0Gw$$%Mw$$)Nw$$01x$$.2x$$-3x$$+4x$$'5x$$%6x$$-7x$$0Gx$$)Hx$$'Ix&$#Mx$$-2y%$04y$$.5y$$0Gy$$/Hy$$)Iy$$#Jy$$%Ky$$#Ly$$+My$$0Gz$$0Hz$$-Iz$$)Jz%$-Lz$$0H{%$0]====],
		[====[L$&$0O$$$/P$$$0I%$$0J%'$/N%&$-Q%$$/G&$$.H&%$/J&%$-L&$$)M&$$%N&%$'P&$1#Q&$$)F'$$0G'$$/H'%$-J'$$+K'$$%L''.#Q'$$#R'$%*D($$0E(%$/G(%$-I($$)J(%,#Q($%'C)$$0D)$$/E)$&-F)$$+G)$$-H)$$)I)$*#R)$$,B*%$/D*$&-F*$$-G*$$)H*$)#Q*$(#R*$&-A+%$/C+$3-F+$$%G+$'#@,%$/B,$/-E,$$)F,$&#9-$$.?-$$.@-$$/A-$.-D-$$+E-$$'R-$$+8.$$09.$%/<.%$0>.%$/@.$--D.$$'E.$$#R.$&-8/$$.:/&$/=/&.-D/%$)F/$$%G/$$'Q/$&'80(--D0&+-G0$$+H0%$'+1&$.71$$/G1&*-J1$$)K1$$'R1$$.&2$$0'2-$/12'$062$$072$/-J2%)-L2$$)M2$$'N2%$#Q2$$%R2$%0%3$$-&3$$)'3$$%(3($)-3$$+.3($-33&$/63$/-L3$'-M3$$+N3$$)O3$$'Q3$$)$4$$0%4$$)&4+)#.4$$%/4$$)04$$+14'$-54$$/M4%&-O4$$+P4$$'Q4$$+$5$$.%5$&%.5%'#05$%#15$$%25$$+35&,-O5$%-P5%$/R5$$,$6$%/16$$#26$$)P6$$+Q6$$-R6$$/S6$$.07$$'17$$)27$*-L7$$)M7%$%O7%$'Q7$6#R7$$)S7$$/T7$$.$8$$0%8$$+08$$+18$)-@8&$/D8$$-E8&$/H8$$+I8$$)J8%$'L8(5#R8$4#S8$$-T8$%/%9$$-.9$&#/9$$%09$*-@9$$/A9$%-B9$$+D9$$/E9$$-F9$$+G9$$%H9'5#S9$$'U9$%0%:$$/&:$$%':*%#/:$$)8:$%-9:$$)::$$';:$$)<:&$-?:$$/@:$$-B:$$-D:$$)E:$$'F:%7#S:$1#T:$$+%;$$0&;$$+/;$$+9;$$':;%'#<;$$%=;$$+>;%$-@;$$+A;$$)B;$$%C;$$'D;%:#T;$$%U;$$/&<$$/'<$$%(<)%#.<$$%/<$(-8<$$+9<$&#<<%&#><%$'@<%W#B<%9#T<$-#U<$%-V<$&0&=$$0'=$$-.=$%+8=$$'>=%$#'>$$0(>$$%)>($#1>($/7>$$%8>$%#>>%$%U>$$)(?$$/)?$$'*?&$#-?$$'.?$&-1?($-6?$$%7?$%#9?%$';?%$#=?$$'>?$$-??$$%U?$$%V?$(/(@$$0)@$$-*@$$'+@%$#-@$$+0@$$/1@$$-2@%$+4@$$%5@%$#8@$$'9@$$-:@%$+<@%$->@$$%?@$T#U@$%')A$$0*A$$-+A%$'-A$%//A$$/0A$$+1A%$'3A$6#4A$$'5A$%)6A%$'8A$%-9A%$%;A$%+<A$$-=A$$'>A$S#*B$$0+B$$/,B$$-.B$$//B$$+0B&3#4B$5#6B$$-7B$$/9B$$):B$$+<B$$'=B$Q#UB$%%,C$$/-C$$+.C$$%/C$$'5C$4#6C$$'7C&$%:C$$';C%5#+D$$/,D$$%-D&/#6D(3#UD$$)VD$$0*E$$0+E$$+,E$-#UE$$-*F$%/+F$$'TF$$'UF$$/+G$(#TG$$+UG$$0)H$%0*H$$-SH$$%TH$$/*I$$+RI$$'SI$$/*J$%-LJ%$#NJ$$'OJ&$%RJ$$-HK&$#KK$$)LK&$-OK&$+RK$$/SK$$0*L$$/+L$$%HL$$#IL$$'JL%$+LL$$)ML$$%NL')#RL$$'SL$$+TL$$/*M$$0+M$$)HM$$%IM$$+JM$$%KM&(#RM%*#TM$$%UM$$/+N$%/FN$%#GN$$'HN$$+IN$$'JN$'#TN$'#UN$$+VN$'0,O$$+GO$%)HO$$'IO$&#UO$%),P$$/-P$$).P%$#FP$%'HP$$#,Q$$0-Q$$/.Q$$)/Q$$#GQ$%+HQ$$%UQ$$+.R$$//R$$-0R$$'1R%$#BR$$'CR%$)ER%D#HR$%)IR$$'JR$%)KR$$-LR$$+MR%$)OR$%'PR%&#TR$$'UR$$-/S$$00S$$/1S$$+2S$$%BS$$%CS$$)DS$$%GS$$'IS$$+KS$$)LS$$%MS$$'NS$$%TS$$+1T$$02T$$/3T$$-4T$$+5T$$)6T$$'7T'$#BT&?#GT(G#LT'&#RT$$#ST$$-TT$$04U%$06U$$.7U$$,8U$$+9U'$-PU$%#QU$$'RU$$-SU$$0:V$$/;V$$-<V$$%QV$$+RV$$09W$$0:W$$+;W%:#LW%%#NW$$#OW$$'PW$$-QW$'08X$$09X$$/:X$9#NX$$)OX$%-PX$$/8Y$$/9Y$$%LY$%#MY$$'NY$,-PY$%-7Z$$08Z$$+9Z$(#MZ$$)OZ$%+7[$$-8[$%#L[$$'M[$(-P[$%/Q[$$.6\$$07\$&+L\$&%O\$*-Q\$$06]$$.8]$$+P]$+-Q]$./6^$%-8^$&-5_$$07_$&/9_$$'L_$$'5`$%.6`$)/9`$$%L`$<#M`$$)8a$$+9a$$'Ma$$%Ra$(05b$$07b$%-8b$$)9b$.#Mb$7#Nb$$+5c$$.8c$$%Nc$$'Oc$$+5d$%07d$$+8d$+#Nd$3#Od$$%7e$$%Oe$/#Pe$$)5f$(/6f$$-7f$(#Pf$$%Rf$)/Sf$$.Tf%$06g$$)Pg$$'Sg%)-Ug%$/Wg%$06h$%'Ph$'#Qh$&-Uh&(-Xh%$/Zh$$04i$%.Xi%*-Zi$$/[i$$06j$$)Zj$+-[j%$/4k$$05k$+-6k$$+7k$$'Qk$'/[k$*-\k$$/]k$$04l$*/6l$)-7l$$+8l$$'Pl$$'Rl$$-\l$%-]l$'/7m$(-8m$$+9m$$%Pm$$%Rm'$/Vm%$-8n%'-:n$$);n$$'<n$$#Pn$$)Un$$0Vn%$/\n$$+:o$'-;o$$+<o$$'Po$$+Qo$$0Wo$$/\o$$-;p$'-<p$$+=p$$%@p$$'Ap$$/Bp$$-Cp%$#Pp$%-Wp$$0Xp$$/Yp$$-\p$%/]p$$0<q%%->q$$%?q$$'@q$$/Aq%$0Cq$$+Dq$$#Oq$$'Wq$%/Xq$%)Yq$$+6r&$+9r$$->r$$+?r$$/@r$$0Cr$$0Dr$$%Or$$)Pr$$0Yr$$)Zr%$/\r$$04s$$-5s$$'6s%(#8s$$'9s$$):s$$+<s$$-=s$$+>s$$/?s$$0Ds$$/Es$$'Fs$%#Os$$-Xs&$02t$$03t$$+4t$$'5t$&#8t%&#:t$$';t$$)<t$$+=t$%/>t$$0Dt$$0Et$$+Nt$$%Ot$%02u$$-3u$$'4u$%#:u%$#<u$$%Eu$$/Fu$$'Nu$$+2v$%/3v$$%:v$$#;v$$%<v$$-Ev$$0Fv$$)Mv$$'Nv$$-3w$$#4w$$'5w$$%8w$$#9w$$':w$$);w$$/Fw$%,Mw$$)Nw$$02x$$03x%$+5x%$#7x$$'8x$$+9x$$/:x$$0Gx$$%Hx$$'Ix&$#Mx$$-3y$$04y$$/5y%$+7y$$-8y$$0Fy$$0Gy$$+Hy$$#Iy$$'Jy%$#Ly$$+My$$04z$$.5z%$0Gz$$/Hz$$%Iz$$+Jz$$%Kz$$+Lz$$0G{$$.H{'$0]====],
		[====[I#%$0K#'$/O#$$0H$$$0I$&$/L$%$-N$$$+O$$$-P$$$.F%$$0G%$$/H%%$-J%$$+K%$$%L%$$'M%&0#P%$$&D&$$0E&%$/G&%$-I&$$)J&$$'K&%.#P&$$'C'$$0D'$$/E'&$-H'$$%I'%,#P'$$%B($$0C($$/D($&-E($$-F($$+G($$'H($*#P($$)A)%$/C)$&-E)$$+F)$$'G)$)#P)$$%Q)$$.@*%$/B*$$+E*$$'F*$(#P*$%)Q*$*0?+$$/@+&/-D+$$)E+$&#>,$$0?,$/-C,$$+D,$%#P,$$%7-$$.8-$$0=-$$0>-$$/C-$$'P-$')7.%$/:.$$0;.$$/<.&.-C.%$%E.$$'7/$0-8/%$/:/%.-C/&+-F/$$)G/$$%H/$$'60$$080%,-F0&*-I0$$%J0$$'51$$061$$/I1$)-J1$$+K1$$)L1$$'P1$%+&2%$0(2,$/12&$042$$.52$$/62$/-J2%'-L2$$+M2$$%N2%$#$3$$0%3$$/&3$$-'3'$++3+$-33%$/53$.-L3&&-O3$$+P3$$-$4$$/%4$$%&4(+#+4%$'-4$$%.4$$)/4&$-24$$+34$,-44$$-O4%$/Q4$$0#5$&0$5$&)%5$'#+5%.#-5%'#/5$$'05$$+15%+-45$$+O5$$)P5$$+Q5$$/R5$$0/6$$#06$$'46$*-J6$$+K6%$)M6$$%N6$$'O6%5#Q6$$'R6$$/S6$$0/7$$'07$$+@7%$/B7$&-C7$$-D7&$/G7$$-H7$$)I7$$'J7(5#Q7$4#R7$$%S7$$/T7$$.$8$$-/8$$)08$,-?8$$/@8%%-C8%$/E8$$-F8$$)G8$$'H8%6#R8$2#S8$$-T8$$0$9$%/%9$$%-9$&#.9$$'/9$*-89$$-99$$+<9%%->9$%/?9$%-C9$$-D9$$)E9&6#S9$$'T9$$/%:$$+.:$$%8:$$+9:%$';:$$)@:%$+B:$$)C:$$'D:$:#S:$.#T:$$+U:$$0$;$$.%;$$-.;$$+8;$$)9;&'#<;$$'=;%$)?;$$'@;%Y#B;%9#T;$$)U;$&/%<$$0&<$$+'<'$#-<$$'.<$(-7<$$+8<$&#<<'$#T<$$%%=$$.&=$$/'=$$)(=&$#-=$$)1=$$-2=&%/7=$$%<=%$#>=$$'?=$V#T=$$'&>$$0'>$$/(>$$')>%%#->$$+1>$$/5>$$/6>$$%7>$%#<>$$#=>%$)T>$&#U>$$-V>$%0'?$$0(?$$--?$$-1?&$-4?$$+5?$$%6?$%#8?$$'9?$&+:?%$)<?%$->?$$'U?$$+(@$$0)@$$)*@%$#,@$$+-@$&//@$$/1@$$+2@$$)3@$$%4@$$'5@$$#7@$$'8@$$-:@$%+;@$$/<@$$)=@%R#U@$$-)A$$0*A$$%+A$$#,A$$-.A$$//A$$-0A$$%1A&4#4A%$)6A$$'7A$$-8A$$/;A$$%<A$6#TA$$'UA$$/*B$$0+B$$+,B$$/.B$$-/B%2#4B$$'5B&$)8B%$%:B$$';B$5#TB$$%UB$&0+C$$/,C$$+-C%$'4C*3#TC$$+*D$$0+D$$+,D&.#TD$$-*E$$-+E$+#SE$$%TE$$/)F$$0*F$$%SF$$+)G$$/*G$$'RG$$)SG$$0)H$$-*H$$#OH%$'QH$$%RH$%/)I$'/*I$%'JI$$#KI$$'LI$$%MI$$)NI$$+OI%$-QI$$/SI$$.JJ$%)KJ$$+LJ$$)MJ$$%NJ&$'QJ$-#RJ$$'SJ$$)TJ$$/*K$$%HK$$'IK$$+KK)(#RK%*#TK$$%UK$$/*L$$+EL$(#FL$%#GL$$'HL$$)IL$$%JL$'#TL$'#UL$$)VL$$0)M$$0*M$%/+M$$'GM$&)HM$$'IM$'#UM$$'VM$%.+N$$-FN$$'HN$&#UN$$%+O$$/,O$$+-O%$#FO$$%UO$$+VO$$0+P$$0,P$$/-P$$+.P$$'FP$$'GP$$-JP$$%KP&%)NP$$%OP%$#TP$$'UP$$.-Q%$//Q$$)0Q$$#BQ$$#CQ$$%DQ$$+EQ$$%FQ$J#GQ'$+NQ$$+OQ$$'PQ$(#TQ$$+.R$$0/R%$/1R$$%2R%$#BR$$'CR$$+DR$$)ER$C#GR$$'HR$$%IR$$'JR&H#MR&'#RR$$#SR$$)TR$$.0S$$01S$$/2S&$-5S$$)6S%$'8S&$#BS&?#GS&I#RS$$%SS$$.3T%$05T&$/8T%$-:T&$+QT$$'RT$$/9U%$.;U$$/<U$$+QU$$+:V$$0;V$$%<V$;#MV$&#NV$$#OV$$%PV$--QV$$/9W$$0:W$$+;W$9#NW$$'OW$--QW$%09X$$/:X$$'NX$$+8Y$$09Y$$):Y$7#MY$$%NY$*-QY$*/8Z$$,9Z$$'MZ$$)8[$$%9[$$#M[$%+7\$$.8\$$)9\$$'7]$$+8]$$-9]$$%M]$$)6^$&.7^$$-8^$$/9^$&)M^$$%7_$)/8_$'-M_$$'R_$'0M`$8#N`$$)P`$$+Q`$(-6a$&09a$$%Na$5#Oa$$+Pa$%-9b$$'Ob$$%8c$$)9c$,#Oc$1#Pc$$)Rc$./6d$$.8d$$'Pd$.#6e$$07e$$+8e$)#Qe$$)Te$$0Ue$$.Ve$$06f$//7f$%%Qf$&%Sf($/Xf$$0Yf$$.Sg('-Xg&$/5h$+07h$$'Xh&)-[h$$/\h$$07i$$%Qi$$'[i$$-\i$%/]i$$.7j$$)Qj$$%[j$$+]j$$07k$+-8k$$%Qk$%)Sk$$+Tk'$-[k%'-]k$'/8l$$+9l$$%Sl$$-Tl&$/Wl$$-8m%)-:m$$);m$$'Qm$%-Sm$$0Vm$$.Wm$$/:n$(-;n$$+<n$$'Rn$$0Wn$&0Xn$$/Yn%%-;o%'-=o$$)>o$$'Bo%$)Do$$#Po$$'Qo$$/Xo$%-[o$$-\o$%/]o$$05p$$.=p$'->p$$+?p$$%Bp$$)Cp$$/Dp$$%Pp$$+Qp$$0Yp$$'Zp$$+[p$$/>q%&-@q$$%Aq$$'Bq$$-Cq$$0Dq$$-Oq$$'Pq$$/Xq$$.Yq$$+Zq$$/[q$$06r$%0@r$$+Ar$$-Br$$0Dr$%/Er$%'Or$$)Pr$$07s$$)8s%$%:s%$)<s$$+@s%$/Ns$$'Os$$/6t$$/7t$$%8t''#<t%$'>t$$%?t$$)@t$$/Dt$'0Et$$%Nt$$-Ot$$05u$$06u$$-7u$%#<u%%#>u$$#?u$$-@u$$0Eu$&)Mu$$%Nu$$/5v$&/6v$%%>v$$)?v$$/Mv$$-Nv$$04w$$.7w$$'<w$$#=w$$)>w$$/Jw%$#Lw$$)Mw$$/6x$$-7x$$)8x$$#9x$$%:x%$#<x$$)=x$$/Dx$$/Ex%$'Jx$$#Kx$$%Lx$$/5y$$.6y$$/7y$$+8y$$%9y$$-:y$$%;y$$-<y$$/Dy$$.Ey$$+Fy$$)Gy$$#Hy$$)Iy$$#Jy$$%Ky$$/Ly$$.6z$$.7z$$08z&$/;z$$0Ez$$0Fz$$+Gz$$%Hz%$-Jz$$0F{&$0]====],
		[====[1)%$+3)%$/5)$$00*$$-1*$$'2*$2#3*$$'4*$$)5*&$/8*$$.0+$$)1+$.#3+%0#5+$$'6+$$+7+%$/9+$$0W+%$0/,$$.0,$%'5,%-#7,$$%8,$$-9,%$/R,$$0S,,$/\,$$0],$$./-$$-7-$+#8-$$%9-$$-:-%$/<-$$.E-$$0F-$$.O-$$0P-&$/S-)$-Y-&$+\-$$-]-%$//.$%+0.$(#8.$)#9.$$%:.$$-;.%$/=.$$0D.$$0E.$%/N.&$/Q.$$-R.$$+S.%%-U.$$-V.$$+W.$$)X.$$'Y.',#].$$'^.$$-_.$%09/$'#:/$$);/%$-=/%$/?/$$.C/$$0D/$$/F/&$.L/$$.M/$$/N/%1-P/%$+R/$%-U/$$)V/$$'W/%.#]/$)#^/$$%/0$&-:0$&#;0$$+<0&--?0'$/C0',-G0%$/I0%$0K0$%/L0%.-P0%$-S0$$)T0$$'U0%+#^0$$#_0$$(;1$$%?1%$/A1%*-G1&+-J1$$/P1$$-Q1$$+R1$$%S1%'#^1$$'_1$$,;2$$)?2%)-J2%+-P2$$)Q2$$'R2$%#^2$$#/3$$/03$$%93$$':3$$);3$)-P3$$%Q3$$#^3$$'/4$%004$$+84$$)94$$+:4$(-P4$,-Q4$$+R4$$%^4$$+05$$-75$$)85%'-Q5%,-S5$$%T5$%#]5$$'^5$$.06$$/16$%'56$$#66$$)76$'-S6$$+]6$$+07$$.57$$+67$%-S7$*-T7$$%Y7%&#[7$$#\7$$%]7$$018$$)38$$#48$$)58$'-?8$$-@8%$)B8$%-T8$)-U8$$%V8$$#[8$$'\8$$/19$$/29$$'39$$-49$$/69$$+89$%+99$%3:9%$/?9$$+@9$(#A9$$%C9&&-F9$$/G9%$-I9$$/U9$(-V9$$%[9$$+\9$$01:$%02:%%/4:$$-6:$%-7:$$/::%$3<:$%/=:$$3>:$$)?:$$'A:$$'B:$$+F:$%)G:$%3H:$$%I:$$)J:$&/K:$$-V:$'-W:$$%X:%$#Z:$$%[:$$/4;$$/7;$$-8;%$/:;$$3;;$%+=;$$)>;%%#A;$'#B;$$)H;$$3I;$$-K;%$/M;$%-W;$&-X;$$'Y;$$#Z;$$-/<$$.0<$$-1<$$+2<%$'4<%$%6<$$'7<%$%9<%$+<<$$%=<$%#B<$&#C<$$%D<$$+E<%$/G<%$-I<$$/K<$$-L<$$/X<$$-Y<$$+Z<$$0/=$$/0=$$%1=+4#9=$$':=$$);=%$#>=$$)?=$$'C=%$#E=$$%F=&$)I=+$+X=$$/Y=$$0.>$$./>$$%0>$2#9>$$):>$%-;>$$'<>$$)=>&$-@>$$)C>$$#D>%$'F>'D#J>'$'N>&7#Q>'$'U>%$%W>$$'X>$$)Y>$&/-?$$0.?$$%/?$0#9?$$';?$$/<?$$+=?&%1@?%$-B?$$)C?$$'D?$$-E?$$%J?&@#M?$7#Q?*/#X?$$'-@$$/.@$$'9@$3#:@$%);@$$+<@$$1@@%$1B@$%-C@$$/D@$$)E@$Y#X@$+#Z@$&0,A$%0-A$$+.A$-#;A$$/<A$$%=A$$'>A&$1AA$%)CA$$%DA$Y#YA$$--B$$%:B$1#;B$$)<B$$/=B'$-BB%4#YB$$+,C$$--C$(#;C$0#<C$$'=C&$%@C%2#YC$%)ZC$$/+D$'0,D$$)<D'/#ZD$'0,E$%+YE$%+,G$$-YG$$-,H$%/-H$$%XH$$%YH$%/-I$$+XI$$+,J$$.-J$$/XJ$%/YJ$$0-K$$0.K$$+QK''#UK%%#WK$$%.L$$//L$$)WL$$-XL$$0.M$$./M$$/0M$$)UM$$#VM$$)WM$$//N$$.0N$$/1N$$+2N*$#UN$$'VN$$/0O$$.1O$$/2O$$+3O)$#QO%%#SO$$#TO$$'UO$$/VO$$02P$$03P$$-4P$$%5P'$#9P$$%:P&$)=P$$+>P$$%?P$$#SP$$)TP$$-UP$$04Q%$/6Q$$)7Q$$%8Q%$):Q$$%;Q$&'<Q$$#=Q$$'>Q$$+?Q$$%QQ$$'RQ$$-SQ$$05R$$06R$$-7R$$)8R$$'9R%'#<R$$%=R$$#>R$$-?R$$)@R$$%AR$$'NR$$#OR$$)PR$$-QR$$/RR$$04S$$05S$$+6S$$'7S%'#<S$$+=S$$)>S$$+?S$$%@S$$)AS$$-BS$$)CS$H#MS$$%NS$$+OS$$-PS%$+RS$$)SS$$-TS%$03T$$-4T$$'5T%*#;T$$#<T$$'=T$$->T$$%?T'<#MT%$'OT((#TT$$%UT$$+VT$$/2U$$-3U$$'4U$)#;U$$'<U$$+=U$$%>U$=#MU%(#TU%(#VU$$)WU$$/1V$$.2V$$%3V$'#9V$$#:V$$);V$$+<V$$%=V$=#VV$+#WV$$'XV$$/1W$$,2W$%'7W$'#8W$%'9W%$+;W%<#WW$*#XW$$)YW$$/1X$%09X$$%:X$;#XX$(#YX$$-ZX$'02Y$$+8Y%9#OY$$)PY$$+QY$$)RY$$%SY$$#YY$$)2Z$$/3Z$$)MZ$$#NZ$$%OZ$%/PZ$$.QZ$$0RZ$$/SZ$$-TZ$$'UZ$%#YZ$%%3[$$04[$$-5[$$+6[$$-7[$(+M[$$'N[$$+P[$$0S[$$0T[$$-5\%$/J\%$#L\$$'M\$$+N\$.-O\$(-P\$)/T\$$0U\$$)Y\$$)4]$$.5]$$/6]$(-J]$$#K]$$'L]%0-U]$%-X]$$'Y]$$+4^$%/5^$)-J^$$%K^$3-V^$$'W^$$%X^$$/Y^$$.3_$$0F_%7#H_$'#I_$$'J_$.-V_$$-W_$$.3`$%/4`$%-7`$$)I`$$)7a$$'Ia$%+Oa$$/2b$$03b$+-4b$$+6b$$)7b$/#Ob$$-Pb$&02c$'/4c$%-6c$$'Hc$('Ic$'-Oc$'/5d$$%6d$,#Wd$$.4e$$)5e$)#Ue$$.Ve$$-We$$/Xe$$,4f$$'Uf$$-Vf$%+Wf%)-Yf$$,2g$%04g$&#Ig$$+Ng$'/Og$&0Tg$$.Ug$$/Yg$'/Hh$-#Ih$$)Th$$0Uh%)-Ii$$'Si$$0Ti$$/3j$$/4j$$%Ij$)#Jj$$+Lj$%-Mj$&/Oj'$/Sj%(-3k$$04k$$-5k$$'Jk$$)Nk((-Yk$$04l$$/5l$$)Jl$&%Ll$&/Wl$$-Xl$$/4m$$05m$$/6m$$'?m$$)@m$%'Am%.#Mm$'-Wm$$/5n$$06n$$+7n$$'?n$%-Kn$'/Un%$/Wn$$,6o$$07o$%/8o$$%9o$$'>o$$'@o$-#Jo$$+Lo$%-So$$-To$$/Uo$$08p$%/9p$$-:p$$+;p&$)>p$$-?p$$+Ip$$'Jp$%/Np$$-Op$$/Pp$$-Qp&$/Tp$$.9q$$/:q'$->q$$/?q$$'Iq$$+Lq&$/Oq&$09r$$.:r%$/<r$$-=r$%/>r$$+?r$+#Hr$$'Ir$$/Jr$$.<s$$0>s$$%Fs$%#Gs$$'Hs$$/Is$$0;t$$0<t$$-=t$$%>t$&#Gt$$-Ht$$0:u$$0;u$$+<u%%#Fu$$)Gu$$09v$$.:v$$+;v$$#Ev$$)Fv$$/9w$%/:w$$';w$$%<w$$'=w$$#>w$$'Dw$$)Ew$$/:x%$+<x$$#=x%$%Ax$$#Bx$$'Cx$$-Dx$$09y$$.:y%$/<y$$'=y$$->y$$%@y$$%Ay$$-By%$0;z$$0<z&$/?z$$-@z$$0]====],
		[====[2($$04($$.1)$$/2)$$)3)$$+4)%$/6)$$07)$$.0*$$01*$$%2*%1#4*$$%5*$$+6*&$/0+$$+1+$-#4+%/#6+$$%7+$$-8+%$/:+$$.T+%$0V+$$.W+($/\+$$0/,$%.0,$$)6,$-#7,$$%8,$$+9,$$-:,%$/Q,$$.R,'$/V,)$-\,%$/^,$$00-$'%7-%*#9-$$+:-$%-;-%$/=-$$.D-%$0O-$$0P-%$/R-%&-T-$$+U-&$-X-$$+Y-$$)Z-'$%^-$$-_-$%0/.$$09.$$';.%%-=.$$/>.$$0C.$$0D.$$/E.$$0M.$$0N.$$/O.$2-P.%&-T.$$-U.$$+V.$$)W.$$'X.'-#\.%(#^.$$%//$'/9/$'#:/$$%=/$/->/$$/?/$$0B/$$0C/$$/D/$0-E/$$/F/%$0L/%$/N/$0-T/$$%U/$$'V/%-#^/$%'_/$%*:0$&#;0$$%<0$$->0$--?0&$/B0%,-E0%--G0($/L0%.-R0$$)S0$$'T0%)#01$%);1$$#<1$%+?1&)-G1(*-P1$$+Q1$$%R1%%#^1$$%;2$$'P2$$'Q2$%#^2$$+/3$$003$$+93$$':3$$);3$$+<3$,-P3$$%R3$$#S3$$'\3$%#]3$$%^3$%004$$-74$$#84$$%94&(-P4$,-Q4$$+R4$$'S4$$#]4$$+05$$/15$$%75$$)85$*-Q5$+-R5$$+S5$$'\5$$']5$$-06$%016$$)66$$%76$)-R6$*-S6$$+T6$$'U6$%#\6$$)]6$$017$$-47$$#57$$)67$&-?7%$-A7$$+S7$)-T7$$)\7$$-18$$/28%$'48$$+58$%-?8$$-@8$$)A8$$%G8$%-H8%$+J8%&-T8$(-U8$$)X8%&#Z8$$#[8$$)\8$$019$$029$$)39$$+49$$/99%$/;9$$-?9$$%@9%%#B9$$+C9$%-H9%$-U9$(-V9$$%W9$$#Z9$$'[9$$.1:$$.2:%$/4:$$-5:%$/9:$%-::%$/>:$$%?:$&#B:$$)E:$%-F:'$/V:$&-W:$$%Z:$$+/;$$00;$$/1;$$+2;%$)4;&$+:;%$-=;$$%>;$%#@;$$'A;$&#B;$$'C;$$+F;$%-G;$$+H;&%-K;%$/M;$%-W;$$-X;$$'Y;$$)Z;$$0.<$$0/<$$-0<$$%1<(5#6<$$'7<($%<<%$#@<$%#B<%%#D<$$)E<$$+G<$$-K<$$-L<$$/N<$$/W<&$/-=$$0.=$$//=$$'0=$3#6='6#:=$%-;=$$'<=$$#==$$%>=$$)?=$$%D=%$#F=%$%H='$)L=%$%N=)$)T=$$+V=$$+W=$$)X=$$/Y=$$0->$$/.>$$%/>$0#;>$%/<>$$+=>$$->>$$+?>%$-A>$$)B>$$'C>$$#D>$$+E>$%'F>24#U>%$'W>$0#X>$$)Y>$%/,?$%0-?$$-.?$-#:?$$'<?$%-=?$$%>?%$'@?$$)A?$%-B?$$/C?%$-U?%/#X?$$%-@$$%:@$3#;@$$'=@'$-B@$$+C@$$'D@%Y#X@$*#Y@$%-Z@$,0,A$%--A$$';A%2#=A$$'>A'$%BA%4#+B$(0-B$(#=B(1#YB$$+,C$%+YC$%),E$$-YE$$+,F$&/YF$$--G$$)XG$$'YG$&/-H$$-XH$$%,I$$.-I$$/.I$$%XI$$)-J$$0.J$$+XJ$$-YJ$$0-K$$..K$$//K$$%UK$$'VK$$#WK$$)XK$$/.L$$0/L$%/UL$%#VL$$'WL$$/XL$$00M$$-VM$$-WM$$00N$$/1N$$-2N$$'3N&$#UN$$+VN$$/1O$$02O$$-3O$$%4O%$#FO*0#MO(%#RO%$#TO$$+UO$$/3P$$04P$$-5P$$)6P$$%7P$%)8P'$-<P$$+=P$$)>P'$#RP$$%SP$$-TP$$/5Q$$/6Q$$-8Q($%=Q$$+>Q$$)?Q&$#MQ&$#PQ$$%QQ$$-RQ$%04R$$,5R$$'6R&+#9R&&#<R$%'=R$$%>R$$-?R$$'@R&$%CR$$'MR$$#NR$%)OR$$-PR%$/SR$$03S$$/4S$$%5S$*#=S$$->S$$)?S$=#@S$$%AS$$)BS$$-CS$$%MS$$'OS$$%PS$$'QS$$%RS$$)SS$$+TS$$-US$$02T$$03T$$+4T$(#<T$$%=T$$+>T$?#@T'<#MT*(#TT$$'UT$$+VT$$/WT$$.2U$$-3U$&#9U$$':U$$);U$$+<U$$)=U$$'TU%)#VU$$%WU$$/XU$$01V$%02V$%+9V$$-:V$$+;V$$'<V%<#VV$+#WV$$%XV$$/9W$$':W%;#WW$*#XW$$)YW$$01X$$.2X$$/3X$$'9X$:#XX$%'YX$%/2Y$$03Y$$-4Y$$)MY$%#NY$$'OY$$)PY%$%RY%$#3Z$$04Z$$/5Z$$-6Z$$+7Z$$)8Z$$#NZ$$+OZ&$/RZ$$-SZ$$'XZ$&#YZ$&-5[$$.6[$$/7[$'-8[$''M[$$)N[%*-P[$+/R[$$0S[$$/T[$$'U[$%#5\$$06\$$-F\%:#H\'$#L\$$%M\$0-S\$$0T\$$+4]$$05]$$/6]$$+H]$$'I]%$#K]$$+L]$2-T]$$/U]$$%X]$$)Y]$$/4^$$/5^%'-H^$(#I^$$#J^$$)K^$3-T^$$0U^$$-V^$$'W^$$+X^$$/3_$$04_$(-7_$%+8_$3#I_$$%J_$--U_$$0V_$$/W_$$03`$&/I`$$)2a$(07a$$)Ia$&+5b$$-6b$$)7b$/#Nb$(-Ob$(/3c$$-5c$$)6c$-#Hc$''Pc$%03d$%/4d$$+5d$*#Id$&-Td$$.Ud$--Vd$$)Wd$$.4e$$%Pe$$.Te$$-Ve%*-Xe$$03f$$-4f$%#Tf$&/Xf$)/Yf$&03g$&/Hg$.#Ig$$+Ng$'/Og$&04h$$%Ih$$%4i$$+Ii$+#Ji$$+Mi$'/Ri$$.Si$$/Ti$)-Yi$%.3j$$04j$$-Jj$%%Oj$*-Pj&$/Sj$(-4k$$/5k$$%Nk$(-Pk&(-4l$$05l$$-Jl$&'Ll$&/Vl$$-Wl$$/Xl$$.5m$$/6m$$+?m$$%@m$$'Am&.#Mm$&-Vm$$/Wm$$06n$$/7n$$)?n$$+@n$%%Kn$&/Un$$/Vn$$07o$$/8o$$-9o%$%;o&$'?o$&-Jo$$)Lo$$-So$$/To$$0Uo$$.8p%$/:p$$+;p&%->p$$+@p$$'Jp$$+Lp&$/Pp%$/Rp$$0Sp$$.9q$$0:q$$/>q$%/@q$+#Iq$$%Jq$$/Lq'$0Pq$$.:r$$0;r%$/=r$$-?r$$+Hr$$'Ir$$-Jr$$0<s$$.=s$$/>s$$-?s$$'Fs$$'Gs$$#Hs$$+Is$$/<t$$0=t$$->t$$'?t$)#Ft$$#Gt$$'Ht$$/;u$$0<u$$+=u%&#Fu$$'Gu$$/Hu$$0:v$%0;v$$-<v$$#Dv$$#Ev$$%Fv$$/;w$$+<w$%'Dw$$)Ew$$/:x$$.;x$$/=x$$#>x$$%Ax%$#Cx$$)Dx$$0;y$$0<y&$+@y$$'Ay$$)By$$+Cy$$.<z$$0=z$$.>z$$/?z$$-@z$$/Az$$0]====],
		[====[M'$$.N'$$0O'%$/Q'$$0I(%$0K('$/O(%$-Q($$+R($$/S($$0G)$$.H)'$/L)$$+M)$$)N)$$'O)&/#R)$$%S)$$-F*$$0G*%$/I*$$-J*$$+K*$$%L*$$'M*%-#R*$)#S*$$)D+$$0E+$$/F+%%-H+$$-I+$$+J+$$'K+%+#S+$%%C,%$/E,$&-H,$$+I,%)#A-$$.B-%$/D-$&-F-$$-G-$$)H-$'#S-$%+@.$$0A.$$/B.%.-F.$$%G.$&#:/$%/;/$%.@/$%/A/$.-E/$$)F/$%#S/$$-*0$$.90$$0<0$$0=0$0->0%$/D0$%+E0$$#R0$$'S0$%/&1$$.'1$$0(1*$//1$$001$$.91$$/:1$--;1$$/<1$.->1&,-E1$$)F1%$%H1$$'R1$$%%2$$0&2$$+'2$$)(2%$%*2$$)+2$$+,2&$-/2&$/22%$072$$.82$$/92$+-;2$,-D2'+-H2$$+I2$$)J2$$'R2$$'S2$$0%3$$-&3)(#,3$$'-3$$%.3$$)/3'$-33%$/53%$073$$/83$,-H3%*-J3$$+K3$$)L3$$'R3$$%S3$$.%4$%+,4&+#/4$$%04$$)14$$+24&$-54%$/74$$+J4&(-M4$$+N4$$'R4$$+$5$%0/5%'#15$$'25$$+35%$-55$$/65%,-M5%'-O5$$'P5%$#R5$$-%6$%-16%$#36$$+46%*-O6$$+P6$$%Q6$$'R6$$/17$$#27$$)37$(-O7$%-P7$$/Q7$$-R7$$.%8$%0&8$$%'8(%#18$$%28$)-P8$$-Q8$$/R8$$0&9$$-/9$$#09$$%19$(-B9$$-C9$&/J9$$-K9&$+N9$$)O9$$%P9%$'R9$$/S9$$0&:$%0':$$)(:'%#/:$$%0:$(-9:$$+>:$$-?:$$/@:&$3D:$$-E:%$/G:$$-H:%$)J:$$'K:*4#R:$$)S:$$/';$%//;$$+9;%$';;$$+>;$%/?;$$)@;$$+A;$$-B;$$/D;$$/E;$$-F;$$+G;$$'H;&6#R;$2#S;$$-T;$$0(<$$))<($#.<$$'/<$(-3<$$+8<$$)9<%'#;<$$'<<$$+?<$$+@<%$/B<$$-C<$$+D<$$%E<$$'F<%7#S<$$%T<$$/'=$$.(=$$/)=$$'*='%#.=$$)3=%$/5=$$-8=$$%;=$'#<=$$'==$$)>=$$+?=$$)@=$$%A=%$'C=&9#S=$-#T=$$-U=$%0(>$$0)>$$+.>$$+1>$$/2>$$+3>%$-5>$%/6>$%-7>$$+8>$&#<>*$#T>$$+)?$$/*?$$)+?%$#-?$$%.?$&-0?$$/1?$$-2?$$%3?$$+4?$$)7?$$'<?%%#>?$$#??$$'@?&7#T?$$)U?$*/*@$$/+@$$',@$$#-@$$+0@$%-1@'$/5@$$)6@%%#9@%$'>@$$'?@$$+T@$%'V@$$.*A$$.+A$$-,A$$%-A$&//A$$/1A%$+3A$$)4A$$'5A$$#8A$$%9A%$-;A%$+=A$$)>A$$/?A$$)+B$$.,B$%/.B$$//B$$+0B$$%1B&4#4B$%%5B$$)6B$$#7B$$)8B$$-9B%$%;B%$)=B$$+>B$$-?B$Q#TB$$#.C$$)/C%2#5C%$-7C$$+8C$$%9C&%1<C$$'=C$$->C$$)TC$%'+D$$/,D$$+-D%0#4D$4#5D$$'6D$$-7D$$)8D$$1<D$$-=D$$)>D$O#*E$$0+E$$+,E$-#5E$3#6E$$)7E$$/8E$%+9E$$):E$$+;E$$/<E$$+=E$P#TE$$%*F$$/+F$+#6F$2#7F$$%9F$$-:F$$);F$$'<F$O#TF$$+UF$%0)G$%0*G$$-7G(1#SG$$'TG$%/*H$$)SH$$))I$&/*I$%%SI$%/TI$$0RJ$$%*K$$)KK(%#PK$$#QK$$'RK$$/SK$$0)L$$0*L$$+PL$$'QL$$-RL$$0)M$$.*M$%/KM$$#LM$$%MM$$)NM%$+PM%$/RM$$.+N$$)HN$$#IN$$'JN$$)KN%$-MN%$+ON$$)PN$$+QN$$-RN%$/*O$$0+O$%/,O$$'HO$$%IO%$+KO$$%LO)(#RO$$%SO%$/,P$%/FP$$#GP$%+HP$$)IP$$'JP%(#RP$)#SP$$'TP$$/UP$'0+Q$$.-Q$%/.Q$$'FQ$$%HQ%%#SQ$%#TQ$%-,R$$..R$%//R$$%0R$$#FR$$+GR$$%/S$$/0S$$+1S$$'2S%$#@S$@#AS$$#BS%$'DS%C#FS$$-GS$$+HS$$%IS$%#SS$$'TS$%//T$$00T%$/2T$$+3T$$'AT$$)BT$$-CT$$+FT$$)GT$%/HT$$#LT'$'PT%%#ST$$)1U$$02U&$/5U$$-6U$$+7U$$)8U$$%9U%$';U$$#AU%$'CU$@#FU$$'HU$$+IU$$%JU$%+KU%$-MU%$)OU$$'SU$%/TU$$04V($09V$$-:V$$/;V$$+AV%=#FV$A#GV$$)HV%$-KV$$%LV$$'MV&%#PV$$#QV$$'RV$$-:W$$-;W$$%GW'B#KW%&#PW$$%QW$$/RW$$08X$$09X$$-:X$$';X$<#MX$$#NX$$'OX$$)PX$$/QX$$07Y$$08Y$$/9Y%:#MY$$%NY$$+OY$)/PY$$06Z$$07Z$$/8Z$$'KZ$%#LZ$$%MZ$--NZ$'-PZ$&.6[$$/7[$$'8[$'#L[$$+5\$$/6\$$%7\$$#K\$$%L\$)-4]$$05]$$+6]$$#7]$$%K]$%)P]$%04^$$.5^$$#6^$$)7^$'-N^$$+4_$$+5_$$'6_$%/8_$%%K_$%+N_%*-P_$4/4`%$)3a$$04a$$)5a%$-8a$$'Ka$$%4b$$-5b$&/6b$&-7b$$+8b$0#Kb$:#Lb$$+Qb$%.4c$(/7c$$)Lc$$'7d$$'Ld$7#Md$$)Qd$'05e$$-6e$$)7e$,#Me$$'3f$$05f$$+6f$$'Mf$0#Nf$$)Of$$-3g$)/5g$$%6g$)#Ng$%'Og$&+4h$$+5h$&#Qh$$.2i$$.4i$$%Ni$*#Qi($0Vi$$.2j$%04j$$)Oj$$)Qj$$/Rj$(-Sj($/Xj$$04k$(-5k$$%Ok$%%Qk$'-Sk('-Xk%$/Zk$$02l$'/5l$$+Xl%*-Zl%$/3m$$-5m$'-6m$$)Om$$)Zm$)-[m$$/\m$$01n$$03n$$+6n$'-7n$$+On$$-[n$)-\n$)/0o$$01o$%/3o$$/7o$&-8o$$)Oo$%/Qo($/Vo%$-]o$'0/p$$-0p$$+2p$$)3p$$%4p$$/8p$&-9p$$+:p$$'>p$$'?p$$)@p$$+Ap$$'Bp$$#Np$$%Pp$$0Tp$$0Up%$/Wp$$-.q$$0/q$$+0q$$#1q%$'3q$$#4q$$+5q$$/9q$$-:q$$+;q$$'>q$$+?q&$/Bq$$)Nq$$+Oq$$0Vq$$0Wq$$/.r$%//r$%%0r$&'1r$$#2r&$'5r$$%6r$$'7r$$+9r$$+:r$$-;r$$+<r$$'=r$$->r$$/Br$$/Cr$$)Nr$%-Wr$&01s$$'2s$%13s$&'4s'&#8s$$+9s$%-:s$$+;s%$/=s$$0Cs$$/Ds$$-Es$$#Ms$%'Xs$$-Ys$%%Zs$$+/t$$-1t$$18t$%%:t$$/;t$$0Dt$$0Et$$-Ft$$'Nt$%.Xt$$/Zt$$)[t$$/\t$$0/u$$/0u$$%1u$$#2u$$'9u$$/:u$$0Eu$$0Fu$$-Mu$$)Xu'$0/v$$00v$$/1v$$%2v&$#5v$$'6v$$%7v$$+8v$$/Fv$$0Gv$$+Hv&&#Mv$%-0w$$01w$$/2w$$-3w$$+4w$$-5w$$/6w%$0Fw$$.Gw$$)Fx$%0Gx$$%Lx$$)Mx$$0Gy$$/Hy$$%Iy%$'Ky$$%Ly$$/Gz$$0Hz$$-Iz$$+Jz%$/]====],
		[====[L$&$0O$$$/P$$$0I%$$0J%'$/N%&$-Q%$$/G&$$.H&&$/K&$$+L&$$)M&$$%N&$$'O&%1#Q&$$)F'$$0G'$$/H'%$-J'$$+K'$$'L'&.#Q'$$#R'$%&D($$0E($$/F(%%-H($$-I($$)J(%,#Q($&'C)$$0D)$$/E)$&-H)$$)I)$+#R)$$.B*%$/D*$&-F*$$-G*$$%H*$)#R*$$-A+$%/B+%$-F+$$%G+$'#Q+$'#R+$'+@,$%/B,$$+C,$2-E,$$)F,$&#9-$$.?-$$0A-$%+B-$1-D-$$+E-$$'8.$$09.$%/<.$$.=.$$0>.%$/@.$--D.$$'E.$$#8/$$.:/&$/=/&.-A/$,-D/&$)G/$$'Q/$%'R/$%-80$$/90'--D0&+-G0$$+H0$$'+1&$.71$$/81$.-G1%*-I1$$+J1$$)K1$$%Q1$%%R1$&0&2$$0'2-$/12'$062$$072$/-I2&)-L2$$)M2$$'N2$$#%3$$-&3%$)(3$$%)3'$)-3$$+.3'$-23'$/63$/-L3$'-M3$$+N3$$%Q3$$)$4$$0%4$$)&4+)#.4$$%/4$$)04$$+14'$-54$$/M4%&-O4$$+P4$$'Q4$$-$5$$.%5$&%.5%'#05$%#15$$%25$$+35&,-O5$%-P5%$/R5$$.$6$%/16$$#26$$)P6%$-R6$$/S6$$.07$$'17$$)27$*-L7$$)M7%$%O7%$'Q7$6#R7$$)S7$$/T7$$.$8$$0%8$$+08$$+18$)-@8%$/D8$$-E8&$/H8$$+I8%$%K8$$'L8(5#R8$4#S8$$-T8$%/%9$$-.9$&#/9$$%09$*-@9$$/A9$%-D9$$/E9$$-F9$$+G9$$%H9'5#S9$$'U9$%0%:$$/&:$$%':*%#/:$$)9:$$+::$$%;:$$)<:&$-?:$$/@:$$-D:$$)E:$$%F:%7#S:$1#T:$$+%;$$0&;$$+/;$$+9;$$%:;%'#<;$$%=;$$+>;%$-@;$$+A;$$)B;$$%C;$$'D;%:#T;$$%U;$$/&<$$/'<$$%(<)%#.<$$%/<$(-8<$$+9<$$'<<%&#><&$'A<&9#T<$-#U<$$-V<$$.&=$$0'=$$-.=$$)8=$$'9=$&#>=&$#U=$$+V=$%0'>$$0(>$$%)>($#.>$$+1>($/7>$$%8>$%#>>%$%@>$U#U>$$)(?$$/)?$$'*?&$#-?$$%.?$&-1?($-6?$$%7?$%#:?%$'<?$$#=?$$%>?$$-??$$'U?$$%V?$(/(@$$0)@$$-*@$$'+@%$#-@$$-0@$$/1@$$-2@%$+4@$$%5@$$'6@$$#8@$$'9@$$+:@$$-;@$$)<@%$->@$$%?@$T#U@$%')A$$0*A$$-+A%$'-A$%//A$$/0A$$+1A$$%2A$$'3A$6#4A$$'5A$%)6A$$'7A$$%8A$%-9A%$%;A$%+<A$$-=A$$'>A$S#*B$$0+B$$/,B$$-.B$$//B$$+0B&3#4B$5#6B$$+7B$$/9B$$):B$$+<B$$'=B$Q#UB$%%,C$$/-C$$+.C$$%/C$$'5C$4#6C%$'8C$$%9C%$';C%5#+D$$/,D$$)-D&/#6D(3#UD$$)VD$$0*E$$0+E$$+,E$,#UE$$-*F$%/+F$$'TF$$%UF$$/+G$'#TG$$+UG$$0)H$%0*H$%+SH$$%TH$$/RI$$'SI$$-*J$$-LJ%$#NJ$$'OJ&$%RJ$$-*K$%/+K$$'HK&$#KK$$)LK%$-NK&$+QK$$-RK$$/SK$$0+L$$%HL$$#IL$$'JL%$+LL$$)ML$$%NL')#RL$$'SL$$+TL$$/*M$$0+M$$)HM$$%IM$$+JM$$%KM&(#RM%*#TM$$%UM$$/+N$%/,N$$'FN$%#GN$$'HN$$+IN$$'JN$'#TN$'#UN$$+VN$'0,O$$-GO$%)HO$$'IO$&#UO$%),P$$/-P$$+.P%$#FP$%'HP$$#,Q$$.-Q$$/.Q$$)/Q$$#GQ$%-HQ$$%UQ$$+.R$$//R$$-0R$$'1R%$#AR$A#BR$$'CR%$)ER%D#HR$$)IR$$'JR$%)KR&$+NR$$)OR$%'PR%&#TR$$'UR$$//S$$00S$$/1S$$+2S$$%BS%$)DS$$%GS$$'HS$$+IS$$)KS$$%LS%$'NS$$%TS$$+1T$$02T$$/3T$$-4T$$)5T$$%6T$$'7T'$#BT&?#GT(G#LT'&#RT$$#ST$$+TT$$04U%$06U$$.7U$$,8U&$+;U%$-PU$%#QU$$'RU$$-SU$$0:V$$/;V$$-<V$$%QV$$-RV$$09W$$0:W$$+;W%:#LW%%#NW$$#OW$$'PW$$-QW$&08X$$09X$$-:X$9#NX$$)OX$.-PX$'/8Y$$/9Y$$%LY$%#MY$$'NY$,-7Z$$08Z$$+9Z$(#MZ$$)QZ$%.7[$$-8[$%#L[$%'M[$$+6\$$07\$&+M\$'-P\$,-Q\$$06]$$.8]$$+L]$%%Q]$//6^$$+8^$&-5_$%06_$$-7_$&/9_$$'L_$$'6`$)/9`$$%L`$<#M`$$)5a$&.8a$$+9a$$'Ma$$%Ra$(07b$%-8b$$)9b$.#Mb$7#Nb$$+8c$$%Nc$$'Oc$$+5d$%07d$$)8d$+#Nd$3#Od$$%7e$$%Oe$/#Pe$$)5f$(/6f$$-7f$$'Pf$$%Rf$(/Sf$$.Tf%$06g$$)7g$'#Pg$$'Sg$$-Tg&$/Wg%$06h$%'Ph$'#Sh$$+Th'(-Xh%$/Zh$$04i$%.Qi$%-Si$'-Xi%*-Zi$$/[i$$06j$$)Zj$$+[j%$/4k$$05k$+-6k$$+7k$$'Qk$'/Rk$%-Zk%*-\k$$/]k$$04l$*/6l$)-7l$$+8l$$'Pl$$'\l$'-]l$'/7m%(-9m$$%Pm$$%Rm'$/Vm%$-9n$(-:n$$);n$$'<n$$#Pn$$)Un$$0Vn%$/:o$(-;o$$+<o$$'Po$$+Qo$$0Wo$$/;p$'-<p$$+=p$$'@p$$%Ap$$/Bp$$-Cp%$#Pp$%-Wp$$.Xp$$/Yp$$-\p$%/]p$$0<q%&->q%$'@q$$/Aq%$0Cq$$+Dq$$#Oq$$'Wq$%/Xq$%)Yq$%+6r%$+8r$$->r$$+?r$$/@r$$0Cr$$0Dr$$%Or$$)Pr$$0Zr$$-[r$$/\r$$04s$$-5s%$'7s$(#8s$$'9s$$)>s$$/?s$$0Ds$$/Es$$'Fs$%#Os$$-Xs&$02t$$03t$$+4t$$'5t%&#8t%&#:t$$';t$$)<t$$-=t$%/>t$$0Dt$$0Et$$+Nt$$%Ot$%02u$$-3u%$#:u%$#<u$$%Eu$$/Fu$$'Nu$$+2v$%/3v$$%4v$$#:v$$#;v$$'<v$$-Ev$$0Fv$$)Mv$$'Nv$$-3w$$#4w%$'6w$%#8w$$#9w$$':w$$);w$$/Fw$$,Mw$$)Nw$$02x$$03x$$+4x$$)5x$$#7x$$'8x$$)9x$$/:x$$0Fx$$.Gx$$%Hx'$#Mx$$-3y$$04y$$/5y$$)6y$$+7y$$-8y$$0Fy$$0Gy$$-Hy$$#Iy$$'Jy%$#Ly$$+My$$04z$$.5z%$0Gz$$/Hz$$%Iz$$+Jz$$%Kz$$+Lz$$0G{$$.H{'$0]====],
		[====[I#%$0K#'$/O#$$0H$$$0I$&$/L$%$-N$$$+O$$$-P$$$.F%$$0G%$$/H%%$-J%$$+K%$$%L%$$'M%&0#P%$$&D&$$0E&%$/G&%$-I&$$)J&$$'K&%.#P&$$'C'$$0D'$$/E'&$-H'$$%I'%,#P'$$%B($$0C($$/D($&-E($$-F($$+G($$'H($*#P($$)A)%$/C)$&-E)$$+F)$$'G)$)#P)$$%Q)$$.@*%$/B*$$+E*$$'F*$(#P*$%)Q*$*0?+$$/@+&/-D+$$)E+$&#>,$$0?,$/-C,$$+D,$%#P,$$%7-$$.8-$$0=-$$0>-$$/C-$$'P-$')7.%$/:.$$0;.$$/<.&.-C.%$%E.$$'7/$0-8/$$/9/&--C/&+-F/$$)G/$$%H/$$'60$$080$--F0&*-I0$$%J0$$'51$$061$$/I1$)-J1$$+K1$$)L1$$'P1$%+&2%$0(2,$/12&$042$$.52$$/62$/-J2%'-L2$$+M2$$)N2$$'O2$$#$3$$0%3$$/&3$$-'3'$++3*$-23&$/53$.-L3&&-O3$$+P3$$-$4$$/%4$$%&4(+#+4%$'-4$$%.4$$)/4$$+04($-O4%$/Q4$$0#5$&0$5$&)%5$'#+5&*#.5$'#/5$$'05$$)15'$-O5$$)P5$$+Q5$$/R5$$0/6$$#06$$'16$$+26&*-J6$$+K6%$)M6$$%N6$$'O6%5#Q6$$'R6$$/S6$$0/7$$'07$$+17$*-@7%$/B7$&-C7$$-D7&$/G7$$-H7$$)I7$$'J7(5#Q7$4#R7$$%S7$$/T7$$.$8$$-/8$$)08$,-?8$$/@8$%-A8$$+C8%$/E8$$-F8$$)G8$$'H8%6#R8$2#S8$$-T8$$0$9$%/%9$$%.9$$'/9$*-99$$+:9'$->9$%/?9$%-A9$$-C9$$-D9$$)E9&6#S9$$'T9$$/%:$$+.:$$%8:$$+9:%$';:$$)<:%$-@:%$+B:$$)C:$$'D:$:#S:$.#T:$$+U:$$0$;$$.%;$$/.;$$+8;$$)9;&'#<;$$'=;%$)?;$$'@;%Y#B;%9#T;$$)U;$&/%<$$0&<$$+'<)$#-<$$'.<$(-7<$$+8<$&#<<'$#T<$$%%=$$.&=$$/'=$$)(=($#-=$$)2=&$/7=$$%<=$%#==%$'?=$V#T=$$'&>$$0'>$$/(>$$')>&%#,>$$#->$$+1>%$/3>$%-4>%$/6>$$%7>$&#=>%$)T>$&#U>$$-V>$%0'?$$0(?$$-,?$$'-?$$-1?%$-4?$$+5?$$%6?$%#8?$$'9?$&+:?%$)<?%$->?$$'U?$$+(@$$0)@$$)*@%$#,@$$)-@$&//@$$/1@$$+2@$$)3@$$%4@$$'5@$$#8@$$-:@$%+;@$$/<@$$)=@%R#U@$$-)A$$0*A$$%+A$$#,A$$-.A$$//A$$-0A$$%1A&4#4A%$)6A$$'7A$$-8A$$/;A$$%<A$6#TA$$'UA$$/*B$$0+B$$+,B$$/.B$$-/B$$'0B$3#4B$$'5B&$)8B%$%:B$$';B$5#TB$$%UB$&0+C$$/,C$$+-C%$'/C$1#4C*3#TC$$+*D$$0+D$$+,D&.#TD$$-*E$$-+E$+#SE$$%TE$$/)F$$0*F$$%SF$$+)G$$/*G$$'RG$$)SG$$0)H$$-*H$$#OH%$'QH$$%RH$%/)I$'/*I$%'JI$$#KI$$'LI$$%MI$$)NI$$+OI%$-QI$$/SI$$.JJ$%)KJ$$+LJ$$)MJ$$%NJ&$'QJ$-#RJ$$'SJ$$)TJ$$/*K$$%HK$$'IK$$+KK)(#RK%*#TK$$%UK$$/*L$$+EL$(#FL$%#GL$$'HL$$)IL$$%JL$'#TL$'#UL$$)VL$$0)M$$0*M$%/+M$$'GM$&)HM$$%IM$'#UM$$'VM$%.+N$%/FN$$'HN$&#UN$$%,O$$--O%$#FO$$%UO$$+VO$$0+P$$0,P$$/-P$$).P$$'FP$$'GP$$-JP$$%KP&%)NP$$%OP%$#TP$$'UP$$.-Q%$//Q$$)BQ$$#CQ$$%DQ$$+EQ$$'FQ$J#GQ'$+NQ$$+OQ$$'PQ$'#TQ$$+.R$$0/R%$/1R$$%2R%$#BR$$'CR$$+DR$$%ER$C#GR$$'HR$$%IR$$'JR&H#MR&'#RR$$#SR$$)TR$$.0S$$01S$$/2S&$-5S$$)6S%$'8S&$#BS&?#GS&I#RS$$%SS$$.3T%$05T&$/8T%$-:T$$+;T$$-<T$%+QT$$'RT$$/9U%$0;U$$/PU$$'QU$$+:V$$0;V$$)<V$;#MV$&#NV$$#OV$$%PV$$+QV$$/9W$$0:W$$+;W$9#NW$$'OW%,-QW$%09X$$/:X$$'NX$$+8Y$$09Y$$):Y$7#MY$$%NY$*-QY$*/8Z$$,9Z$%#MZ$$)8[$$%M[$%+7\$$.8\$$)9\$$'7]$$+8]$$/9]$$%M]$%)6^$'.7^%$-9^$&)7_$)/8_$'-M_$$'R_$'0M`$8#N`$$)O`$$-P`$$+Q`$'-9a$$%Na$5#Oa$$+Pa$%-6b$'09b$$'Ob$$%8c$$)9c$,#Oc$1#Pc$$)Rc$./8d$$'Pd$.#Qd$$+7e$$+8e$)#Qe$$)Te$$0Ue$$.Ve$$06f$//7f$%%Qf$&%Sf($/Xf$$0Yf$$.Sg('-Xg&$/5h$+07h$%'Xh&)-[h$$/\h$$0Qi$$'[i$$-\i$%/]i$$.7j$$)Qj$$%[j$$+]j$$07k$+-8k$$%Qk$%)Sk$$+Tk'$-[k%'-]k$'/8l$*-9l$$%Sl$$-Tl&$/Wl$$-9m$)-:m$$);m$$'Qm$%-Sm$$0Vm$$.Wm$$/:n$(-;n$$+<n$$'Rn$$0Wn$&0Xn$$/Yn%%-;o%'-=o$$)>o$$'Bo%$)Do$$#Po$$'Qo$$/Xo$%-[o$$-\o$%/]o$$05p$$.=p$'->p$$+?p$$%Bp$$)Cp$$/Dp$$%Pp$$+Qp$$0Yp$$'Zp$$+[p$$/>q%&-@q$$%Aq$$'Bq$$-Cq$$0Dq$$-Oq$$'Pq$$/Xq$$.Yq$$+Zq$$/[q$$06r$%0@r$$+Ar$$-Br$$0Dr$%/Er$$'Or$$)Pr$$07s$$)8s&$%;s$$)<s$$+@s%$/Es$%%Ns$$'Os$$/6t$$/7t$$%8t'&#<t%$'>t$$%?t$$)@t$$/Dt$'0Nt$$-Ot$$05u$$06u$$-7u$%#<u%%#>u$$#?u$$+@u$$0Eu$&)Mu$$%Nu$$/5v$&/6v$%%>v$$)?v$$/Mv$$-Nv$$04w$$.7w$$%8w$$'9w'$#=w$$)>w$$/Jw%$#Lw$$)Mw$$/6x$$-7x$$)8x$$#9x$$%:x%$#<x$$)=x$$/Dx$$/Ex%$'Jx$$#Kx$$%Lx$$/5y$$.6y$$/7y$$+8y$$%9y$$-:y$$%;y$$-<y$$/Dy$$.Ey$$+Fy$$)Gy$$#Hy$$)Iy$$#Jy$$%Ky$$/Ly$$.6z$$.7z$$08z&$/;z$$0Ez$$0Fz$$+Gz$$%Hz%$-Jz$$0F{&$0]====],
	}

	local cat = create("Frame", {
		Name = "Cat", Size = UDim2.fromOffset(WIDTH, HEIGHT), BackgroundTransparency = 1, Visible = false, ZIndex = 5,
	}, gui)

	-- The fur colors (the first six) are tinted. Outline, nose and eyes stay the same
	local TINTS = {
		Color3.new(1, 1, 1), Color3.fromRGB(255, 170, 85), Color3.fromRGB(70, 70, 80),
		Color3.fromRGB(165, 165, 175), Color3.fromRGB(255, 180, 215), Color3.fromRGB(150, 190, 255),
	}
	local function fur(index)
		local color = COLORS[index]
		local tint = TINTS[hub.catColor] or TINTS[1]
		if index > 6 then return color end
		return Color3.new(color.R * tint.R, color.G * tint.G, color.B * tint.B)
	end

	local built = {} -- each picture is made the first time it is needed
	local function picture(index, mirrored)
		local key = mirrored and -index or index
		if built[key] then return built[key] end
		local holder = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, cat)
		local data = FRAMES[index]
		for at = 1, #data, 5 do
			local x, y, width, height, paint = string.byte(data, at, at + 4)
			x, y, width, height, paint = x - 35, y - 35, width - 35, height - 35, paint - 35
			create("Frame", {
				Position = UDim2.fromOffset(mirrored and WIDTH - x - width or x, y),
				Size = UDim2.fromOffset(width, height),
				BackgroundColor3 = fur(paint // 2 + 1), BackgroundTransparency = paint % 2 * 0.5, BorderSizePixel = 0,
			}, holder)
		end
		built[key] = holder
		return holder
	end

	-- A second cat that follows your character, with its own color
	do
		local enabled, tint, mate, holder, billboard, zoom = false, 1, nil, nil, nil, nil
		local pictures, current, beat = {}, nil, 0

		local function removeMate()
			if mate then mate:Destroy() end
			if billboard then billboard:Destroy() end
			mate, billboard, holder, current = nil, nil, nil, nil
			table.clear(pictures)
		end

		local function drawn(index, mirrored)
			local key = mirrored and -index or index
			if pictures[key] then return pictures[key] end
			local page_ = create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }, holder)
			local data = FRAMES[index]
			for at = 1, #data, 5 do
				local x_, y_, width, height, paint = string.byte(data, at, at + 4)
				x_, y_, width, height, paint = x_ - 35, y_ - 35, width - 35, height - 35, paint - 35
				local color = COLORS[paint // 2 + 1]
				if paint // 2 + 1 <= 6 then
					local shade = TINTS[tint]
					color = Color3.new(color.R * shade.R, color.G * shade.G, color.B * shade.B)
				end
				create("Frame", {
					Position = UDim2.fromOffset(mirrored and WIDTH - x_ - width or x_, y_),
					Size = UDim2.fromOffset(width, height),
					BackgroundColor3 = color, BackgroundTransparency = paint % 2 * 0.5, BorderSizePixel = 0,
				}, page_)
			end
			pictures[key] = page_
			return page_
		end

		connect(RunService.RenderStepped, function(delta)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local camera = workspace.CurrentCamera
			if not (enabled and root and camera) then return end
			local spot = root.Position - root.CFrame.LookVector * 3 + root.CFrame.RightVector * 3 - Vector3.new(0, 1, 0)
			if not (mate and mate.Parent and billboard.Parent) then
				removeMate()
				mate = create("Part", {
					Name = "AdamsHubPet", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false,
					Transparency = 1, Size = Vector3.new(1, 1, 1), Position = spot,
				}, workspace)
				billboard = create("BillboardGui", {
					Name = "Cat", Adornee = mate, ResetOnSpawn = false, Size = UDim2.fromOffset(WIDTH, HEIGHT),
				}, playerGui)
				holder = create("Frame", { Size = UDim2.fromOffset(WIDTH, HEIGHT), BackgroundTransparency = 1 }, billboard)
				zoom = create("UIScale", {}, holder)
			end
			local gap = spot - mate.Position
			if gap.Magnitude > 40 then
				mate.Position = spot
			else
				mate.Position += gap * math.min(delta * 5, 1)
			end
			-- Smaller when the camera is far away, like a real pet
			local size = math.clamp(14 / (camera.CFrame.Position - mate.Position).Magnitude, 0.3, 1.6)
			zoom.Scale = size
			billboard.Size = UDim2.fromOffset(WIDTH * size, HEIGHT * size)
			beat += delta * (gap.Magnitude > 1 and 12 or 8)
			local wanted = drawn(ORDER[math.floor(beat) % #ORDER + 1], gap:Dot(camera.CFrame.RightVector) > 0.5)
			if wanted ~= current then
				if current then current.Visible = false end
				wanted.Visible, current = true, wanted
			end
		end)

		local frame = card(13, 92, tabs["Visuals"].page)
		words(frame, "Follower Cat", 14, 14, 14, -90, 18)
		local switch = button({
			Name = "PetSwitch", Text = "Off", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 9),
			Size = UDim2.fromOffset(56, 28), BackgroundColor3 = THEME.Background,
		}, frame)
		local function flip()
			enabled = not enabled
			switch.Text = enabled and "On" or "Off"
			switch.BackgroundColor3 = enabled and THEME.Accent or THEME.Background
			if not enabled then removeMate() end
		end
		connect(switch.Activated, flip)
		table.insert(hub.switches, { name = "Follower Cat", flip = flip, isOn = function() return enabled end })

		local rings = {}
		local function choose(index)
			tint = index
			removeMate() -- redrawn in the new color on the next frame
			for i, ring in ipairs(rings) do ring.Transparency = i == index and 0 or 1 end
		end
		for index, color in ipairs(TINTS) do
			local dot = create("TextButton", {
				Name = "PetColor" .. index, Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = color,
				Position = UDim2.fromOffset(14 + (index - 1) * 36, 52), Size = UDim2.fromOffset(24, 24),
			}, frame)
			dot:SetAttribute("Swatch", true)
			corner(dot, 12)
			rings[index] = create("UIStroke", {
				Color = Color3.new(1, 1, 1), Thickness = 2.5, Transparency = index == 1 and 0 or 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}, dot)
			rings[index]:SetAttribute("Swatch", true)
			connect(dot.Activated, function() choose(index) end)
		end
		table.insert(hub.values, { get = function() return tint end, set = choose })
		gui.Destroying:Connect(removeMate)
	end

	-- x is how far along the top of the menu it is, from 0 to 1
	local x, direction, shown = 0, 1, nil
	local clock = 0

	function hub.paintCat() -- throw the pictures away so they are drawn in the new color
		for _, holder in pairs(built) do holder:Destroy() end
		table.clear(built)
		shown = nil
	end
	connect(RunService.RenderStepped, function(delta)
		cat.Visible = window.Visible and hub.cat
		if not cat.Visible then return end
		local room = math.max(window.AbsoluteSize.X - WIDTH - 24, 1)
		x += direction * hub.catSpeed * delta / room
		if x >= 1 or x <= 0 then -- turn around at each end
			x = math.clamp(x, 0, 1)
			direction = -direction
		end
		-- Faster walking also moves the legs faster
		clock += delta / math.clamp(4.5 / hub.catSpeed, 0.04, 0.25)
		local beat = math.floor(clock) % #ORDER + 1
		-- The drawing faces left, so it is flipped to walk right
		local wanted = picture(ORDER[beat], direction > 0)
		if wanted ~= shown then
			if shown then shown.Visible = false end
			wanted.Visible, shown = true, wanted
		end
		local corner_ = window.AbsolutePosition
		-- Feet on the top edge. If the menu is at the top of the screen the cat stays visible
		cat.Position = UDim2.fromOffset(corner_.X + 12 + room * x, math.max(corner_.Y - HEIGHT + 2, 0))
	end)
end

---------------------------------------------------------------- Loading screen
local loader = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(260, 80), BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
}, gui)
corner(loader, 12)
label({ Text = "Loading...", Size = UDim2.new(1, 0, 0, 48) }, loader)
local track = create("Frame", {
	Position = UDim2.fromOffset(20, 52), Size = UDim2.new(1, -40, 0, 8),
	BackgroundColor3 = THEME.Panel, BorderSizePixel = 0,
}, loader)
local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0 }, track)
tween(fill, 1.2, { Size = UDim2.fromScale(1, 1) })
task.delay(1.35, function()
	if not gui.Parent then return end
	loader:Destroy()
	loaded = true
	window.Visible, openButton.Visible = true, true
	print("[Adam's Hub] Loaded")
end)
