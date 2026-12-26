--// Rinkaze X AIZEN Panel — RINZEN Society Edition
--// Clean, modular, Delta-ready UI with zero dead controls
--// Palette: Deep Obsidian Violet (#0F0A17) + Royal Purple (#733399) + Electric Amethyst (#9B7BFF)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StarterGui = game:GetService("StarterGui")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local me = LocalPlayer

-- Safe Parent for Delta / Executors
local ParentGui = (gethui and gethui()) or game:GetService("CoreGui")
if ParentGui:FindFirstChild("RinkazeXAizenPanel") then
	ParentGui:FindFirstChild("RinkazeXAizenPanel"):Destroy()
end

-- Dimensions
local BASE_W, BASE_H = 660, 404
local MINI_W, MINI_H = 660, 46
local SIDEBAR_W = 54
local TOPBAR_H = 44

-- Theme Colors
local Colors = {
	BG_Main      = Color3.fromRGB(15, 10, 23),
	BG_Sidebar   = Color3.fromRGB(20, 13, 31),
	BG_Card      = Color3.fromRGB(28, 18, 43),
	BG_CardDark  = Color3.fromRGB(21, 13, 33),
	BG_Inner     = Color3.fromRGB(39, 26, 60),
	BG_Input     = Color3.fromRGB(19, 12, 30),
	Purple       = Color3.fromRGB(115, 51, 153),
	Accent       = Color3.fromHex("#9b7bff"),
	AccentSoft   = Color3.fromRGB(168, 145, 255),
	Success      = Color3.fromRGB(96, 219, 156),
	Warning      = Color3.fromRGB(255, 200, 96),
	Danger       = Color3.fromRGB(255, 104, 120),
	TextWhite    = Color3.fromRGB(246, 243, 255),
	TextMuted    = Color3.fromRGB(190, 178, 222),
	TextDim      = Color3.fromRGB(132, 118, 166),
}

-- Runtime Settings
local NoLagMode = false
local FloatingMode = true
local TopBarGifEnabled = true
local PillScale = 1
local UserWindowScale = 1
local PanelAlive = true
local uiConns = {}

local function TrackConn(conn)
	if conn then table.insert(uiConns, conn) end
	return conn
end

-- UI Helpers
local function Create(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	if parent then inst.Parent = parent end
	return inst
end

local function AddCorner(parent, radius)
	return Create("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, parent)
end

local function AddPadding(parent, top, right, bottom, left)
	return Create("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingRight = UDim.new(0, right or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
	}, parent)
end

local function AddGradient(parent, c1, c2, rot)
	return Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c1 or Colors.Purple),
			ColorSequenceKeypoint.new(1, c2 or Colors.Accent),
		}),
		Rotation = rot or 45
	}, parent)
end

local function AddGlowStroke(parent, thickness, transparency, animated)
	local stroke = Create("UIStroke", {
		Thickness = thickness or 1.2,
		Transparency = transparency or 0.35,
		Color = Color3.fromRGB(255, 255, 255),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, parent)
	local grad = AddGradient(stroke, Colors.Purple, Colors.Accent, 0)
	if animated then
		local conn
		conn = RunService.RenderStepped:Connect(function(dt)
			if not PanelAlive or not stroke.Parent then
				if conn then conn:Disconnect() end
				return
			end
			if NoLagMode then return end
			grad.Rotation = (grad.Rotation + dt * 32) % 360
		end)
		TrackConn(conn)
	end
	return stroke, grad
end

local function Tween(obj, time, props, style, dir)
	if not obj or not obj.Parent then return nil end
	local t = TweenService:Create(
		obj,
		TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	t:Play()
	return t
end

local function AddHover(btn, normalBg, hoverBg, scaleAmt)
	local uiScale = btn:FindFirstChildOfClass("UIScale") or Create("UIScale", {Scale = 1}, btn)
	btn.MouseEnter:Connect(function()
		if NoLagMode then return end
		Tween(uiScale, 0.14, {Scale = scaleAmt or 1.04})
		if hoverBg then Tween(btn, 0.14, {BackgroundColor3 = hoverBg}) end
	end)
	btn.MouseLeave:Connect(function()
		if NoLagMode then uiScale.Scale = 1; if normalBg then btn.BackgroundColor3 = normalBg end; return end
		Tween(uiScale, 0.14, {Scale = 1})
		if normalBg then Tween(btn, 0.14, {BackgroundColor3 = normalBg}) end
	end)
	btn.MouseButton1Down:Connect(function()
		if not NoLagMode then Tween(uiScale, 0.07, {Scale = 0.95}) end
	end)
	btn.MouseButton1Up:Connect(function()
		if not NoLagMode then Tween(uiScale, 0.12, {Scale = scaleAmt or 1.04}) end
	end)
end

-- ScreenGui
local ScreenGui = Create("ScreenGui", {
	Name = "RinkazeXAizenPanel",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true
}, ParentGui)

--========================================================
-- TOAST NOTIFICATION SYSTEM (RINZEN Society Welcome)
--========================================================
local ToastHolder = Create("Frame", {
	Name = "ToastHolder",
	Size = UDim2.new(0, 320, 0, 140),
	Position = UDim2.new(1, -18, 0, 18),
	AnchorPoint = Vector2.new(1, 0),
	BackgroundTransparency = 1,
	ZIndex = 100
}, ScreenGui)

local ToastLayout = Create("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Top
}, ToastHolder)

local function ShowToast(title, body, accentColor, duration)
	accentColor = accentColor or Colors.Accent
	duration = duration or 4.5

	local toast = Create("Frame", {
		Size = UDim2.new(0, 300, 0, 58),
		BackgroundColor3 = Colors.BG_CardDark,
		BackgroundTransparency = 0.05,
		ClipsDescendants = true,
		ZIndex = 101
	}, ToastHolder)
	AddCorner(toast, 12)
	AddGlowStroke(toast, 1.2, 0.25, false)

	local bar = Create("Frame", {
		Size = UDim2.new(0, 4, 1, -14),
		Position = UDim2.new(0, 8, 0, 7),
		BackgroundColor3 = accentColor,
		ZIndex = 102
	}, toast)
	AddCorner(bar, 2)

	Create("TextLabel", {
		Size = UDim2.new(1, -28, 0, 18),
		Position = UDim2.new(0, 20, 0, 9),
		BackgroundTransparency = 1,
		Text = title,
		Font = Enum.Font.GothamBlack,
		TextSize = 11.5,
		TextColor3 = Colors.TextWhite,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 102
	}, toast)

	Create("TextLabel", {
		Size = UDim2.new(1, -28, 0, 24),
		Position = UDim2.new(0, 20, 0, 27),
		BackgroundTransparency = 1,
		Text = body,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = Colors.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		ZIndex = 102
	}, toast)

	local tScale = Create("UIScale", {Scale = 0.9}, toast)
	Tween(tScale, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	task.delay(duration, function()
		if toast and toast.Parent then
			Tween(tScale, 0.18, {Scale = 0.88})
			Tween(toast, 0.18, {BackgroundTransparency = 1})
			task.wait(0.2)
			if toast and toast.Parent then toast:Destroy() end
		end
	end)
end

local function SendWelcomeMessage()
	ShowToast(
		"RINZEN SOCIETY",
		"You're now a member of RINZEN Society.",
		Colors.Accent,
		5.5
	)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Rinkaze X AIZEN Panel",
			Text = "You're now a member of RINZEN Society.",
			Duration = 5
		})
	end)
end

--========================================================
-- MAIN WINDOW
--========================================================
local Main = Create("Frame", {
	Name = "MainFrame",
	Size = UDim2.new(0, BASE_W, 0, BASE_H),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Colors.BG_Main,
	BackgroundTransparency = 0.08,
	ClipsDescendants = true
}, ScreenGui)
AddCorner(Main, 16)
local MainStroke = AddGlowStroke(Main, 1.6, 0.2, true)

-- Ambient soft gradient wash
local BgWash = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 0.96,
	ZIndex = 0
}, Main)
AddCorner(BgWash, 16)
AddGradient(BgWash, Colors.Purple, Colors.Accent, 135)

-- Auto-fit scaling for mobile & small screens
local FitScale = Create("UIScale", {Scale = 0.9}, Main)
local function UpdateFitScale()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local ratioW = (vp.X - 24) / BASE_W
	local ratioH = (vp.Y - 24) / BASE_H
	local base = math.clamp(math.min(ratioW, ratioH, 1), 0.52, 1)
	if NoLagMode then
		FitScale.Scale = base * UserWindowScale
	else
		Tween(FitScale, 0.28, {Scale = base * UserWindowScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end
end
UpdateFitScale()
if workspace.CurrentCamera then
	TrackConn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateFitScale))
end

-- Gentle breathing border glow
task.spawn(function()
	while PanelAlive and Main.Parent do
		if not NoLagMode then
			Tween(MainStroke, 2.0, {Transparency = 0.08}, Enum.EasingStyle.Sine)
			task.wait(2.0)
			Tween(MainStroke, 2.0, {Transparency = 0.42}, Enum.EasingStyle.Sine)
			task.wait(2.0)
		else
			MainStroke.Transparency = 0.35
			task.wait(0.8)
		end
	end
end)

--========================================================
-- CLEAN DRAGGING (single connection, no leaks)
--========================================================
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil

local TopBar = Create("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, -SIDEBAR_W, 0, TOPBAR_H),
	Position = UDim2.new(0, SIDEBAR_W, 0, 0),
	BackgroundColor3 = Colors.BG_Sidebar,
	BackgroundTransparency = 0.45,
	ClipsDescendants = true,
	Active = true,
	ZIndex = 10
}, Main)

-- Animated GIF background container for the TopBar (shared frames with Hero)
local topBarGifContainer = Create("Frame", {
	Name = "TopBarGifContainer",
	Size = UDim2.fromScale(1, 1),
	Position = UDim2.fromScale(0, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 10
}, TopBar)

-- Dark violet tint over the TopBar GIF so titles & buttons stay crisp
local topBarGifOverlay = Create("Frame", {
	Name = "TopBarGifOverlay",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Colors.BG_Main,
	BackgroundTransparency = 0.48,
	BorderSizePixel = 0,
	ZIndex = 10
}, TopBar)
Create("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.18),
		NumberSequenceKeypoint.new(0.55, 0.55),
		NumberSequenceKeypoint.new(1, 0.30),
	}),
	Rotation = 0
}, topBarGifOverlay)

TrackConn(TopBar.InputBegan:Connect(function(input)
	if not FloatingMode then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
		local endConn
		endConn = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				if endConn then endConn:Disconnect() end
			end
		end)
	end
end))
TrackConn(TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end))
TrackConn(UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging and FloatingMode then
		local delta = input.Position - dragStart
		Main.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end))

-- Top Bar divider line
Create("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = Colors.Accent,
	BackgroundTransparency = 0.85,
	BorderSizePixel = 0,
	ZIndex = 11
}, TopBar)

-- Left: Brand + Member greeting
Create("TextLabel", {
	Size = UDim2.new(0, 260, 0, 18),
	Position = UDim2.new(0, 14, 0, 7),
	BackgroundTransparency = 1,
	Text = "Rinkaze X AIZEN Panel",
	Font = Enum.Font.GothamBlack,
	TextSize = 13,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 11
}, TopBar)

Create("TextLabel", {
	Size = UDim2.new(0, 260, 0, 14),
	Position = UDim2.new(0, 14, 0, 24),
	BackgroundTransparency = 1,
	Text = "RINZEN Society  •  " .. LocalPlayer.Name,
	Font = Enum.Font.Gotham,
	TextSize = 9.5,
	TextColor3 = Colors.TextDim,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 11
}, TopBar)

-- Right: Only working window controls (Minimize + Close)
local function MakeTopBtn(text, xFromRight, hoverColor, onClick)
	local b = Create("TextButton", {
		Size = UDim2.new(0, 26, 0, 26),
		Position = UDim2.new(1, xFromRight, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Colors.BG_Card,
		BackgroundTransparency = 0.15,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Colors.TextWhite,
		AutoButtonColor = false,
		ZIndex = 12
	}, TopBar)
	AddCorner(b, 8)
	AddGlowStroke(b, 1, 0.65, false)
	AddHover(b, Colors.BG_Card, hoverColor or Colors.Purple, 1.08)
	if onClick then b.MouseButton1Click:Connect(onClick) end
	return b
end

local minimized = false
local PageContainer -- forward declared

local function DestroyPanel()
	if not PanelAlive then return end
	PanelAlive = false
	for _, c in ipairs(uiConns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(uiConns)
	Tween(FitScale, 0.16, {Scale = 0.72})
	task.wait(0.16)
	if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
end

MakeTopBtn("✕", -10, Colors.Danger, DestroyPanel)
local minBtn = MakeTopBtn("—", -42, Colors.Purple, function()
	minimized = not minimized
	if PageContainer then PageContainer.Visible = not minimized end
	Tween(Main, 0.25, {Size = minimized and UDim2.new(0, MINI_W, 0, MINI_H) or UDim2.new(0, BASE_W, 0, BASE_H)})
end)

-- Active page pill indicator in TopBar
local PageBadge = Create("Frame", {
	Size = UDim2.new(0, 92, 0, 22),
	Position = UDim2.new(1, -78, 0.5, 0),
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = Colors.BG_Inner,
	BackgroundTransparency = 0.2,
	ZIndex = 11
}, TopBar)
AddCorner(PageBadge, 11)
AddGlowStroke(PageBadge, 0.9, 0.6, false)
local PageBadgeLabel = Create("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "HOME",
	Font = Enum.Font.GothamBold,
	TextSize = 9,
	TextColor3 = Colors.AccentSoft,
	ZIndex = 12
}, PageBadge)

--========================================================
-- LEFT SIDEBAR (Only working tabs)
--========================================================
local Sidebar = Create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, SIDEBAR_W, 1, 0),
	BackgroundColor3 = Colors.BG_Sidebar,
	BackgroundTransparency = 0.2,
	ZIndex = 10
}, Main)

Create("Frame", {
	Size = UDim2.new(0, 1, 1, 0),
	Position = UDim2.new(1, -1, 0, 0),
	BackgroundColor3 = Colors.Accent,
	BackgroundTransparency = 0.85,
	BorderSizePixel = 0,
	ZIndex = 11
}, Sidebar)

-- Brand Emblem ("R")
local BrandBtn = Create("TextButton", {
	Size = UDim2.new(0, 34, 0, 34),
	Position = UDim2.new(0.5, 0, 0, 10),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Colors.BG_Inner,
	Text = "R",
	Font = Enum.Font.GothamBlack,
	TextSize = 16,
	TextColor3 = Colors.TextWhite,
	AutoButtonColor = false,
	ZIndex = 12
}, Sidebar)
AddCorner(BrandBtn, 10)
AddGlowStroke(BrandBtn, 1.3, 0.2, true)
AddHover(BrandBtn, Colors.BG_Inner, Colors.Purple, 1.08)

--========================================================
-- PAGE CONTAINER
--========================================================
PageContainer = Create("Frame", {
	Name = "PageContainer",
	Size = UDim2.new(1, -SIDEBAR_W, 1, -TOPBAR_H),
	Position = UDim2.new(0, SIDEBAR_W, 0, TOPBAR_H),
	BackgroundTransparency = 1,
	ZIndex = 2
}, Main)

local Pages = {}
local NavButtons = {}
local currentPage = "home"

local function MakePage(name)
	local p = Create("Frame", {
		Name = name .. "Page",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 3
	}, PageContainer)
	AddPadding(p, 12, 14, 12, 14)
	Pages[name] = p
	return p
end

local HomePage     = MakePage("home")
local CommandsPage = MakePage("commands")
local SelfPage     = MakePage("self")
local SettingsPage = MakePage("settings")
local OwnerPage    = MakePage("owner")

local function ShowPage(name)
	if minimized then
		minimized = false
		PageContainer.Visible = true
		Tween(Main, 0.25, {Size = UDim2.new(0, BASE_W, 0, BASE_H)})
	end
	currentPage = name
	for pName, frame in pairs(Pages) do
		frame.Visible = (pName == name)
	end
	for nName, info in pairs(NavButtons) do
		local active = (nName == name)
		info.Indicator.Visible = active
		if NoLagMode then
			info.Btn.BackgroundColor3 = active and Colors.Purple or Colors.BG_Card
			info.Btn.BackgroundTransparency = active and 0 or 0.7
			info.Btn.TextColor3 = active and Colors.TextWhite or Colors.TextMuted
		else
			Tween(info.Btn, 0.16, {
				BackgroundColor3 = active and Colors.Purple or Colors.BG_Card,
				BackgroundTransparency = active and 0 or 0.7,
				TextColor3 = active and Colors.TextWhite or Colors.TextMuted
			})
		end
	end
	PageBadgeLabel.Text = string.upper(name)
end

local navDefs = {
	{Id = "home",     Icon = "⌂", Label = "Home",     Y = 62},
	{Id = "commands", Icon = "⌘", Label = "Commands", Y = 108},
	{Id = "self",     Icon = "⚡", Label = "Player",   Y = 154},
	{Id = "settings", Icon = "⚙", Label = "Settings", Y = 200},
	{Id = "owner",    Icon = "👑", Label = "Owner",    Y = -44, FromBottom = true},
}

local navPills = {}
for _, def in ipairs(navDefs) do
	local posY = def.FromBottom and UDim2.new(0.5, 0, 1, def.Y) or UDim2.new(0.5, 0, 0, def.Y)
	local holder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		Position = posY,
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		ZIndex = 12
	}, Sidebar)

	local indicator = Create("Frame", {
		Size = UDim2.new(0, 3, 0, 18),
		Position = UDim2.new(0, 2, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Colors.Accent,
		Visible = false,
		ZIndex = 13
	}, holder)
	AddCorner(indicator, 2)

	local btn = Create("TextButton", {
		Size = UDim2.new(0, 34, 0, 34),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Colors.BG_Card,
		BackgroundTransparency = 0.7,
		Text = def.Icon,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Colors.TextMuted,
		AutoButtonColor = false,
		ZIndex = 13
	}, holder)
	AddCorner(btn, 10)
	AddHover(btn, nil, nil, 1.08)
	btn.MouseButton1Click:Connect(function()
		ShowPage(def.Id)
	end)

	NavButtons[def.Id] = {Btn = btn, Indicator = indicator}
	table.insert(navPills, btn)
end

BrandBtn.MouseButton1Click:Connect(function()
	ShowPage("home")
	SendWelcomeMessage()
end)

-- Shared UI builders
local function MakeHeader(parent, title, subtitle)
	Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = title,
		Font = Enum.Font.GothamBlack,
		TextSize = 15,
		TextColor3 = Colors.TextWhite,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4
	}, parent)
	Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 0, 21),
		BackgroundTransparency = 1,
		Text = subtitle,
		Font = Enum.Font.Gotham,
		TextSize = 9.5,
		TextColor3 = Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4
	}, parent)
end

local function MakeButton(parent, text, pos, size, bg, onClick)
	local baseBg = bg or Colors.BG_Card
	local b = Create("TextButton", {
		Position = pos,
		Size = size,
		BackgroundColor3 = baseBg,
		Text = text,
		Font = Enum.Font.GothamSemibold,
		TextSize = 10,
		TextColor3 = Colors.TextWhite,
		TextWrapped = true,
		AutoButtonColor = false,
		ZIndex = 5
	}, parent)
	AddCorner(b, 9)
	AddGlowStroke(b, 0.9, 0.62, false)
	AddHover(b, baseBg, Colors.Purple, 1.03)
	if onClick then b.MouseButton1Click:Connect(onClick) end
	return b
end

--========================================================
-- 1. HOME PAGE (Hero GIF + Live Stats + Quick Actions)
--========================================================
local Hero = Create("Frame", {
	Name = "RinkazeHero",
	Size = UDim2.new(1, 0, 0, 152),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 3
}, HomePage)
AddCorner(Hero, 14)
AddGlowStroke(Hero, 1.3, 0.25, true)

-- Animated GIF container (right side, exact edge-to-edge crop)
local frameContainer = Create("Frame", {
	Name = "HeroFrameContainer",
	Size = UDim2.new(0.52, 0, 1, 0),
	Position = UDim2.new(0.48, 0, 0, 0),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 3
}, Hero)
AddCorner(frameContainer, 14)

-- Soft left-to-right fade over the GIF so text reads clearly
local HeroOverlay = Create("Frame", {
	Size = UDim2.new(0.62, 0, 1, 0),
	Position = UDim2.new(0, 0, 0, 0),
	BackgroundColor3 = Colors.BG_CardDark,
	BorderSizePixel = 0,
	ZIndex = 4
}, Hero)
Create("UIGradient", {
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.75, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	}),
	Rotation = 0
}, HeroOverlay)

local statusLabel = Create("TextLabel", {
	Size = UDim2.new(0.46, -12, 0, 16),
	Position = UDim2.new(0.54, 0, 1, -22),
	BackgroundTransparency = 1,
	TextColor3 = Colors.TextMuted,
	TextStrokeTransparency = 0.4,
	Font = Enum.Font.GothamMedium,
	TextSize = 9,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "Loading visual frames...",
	ZIndex = 6
}, Hero)

local MemberBadge = Create("Frame", {
	Size = UDim2.new(0, 114, 0, 20),
	Position = UDim2.new(0, 16, 0, 16),
	BackgroundColor3 = Colors.Purple,
	ZIndex = 6
}, Hero)
AddCorner(MemberBadge, 10)
AddGradient(MemberBadge, Colors.Purple, Colors.Accent, 0)
Create("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "★ RINZEN SOCIETY",
	Font = Enum.Font.GothamBold,
	TextSize = 8.5,
	TextColor3 = Colors.TextWhite,
	ZIndex = 7
}, MemberBadge)

Create("TextLabel", {
	Size = UDim2.new(0, 290, 0, 28),
	Position = UDim2.new(0, 16, 0, 44),
	BackgroundTransparency = 1,
	Text = "Rinkaze X AIZEN",
	Font = Enum.Font.GothamBlack,
	TextSize = 22,
	TextColor3 = Colors.TextWhite,
	TextStrokeColor3 = Color3.fromRGB(10, 6, 18),
	TextStrokeTransparency = 0.35,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 6
}, Hero)

Create("TextLabel", {
	Size = UDim2.new(0, 260, 0, 32),
	Position = UDim2.new(0, 16, 0, 74),
	BackgroundTransparency = 1,
	Text = "Streamlined control panel built for speed, stability, and clean execution.",
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextColor3 = Colors.TextMuted,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 6
}, Hero)

MakeButton(Hero, "⌘  Open Commands", UDim2.new(0, 16, 1, -38), UDim2.new(0, 124, 0, 26), Colors.Purple, function()
	ShowPage("commands")
end).ZIndex = 6

MakeButton(Hero, "⚡ Player Tools", UDim2.new(0, 148, 1, -38), UDim2.new(0, 108, 0, 26), Colors.BG_Inner, function()
	ShowPage("self")
end).ZIndex = 6

-- Real Live Stats Grid (replaces fake 12,340h numbers)
local StatsRow = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 72),
	Position = UDim2.new(0, 0, 0, 164),
	BackgroundTransparency = 1,
	ZIndex = 3
}, HomePage)

local function MakeStatCard(idx, label, initVal)
	local card = Create("Frame", {
		Size = UDim2.new(0.25, -7, 1, 0),
		Position = UDim2.new((idx - 1) * 0.25, (idx - 1) * 2.3, 0, 0),
		BackgroundColor3 = Colors.BG_Card,
		BackgroundTransparency = 0.15,
		ZIndex = 4
	}, StatsRow)
	AddCorner(card, 12)
	AddGlowStroke(card, 1, 0.55, false)

	Create("TextLabel", {
		Size = UDim2.new(1, -16, 0, 14),
		Position = UDim2.new(0, 10, 0, 12),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 8.5,
		TextColor3 = Colors.TextDim,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5
	}, card)

	local val = Create("TextLabel", {
		Size = UDim2.new(1, -16, 0, 26),
		Position = UDim2.new(0, 10, 0, 28),
		BackgroundTransparency = 1,
		Text = initVal,
		Font = Enum.Font.GothamBlack,
		TextSize = 15,
		TextColor3 = Colors.TextWhite,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5
	}, card)

	return val
end

local statFps     = MakeStatCard(1, "LIVE FPS", "--")
local statPing    = MakeStatCard(2, "PING", "-- ms")
local statPlayers = MakeStatCard(3, "SERVER PLAYERS", tostring(#Players:GetPlayers()))
local statUptime  = MakeStatCard(4, "SESSION TIME", "00:00")

-- Server & Quick Action Card (real working actions)
local ServerCard = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 88),
	Position = UDim2.new(0, 0, 0, 248),
	BackgroundColor3 = Colors.BG_Card,
	BackgroundTransparency = 0.15,
	ZIndex = 3
}, HomePage)
AddCorner(ServerCard, 12)
AddGlowStroke(ServerCard, 1, 0.5, false)

Create("TextLabel", {
	Size = UDim2.new(1, -24, 0, 18),
	Position = UDim2.new(0, 14, 0, 10),
	BackgroundTransparency = 1,
	Text = "Quick Utilities",
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4
}, ServerCard)

Create("TextLabel", {
	Size = UDim2.new(1, -24, 0, 14),
	Position = UDim2.new(0, 14, 0, 28),
	BackgroundTransparency = 1,
	Text = "Place ID: " .. tostring(game.PlaceId) .. "  •  Status: Connected",
	Font = Enum.Font.Gotham,
	TextSize = 9.5,
	TextColor3 = Colors.TextDim,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4
}, ServerCard)

local executeCommand -- forward declared
MakeButton(ServerCard, "↻ Rejoin Server", UDim2.new(0, 14, 0, 48), UDim2.new(0.25, -14, 0, 28), Colors.BG_Inner, function()
	executeCommand(";rejoin")
end)
MakeButton(ServerCard, "🌐 Small Server", UDim2.new(0.25, 4, 0, 48), UDim2.new(0.25, -14, 0, 28), Colors.BG_Inner, function()
	executeCommand(";smallserver")
end)
MakeButton(ServerCard, "📋 Copy Job ID", UDim2.new(0.50, 4, 0, 48), UDim2.new(0.25, -14, 0, 28), Colors.BG_Inner, function()
	if setclipboard then
		setclipboard(tostring(game.JobId))
		ShowToast("COPIED", "Server Job ID copied to clipboard.", Colors.Success, 3)
	else
		ShowToast("UNAVAILABLE", "Clipboard API not supported on this executor.", Colors.Warning, 3)
	end
end)
MakeButton(ServerCard, "✦ Welcome Toast", UDim2.new(0.75, 4, 0, 48), UDim2.new(0.25, -18, 0, 28), Colors.Purple, function()
	SendWelcomeMessage()
end)

-- Live Stats Updater
local startTime = os.clock()
local fpsFrames, fpsAccum = 0, 0
TrackConn(RunService.RenderStepped:Connect(function(dt)
	if not PanelAlive then return end
	fpsFrames += 1
	fpsAccum += dt
	if fpsAccum >= 0.5 then
		local fpsVal = math.floor((fpsFrames / fpsAccum) + 0.5)
		statFps.Text = tostring(fpsVal)
		fpsFrames = 0
		fpsAccum = 0
	end
end))

task.spawn(function()
	while PanelAlive and ScreenGui.Parent do
		local elapsed = math.floor(os.clock() - startTime)
		local mins = math.floor(elapsed / 60)
		local secs = elapsed % 60
		statUptime.Text = string.format("%02d:%02d", mins, secs)
		statPlayers.Text = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)

		local okPing, ping = pcall(function()
			return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
		end)
		statPing.Text = (okPing and ping) and (tostring(ping) .. " ms") or "-- ms"
		task.wait(1)
	end
end)

--========================================================
-- SHARED ANIMATED GIF LOADER (TopBar Background + Hero)
--========================================================
local totalFrames = 47
local fps = 30 -- Set to 60 if your device stays smooth
local folderName = "nox_frames"
local prefix = "1000365741_"
local ext = "png"
local repoOwner = "aizeninc00-art"
local repoName = "GIF-FRAMES"
local rawBaseUrl = "https://raw.githubusercontent.com/" .. repoOwner .. "/" .. repoName .. "/main/"
local apiUrl = "https://api.github.com/repos/" .. repoOwner .. "/" .. repoName .. "/contents"

if makefolder and isfolder and not isfolder(folderName) then
	pcall(makefolder, folderName)
end

local function hasValidFile(path)
	if not isfile or not isfile(path) then return false end
	local ok, data = pcall(readfile, path)
	return ok and type(data) == "string" and #data > 100
end

local function downloadFile(url, localPath)
	if hasValidFile(localPath) then return true end
	for _ = 1, 3 do
		local ok, data = pcall(function() return game:HttpGet(url) end)
		if ok and type(data) == "string" and #data > 100 and writefile then
			pcall(writefile, localPath, data)
			return true
		end
		task.wait(0.12)
	end
	return false
end

local function fetchFrameListFromApi()
	local ok, body = pcall(function() return game:HttpGet(apiUrl) end)
	if not ok or type(body) ~= "string" then return nil end
	local decodedOk, items = pcall(function() return HttpService:JSONDecode(body) end)
	if not decodedOk or type(items) ~= "table" then return nil end

	local list = {}
	for _, item in ipairs(items) do
		if type(item) == "table" and item.type == "file" and type(item.name) == "string" then
			local lower = item.name:lower()
			if lower:match("%.png$") or lower:match("%.jpg$") or lower:match("%.jpeg$") or lower:match("%.webp$") then
				if type(item.download_url) == "string" then
					table.insert(list, {name = item.name, url = item.download_url})
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.name < b.name end)
	return #list > 0 and list or nil
end

local function buildFrameEntries()
	-- Try cached/known naming pattern first for instant startup
	local cached = {}
	for i = 1, totalFrames do
		local fname = prefix .. string.format("%03d", i) .. "." .. ext
		local lpath = folderName .. "/" .. fname
		if hasValidFile(lpath) then
			table.insert(cached, {name = fname, url = rawBaseUrl .. fname, path = lpath})
		end
	end
	if #cached >= 10 then return cached end

	-- Fallback: discover exact frames live from GitHub API
	local apiList = fetchFrameListFromApi()
	if apiList then
		for _, entry in ipairs(apiList) do
			entry.path = folderName .. "/" .. entry.name
		end
		return apiList
	end

	-- Final fallback: hardcoded 1..47 sequence
	local fallback = {}
	for i = 1, totalFrames do
		local fname = prefix .. string.format("%03d", i) .. "." .. ext
		table.insert(fallback, {name = fname, url = rawBaseUrl .. fname, path = folderName .. "/" .. fname})
	end
	return fallback
end

local topBarFrameLabels = {}
local heroFrameLabels = {}

task.spawn(function()
	local entries = buildFrameEntries()
	for idx, entry in ipairs(entries) do
		if not PanelAlive then return end
		if not hasValidFile(entry.path) then
			statusLabel.Text = "Loading GIF " .. idx .. "/" .. #entries
			downloadFile(entry.url, entry.path)
		end
	end
	if not PanelAlive then return end

	statusLabel.Text = "Preloading..."
	local assets = {}
	for _, entry in ipairs(entries) do
		if hasValidFile(entry.path) and getcustomasset then
			local ok, asset = pcall(getcustomasset, entry.path)
			if ok and asset then table.insert(assets, asset) end
		end
	end

	if #assets == 0 then
		statusLabel.Text = "GIF offline"
		return
	end

	pcall(function() ContentProvider:PreloadAsync(assets) end)
	if not PanelAlive then return end

	for idx, assetId in ipairs(assets) do
		-- Hero frame
		local hImg = Create("ImageLabel", {
			Name = "Frame_" .. idx,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Crop,
			Image = assetId,
			Visible = (idx == 1),
			ZIndex = 3
		}, frameContainer)
		AddCorner(hImg, 14)
		table.insert(heroFrameLabels, hImg)

		-- TopBar background frame (reuses exact same preloaded asset)
		local tImg = Create("ImageLabel", {
			Name = "TopFrame_" .. idx,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = 0.15,
			ScaleType = Enum.ScaleType.Crop,
			Image = assetId,
			Visible = (idx == 1),
			ZIndex = 10
		}, topBarGifContainer)
		table.insert(topBarFrameLabels, tImg)
	end

	statusLabel.Visible = false
	frameContainer.Visible = true
	topBarGifContainer.Visible = TopBarGifEnabled

	local frameInterval = 1 / fps
	local accumulator = 0
	local currentIndex = 1

	TrackConn(RunService.RenderStepped:Connect(function(dt)
		if not PanelAlive or #heroFrameLabels == 0 or NoLagMode then
			return
		end
		accumulator += dt
		if accumulator >= frameInterval then
			accumulator = accumulator % frameInterval
			local prevIdx = currentIndex
			currentIndex = (currentIndex % #heroFrameLabels) + 1

			if frameContainer.Parent then
				heroFrameLabels[currentIndex].Visible = true
				if prevIdx ~= currentIndex then heroFrameLabels[prevIdx].Visible = false end
			end
			if TopBarGifEnabled and topBarGifContainer.Parent then
				topBarFrameLabels[currentIndex].Visible = true
				if prevIdx ~= currentIndex then topBarFrameLabels[prevIdx].Visible = false end
			end
		end
	end))
end)

--========================================================
-- 2. COMMANDS PAGE (Scrollable Console + Live Input)
--========================================================
MakeHeader(CommandsPage, "Command Center", "Type a command and press Enter, or tap any quick action below.")

local OutputFrame = Create("ScrollingFrame", {
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 0, 152),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = Colors.Accent,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ZIndex = 4
}, CommandsPage)
AddCorner(OutputFrame, 10)
AddGlowStroke(OutputFrame, 1, 0.55, false)
AddPadding(OutputFrame, 8, 10, 8, 10)

local OutputLayout = Create("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 3)
}, OutputFrame)

local logCount = 0
local function say(message, color)
	logCount += 1
	local stamp = os.date("%H:%M:%S")
	Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = string.format("[%s] %s", stamp, tostring(message)),
		Font = Enum.Font.Code,
		TextSize = 10,
		TextColor3 = color or Colors.TextWhite,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = logCount,
		ZIndex = 5
	}, OutputFrame)

	-- Cap log at 60 lines to stay fast
	if #OutputFrame:GetChildren() > 64 then
		for _, ch in ipairs(OutputFrame:GetChildren()) do
			if ch:IsA("TextLabel") then ch:Destroy(); break end
		end
	end
	task.defer(function()
		OutputFrame.CanvasPosition = Vector2.new(0, OutputFrame.AbsoluteCanvasSize.Y)
	end)
end

local commandBox = Create("TextBox", {
	Name = "CommandInput",
	Position = UDim2.new(0, 0, 0, 206),
	Size = UDim2.new(1, -86, 0, 32),
	BackgroundColor3 = Colors.BG_Input,
	Text = "",
	PlaceholderText = "Type ;help or any command...",
	PlaceholderColor3 = Colors.TextDim,
	TextColor3 = Colors.TextWhite,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	ZIndex = 5
}, CommandsPage)
AddCorner(commandBox, 9)
AddGlowStroke(commandBox, 1, 0.45, false)
AddPadding(commandBox, 0, 10, 0, 10)

MakeButton(CommandsPage, "Run", UDim2.new(1, -78, 0, 206), UDim2.new(0, 78, 0, 32), Colors.Purple, function()
	local text = commandBox.Text
	if text == "" then return end
	commandBox.Text = ""
	executeCommand(text)
end)

commandBox.FocusLost:Connect(function(enterPressed)
	local text = commandBox.Text
	if not enterPressed or text == "" then return end
	commandBox.Text = ""
	executeCommand(text)
end)

local quickCmds = {
	{";help",         "Help",         true},
	{";fly",          "Fly",          true},
	{";unfly",        "Stop Fly",     true},
	{";noclip",       "Noclip",       true},
	{";clip",         "Clip",         true},
	{";infjump",      "Inf Jump",     true},
	{";esp",          "ESP On",       true},
	{";unesp",        "ESP Off",      true},
	{";fullbright",   "Fullbright",   true},
	{";unfullbright", "Reset Light",  true},
}

local quickGrid = Create("Frame", {
	Position = UDim2.new(0, 0, 0, 248),
	Size = UDim2.new(1, 0, 0, 76),
	BackgroundTransparency = 1,
	ZIndex = 4
}, CommandsPage)

for i, item in ipairs(quickCmds) do
	local col = (i - 1) % 5
	local row = math.floor((i - 1) / 5)
	MakeButton(
		quickGrid,
		item[2],
		UDim2.new(col * 0.2, 2, 0, row * 38),
		UDim2.new(0.2, -5, 0, 32),
		Colors.BG_Card,
		function()
			if item[3] then
				executeCommand(item[1])
			else
				commandBox.Text = item[1]
				commandBox:CaptureFocus()
			end
		end
	)
end

--========================================================
-- 3. PLAYER / SELF TOOLS PAGE (100% Working Controls)
--========================================================
MakeHeader(SelfPage, "Player Tools", "Direct toggles and instant actions for your own character.")

local selfGrid = Create("Frame", {
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 0, 178),
	BackgroundTransparency = 1,
	ZIndex = 4
}, SelfPage)

local selfButtons = {
	{"Fly ON",       ";fly"},
	{"Fly OFF",      ";unfly"},
	{"Noclip ON",    ";noclip"},
	{"Clip (Reset)", ";clip"},
	{"Inf Jump ON",  ";infjump"},
	{"Inf Jump OFF", ";uninfjump"},
	{"ESP ON",       ";esp"},
	{"ESP OFF",      ";unesp"},
	{"Fullbright",   ";fullbright"},
	{"Normal Light", ";unfullbright"},
	{"Spin ON",      ";spin 10"},
	{"Spin OFF",     ";unspin"},
	{"Sit",          ";sit"},
	{"Reset Char",   ";reset"},
	{"Stop Orbit",   ";unorbit"},
	{"Stop Choco",   ";unchocobang"},
}

for i, def in ipairs(selfButtons) do
	local col = (i - 1) % 4
	local row = math.floor((i - 1) / 4)
	MakeButton(
		selfGrid,
		def[1],
		UDim2.new(col * 0.25, 2, 0, row * 44),
		UDim2.new(0.25, -6, 0, 36),
		Colors.BG_Card,
		function() executeCommand(def[2]) end
	)
end

-- Speed / Jump / Target inputs
local InputCard = Create("Frame", {
	Position = UDim2.new(0, 0, 0, 232),
	Size = UDim2.new(1, 0, 0, 96),
	BackgroundColor3 = Colors.BG_Card,
	BackgroundTransparency = 0.15,
	ZIndex = 4
}, SelfPage)
AddCorner(InputCard, 12)
AddGlowStroke(InputCard, 1, 0.55, false)

local function MakeParamRow(y, label, placeholder, btnText, onApply)
	Create("TextLabel", {
		Position = UDim2.new(0, 12, 0, y),
		Size = UDim2.new(0, 90, 0, 24),
		BackgroundTransparency = 1,
		Text = label,
		Font = Enum.Font.GothamSemibold,
		TextSize = 10,
		TextColor3 = Colors.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5
	}, InputCard)

	local box = Create("TextBox", {
		Position = UDim2.new(0, 108, 0, y),
		Size = UDim2.new(1, -206, 0, 24),
		BackgroundColor3 = Colors.BG_Input,
		Text = "",
		PlaceholderText = placeholder,
		PlaceholderColor3 = Colors.TextDim,
		TextColor3 = Colors.TextWhite,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 5
	}, InputCard)
	AddCorner(box, 7)
	AddPadding(box, 0, 8, 0, 8)

	MakeButton(InputCard, btnText, UDim2.new(1, -90, 0, y), UDim2.new(0, 78, 0, 24), Colors.Purple, function()
		onApply(box.Text)
	end)
end

MakeParamRow(10, "Walk / Fly", "Speed number (e.g. 50)", "Set Speed", function(v)
	local n = tonumber(v) or 50
	executeCommand(";speed " .. tostring(n))
	executeCommand(";flyspeed " .. tostring(n))
end)
MakeParamRow(38, "Jump Power", "Jump value (e.g. 80)", "Set Jump", function(v)
	local n = tonumber(v) or 50
	executeCommand(";jump " .. tostring(n))
end)
MakeParamRow(66, "Go to Player", "Username", "Teleport", function(v)
	if v ~= "" then executeCommand(";goto " .. v) end
end)

--========================================================
-- 4. SETTINGS PAGE
--========================================================
MakeHeader(SettingsPage, "Interface Settings", "Customize scale, performance, and dragging. Applies instantly.")

local settingsStatus = Create("TextLabel", {
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 0, 22),
	BackgroundTransparency = 1,
	Text = "",
	TextColor3 = Colors.AccentSoft,
	Font = Enum.Font.GothamSemibold,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4
}, SettingsPage)

local function refreshSettingsText()
	settingsStatus.Text = string.format(
		"Window: %d%%   •   Sidebar Icons: %d%%   •   No-Lag: %s   •   Dragging: %s",
		math.floor(UserWindowScale * 100 + 0.5),
		math.floor(PillScale * 100 + 0.5),
		NoLagMode and "ON" or "OFF",
		FloatingMode and "ON" or "OFF"
	)
end

local function applyPillScale()
	for _, button in ipairs(navPills) do
		local scale = button:FindFirstChild("PillSettingScale")
		if not scale then
			scale = Create("UIScale", {Name = "PillSettingScale"}, button)
		end
		scale.Scale = PillScale
	end
end

local sCard = Create("Frame", {
	Position = UDim2.new(0, 0, 0, 74),
	Size = UDim2.new(1, 0, 0, 248),
	BackgroundColor3 = Colors.BG_Card,
	BackgroundTransparency = 0.15,
	ZIndex = 4
}, SettingsPage)
AddCorner(sCard, 12)
AddGlowStroke(sCard, 1, 0.55, false)

MakeButton(sCard, "Window Scale −", UDim2.new(0, 14, 0, 16), UDim2.new(0.5, -20, 0, 36), Colors.BG_Inner, function()
	UserWindowScale = math.clamp(UserWindowScale - 0.05, 0.65, 1.15)
	UpdateFitScale(); refreshSettingsText()
end)
MakeButton(sCard, "Window Scale +", UDim2.new(0.5, 6, 0, 16), UDim2.new(0.5, -20, 0, 36), Colors.BG_Inner, function()
	UserWindowScale = math.clamp(UserWindowScale + 0.05, 0.65, 1.15)
	UpdateFitScale(); refreshSettingsText()
end)

MakeButton(sCard, "Sidebar Icons −", UDim2.new(0, 14, 0, 62), UDim2.new(0.5, -20, 0, 36), Colors.BG_Inner, function()
	PillScale = math.clamp(PillScale - 0.1, 0.7, 1.25)
	applyPillScale(); refreshSettingsText()
end)
MakeButton(sCard, "Sidebar Icons +", UDim2.new(0.5, 6, 0, 62), UDim2.new(0.5, -20, 0, 36), Colors.BG_Inner, function()
	PillScale = math.clamp(PillScale + 0.1, 0.7, 1.25)
	applyPillScale(); refreshSettingsText()
end)

MakeButton(sCard, "Toggle No-Lag Mode", UDim2.new(0, 14, 0, 108), UDim2.new(0.5, -20, 0, 36), Colors.Purple, function()
	NoLagMode = not NoLagMode
	if NoLagMode then
		if frameContainer then
			for _, obj in ipairs(frameContainer:GetChildren()) do
				if obj:IsA("ImageLabel") then obj.Visible = (obj.Name == "Frame_1") end
			end
		end
		MainStroke.Transparency = 0.35
	end
	refreshSettingsText()
	ShowToast("PERFORMANCE", NoLagMode and "No-Lag mode enabled." or "Animations restored.", Colors.Accent, 2.5)
end)

MakeButton(sCard, "Toggle Window Drag", UDim2.new(0.5, 6, 0, 108), UDim2.new(0.5, -20, 0, 36), Colors.BG_Inner, function()
	FloatingMode = not FloatingMode
	dragging = false
	refreshSettingsText()
end)

MakeButton(sCard, "Toggle Top Bar GIF", UDim2.new(0, 14, 0, 154), UDim2.new(1, -28, 0, 34), Colors.BG_Inner, function()
	TopBarGifEnabled = not TopBarGifEnabled
	topBarGifContainer.Visible = TopBarGifEnabled and (#topBarFrameLabels > 0)
	ShowToast("BACKGROUND BAR", TopBarGifEnabled and "Top bar GIF enabled." or "Top bar GIF hidden.", Colors.Accent, 2.5)
end)

MakeButton(sCard, "Show RINZEN Welcome", UDim2.new(0, 14, 0, 198), UDim2.new(0.5, -20, 0, 36), Colors.BG_Inner, function()
	SendWelcomeMessage()
end)

MakeButton(sCard, "Close & Unload Panel", UDim2.new(0.5, 6, 0, 198), UDim2.new(0.5, -20, 0, 36), Colors.Danger, DestroyPanel)

refreshSettingsText()

--========================================================
-- COMMAND ENGINE & FIREBASE BACKEND
--========================================================
local http = request or http_request or (syn and syn.request)
local DB = "https://rinkaze-x-aizen-rechat-default-rtdb.firebaseio.com"
local KEY = "AIzaSyC1vABl47FB7KmUNYf_k34SBJwmSUILQEE"
local OWNERS = {["aizeninc00@gmail.com"] = true, ["falconxyash9@gmail.com"] = true}
local SAVE = "commands_auth_" .. me.UserId .. ".txt"
local ID = tostring(me.UserId)

local function call(method, url, body, form)
	assert(http, "HTTP request function is unavailable in this executor")
	local res = http({
		Url = url,
		Method = method,
		Headers = {["Content-Type"] = form and "application/x-www-form-urlencoded" or "application/json"},
		Body = body and (form and body or HttpService:JSONEncode(body)) or nil,
	})
	assert(res and res.StatusCode == 200, "HTTP " .. tostring(res and res.StatusCode or "ERR"))
	return HttpService:JSONDecode(res.Body)
end

local token, uid, refresh, expires, isOwner = nil, nil, nil, 0, false
if isfile and isfile(SAVE) then refresh = readfile(SAVE) end
if refresh == "" then refresh = nil end

local function auth()
	if token and os.time() < expires then return token end
	if refresh then
		local d = call("POST", "https://securetoken.googleapis.com/v1/token?key=" .. KEY,
			"grant_type=refresh_token&refresh_token=" .. refresh, true)
		token, uid, refresh = d.id_token, d.user_id, d.refresh_token
	else
		local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" .. KEY,
			{returnSecureToken = true})
		token, uid, refresh = d.idToken, d.localId, d.refreshToken
	end
	expires = os.time() + 3500
	if writefile then pcall(writefile, SAVE, refresh) end
	return token
end

local function db(method, path, body)
	local t = auth()
	return call(method, DB .. "/" .. path .. ".json?auth=" .. t, body)
end

local function register()
	local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" .. KEY, {idToken = auth()})
	local user = d and d.users and d.users[1]
	isOwner = user and OWNERS[user.email] == true or false
	db("PUT", "cmdUsers/" .. ID, {uid = uid, name = me.Name, owner = isOwner or nil})
end

local function userId(name)
	assert(name and name ~= "", "give a username")
	return tostring(Players:GetUserIdFromNameAsync((name:gsub("@", ""))))
end

local frozen = false
local function setFrozen(on)
	frozen = on
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = on end
end

local conns = {}
local function humanoid() return me.Character and me.Character:FindFirstChildOfClass("Humanoid") end
local function rootOf(p) return p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local function player(name)
	return assert(Players:GetPlayerByUserId(tonumber(userId(name))), "they aren't in this server")
end
local function stop(key)
	if conns[key] then conns[key]:Disconnect() conns[key] = nil end
end

-- ChocoBang command
local chocoActive, chocoTarget = false, nil
local chocoRender, chocoHeartbeat, chocoTrack = nil, nil, nil
local CHOCO_EMOTE_ID = "rbxassetid://105919095840646"

local function stopChocoBang(resetPos)
	chocoActive, chocoTarget = false, nil
	if chocoRender then chocoRender:Disconnect() chocoRender = nil end
	if chocoHeartbeat then chocoHeartbeat:Disconnect() chocoHeartbeat = nil end
	if chocoTrack then chocoTrack:Stop() chocoTrack = nil end

	local hum = humanoid()
	local root = rootOf(me)
	if hum then
		hum.Sit = false
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		if resetPos then root.CFrame = root.CFrame + Vector3.new(0, 3, 0) end
	end
end

local function updateChocoBang()
	if not chocoActive or not chocoTarget or not chocoTarget.Parent or not chocoTarget.Character then
		stopChocoBang(false)
		return false
	end
	local targetHead = chocoTarget.Character:FindFirstChild("Head")
	local char = me.Character
	local root = rootOf(me)
	local hum = humanoid()
	if not targetHead or not root or not hum then
		stopChocoBang(false)
		return false
	end

	hum.Sit = true
	if not chocoTrack then
		local anim = Instance.new("Animation")
		anim.AnimationId = CHOCO_EMOTE_ID
		chocoTrack = hum:LoadAnimation(anim)
		chocoTrack.Looped = true
	end
	if not chocoTrack.IsPlaying then chocoTrack:Play(0.02) end

	local predictedPos = targetHead.Position + targetHead.AssemblyLinearVelocity * 0.08
	local _, yRot, _ = targetHead.CFrame:ToOrientation()
	local targetCF = CFrame.new(predictedPos) * CFrame.Angles(0, yRot, 0) * CFrame.new(0, 1.8, 0)

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = targetCF
	if char then pcall(function() char:PivotTo(targetCF) end) end
	return true
end

local function startChocoBang(target)
	stopChocoBang(false)
	if not target or target == me or not target.Character or not target.Character:FindFirstChild("Head") then
		return false
	end
	chocoTarget, chocoActive = target, true
	updateChocoBang()
	chocoRender = RunService.RenderStepped:Connect(updateChocoBang)
	chocoHeartbeat = RunService.Heartbeat:Connect(updateChocoBang)
	return true
end

local flySpeed = 50
local function unfly()
	stop("fly")
	local root, hum = rootOf(me), humanoid()
	if root then root.Anchored = frozen end
	if hum then hum.PlatformStand = false end
end

local function fly()
	unfly()
	conns.fly = RunService.Heartbeat:Connect(function(dt)
		local root, hum, cam = rootOf(me), humanoid(), workspace.CurrentCamera
		if frozen or not (root and hum and cam) then return end
		root.Anchored, hum.PlatformStand = true, true
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.01 then return end
		local move = look * hum.MoveDirection:Dot(flat.Unit) + right * hum.MoveDirection:Dot(right)
		local pos = root.Position + move * flySpeed * dt
		root.CFrame = CFrame.lookAt(pos, pos + flat)
	end)
end

local function clearEsp()
	for _, p in ipairs(Players:GetPlayers()) do
		local h = p.Character and p.Character:FindFirstChild("CmdEsp")
		if h then h:Destroy() end
	end
end

local oldLight
local function selfCommand(c, arg)
	local hum = humanoid()
	if c == "speed" or c == "walkspeed" then
		assert(hum, "no character")
		hum.WalkSpeed = tonumber(arg) or 16
	elseif c == "jump" then
		assert(hum, "no character")
		hum.UseJumpPower = true
		hum.JumpPower = tonumber(arg) or 50
	elseif c == "fly" then
		flySpeed = tonumber(arg) or flySpeed
		fly()
	elseif c == "flyspeed" then
		flySpeed = tonumber(arg) or 50
	elseif c == "resetspeed" then
		if hum then hum.WalkSpeed = 16 end
		flySpeed = 50
	elseif c == "unfly" then
		unfly()
	elseif c == "spin" then
		stop("spin")
		local speed = tonumber(arg) or 10
		conns.spin = RunService.Heartbeat:Connect(function(dt)
			local root = rootOf(me)
			if root and not frozen then root.CFrame *= CFrame.Angles(0, speed * dt, 0) end
		end)
	elseif c == "unspin" then
		stop("spin")
	elseif c == "orbit" then
		local target, angle = player(arg), 0
		assert(target ~= me, "pick another player")
		stop("orbit")
		conns.orbit = RunService.Heartbeat:Connect(function(dt)
			local mine, theirs = rootOf(me), rootOf(target)
			if frozen or not (mine and theirs) then return end
			angle += dt * 2
			local pos = theirs.Position + Vector3.new(math.cos(angle) * 8, 0, math.sin(angle) * 8)
			mine.CFrame = CFrame.lookAt(pos, theirs.Position)
			mine.AssemblyLinearVelocity = Vector3.zero
		end)
	elseif c == "unorbit" then
		stop("orbit")
	elseif c == "smallserver" or c == "fewest" then
		local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
		local best
		for _, sv in ipairs(HttpService:JSONDecode(game:HttpGet(url)).data) do
			if sv.id ~= game.JobId and sv.playing and sv.playing < sv.maxPlayers and (not best or sv.playing < best.playing) then
				best = sv
			end
		end
		assert(best, "no other server found")
		TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, me)
	elseif c == "noclip" then
		stop("noclip")
		conns.noclip = RunService.Stepped:Connect(function()
			for _, v in ipairs(me.Character and me.Character:GetDescendants() or {}) do
				if v:IsA("BasePart") then v.CanCollide = false end
			end
		end)
	elseif c == "clip" then
		stop("noclip")
		local root = rootOf(me)
		if root then root.CanCollide = true end
	elseif c == "infjump" then
		stop("jump")
		conns.jump = UserInputService.JumpRequest:Connect(function()
			local h = humanoid()
			if h and not frozen then h:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	elseif c == "uninfjump" then
		stop("jump")
	elseif c == "goto" then
		assert(not frozen, "you are frozen")
		local target = assert(rootOf(player(arg)), "no character")
		if me.Character then me.Character:PivotTo(target.CFrame * CFrame.new(0, 0, 4)) end
	elseif c == "view" then
		local targetHum = player(arg).Character and player(arg).Character:FindFirstChildOfClass("Humanoid")
		assert(targetHum, "no target humanoid")
		workspace.CurrentCamera.CameraSubject = targetHum
	elseif c == "unview" then
		if hum then workspace.CurrentCamera.CameraSubject = hum end
	elseif c == "esp" then
		clearEsp()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= me and p.Character then
				local h = Instance.new("Highlight")
				h.Name = "CmdEsp"
				h.FillColor = Colors.Accent
				h.OutlineColor = Colors.TextWhite
				h.Parent = p.Character
			end
		end
	elseif c == "unesp" then
		clearEsp()
	elseif c == "sit" then
		assert(hum, "no character")
		hum.Sit = true
	elseif c == "reset" then
		assert(hum, "no character")
		hum.Health = 0
	elseif c == "fullbright" then
		oldLight = oldLight or {Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime}
		Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = Color3.new(1, 1, 1), 2, 14
	elseif c == "unfullbright" then
		if oldLight then
			Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = table.unpack(oldLight)
		end
	elseif c == "rejoin" then
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, me)
	else
		return false
	end
	return true
end

local HELP = "SELF: ;speed n ;jump n ;fly [n] ;unfly ;flyspeed n ;resetspeed ;noclip ;clip ;infjump ;uninfjump ;goto user ;view user ;unview ;esp ;unesp ;sit ;reset ;fullbright ;unfullbright ;rejoin ;spin [n] ;unspin ;orbit user ;unorbit ;smallserver ;chocobang user ;unchocobang  |  OWNER: ;login email pass ;ranks ;createrank name level ;perm rank cmd on/off ;assign user rank ;unassign user ;kill/freeze/unfreeze/kick/warn user [reason] ;timeout user mins [reason] ;ban user [reason] ;unban user"

local function run(text)
	local w = string.split(text, " ")
	local c = (w[1] or ""):lower():gsub("^;", "")
	local function rest(i) return table.concat(w, " ", i) end

	if c == "help" then
		say(HELP, Colors.AccentSoft)
	elseif c == "login" then
		local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. KEY,
			{email = w[2], password = rest(3), returnSecureToken = true})
		token, uid, refresh, expires = d.idToken, d.localId, d.refreshToken, os.time() + 3500
		if writefile then pcall(writefile, SAVE, refresh) end
		register()
		say(isOwner and "Logged in as owner." or "Not an owner account.", isOwner and Colors.Success or Colors.Warning)
	elseif c == "ranks" then
		local ranks = db("GET", "cmdRanks")
		if not ranks then return say("No ranks yet.", Colors.TextMuted) end
		for name, r in pairs(ranks) do
			local p = {}
			for k in pairs(r.perms or {}) do table.insert(p, k) end
			say(name .. " (" .. tostring(r.level) .. "): " .. table.concat(p, ", "), Colors.AccentSoft)
		end
	elseif c == "createrank" then
		assert(w[2], "give a rank name")
		db("PUT", "cmdRanks/" .. w[2]:lower() .. "/level", tonumber(w[3]) or 1)
		say("Rank saved.", Colors.Success)
	elseif c == "perm" then
		assert(w[2] and w[3], "usage: ;perm rank cmd on/off")
		local rank, cmd = w[2]:lower(), w[3]:lower()
		assert(db("GET", "cmdRanks/" .. rank), "no such rank")
		local list = cmd == "freeze" and {"freeze", "unfreeze"} or {cmd}
		for _, p in ipairs(list) do
			if w[4] == "off" then db("DELETE", "cmdRanks/" .. rank .. "/perms/" .. p)
			else db("PUT", "cmdRanks/" .. rank .. "/perms/" .. p, true) end
		end
		say("Permission updated.", Colors.Success)
	elseif c == "assign" then
		assert(w[2] and w[3], "usage: ;assign user rank")
		local rank = w[3]:lower()
		assert(db("GET", "cmdRanks/" .. rank), "no such rank")
		db("PUT", "cmdRoles/" .. userId(w[2]), rank)
		say("Rank assigned.", Colors.Success)
	elseif c == "unassign" then
		db("DELETE", "cmdRoles/" .. userId(w[2]))
		say("Rank removed.", Colors.Success)
	elseif c == "kill" or c == "freeze" or c == "unfreeze" or c == "kick" or c == "warn" then
		local id = userId(w[2])
		assert(db("GET", "cmdUsers/" .. id), "target isn't running the panel")
		db("POST", "cmdInbox/" .. id, {a = c, by = ID, reason = rest(3)})
		say("Sent " .. c .. " to " .. w[2], Colors.Success)
	elseif c == "ban" or c == "timeout" then
		local untilT, from = 0, 3
		if c == "timeout" then
			local mins = assert(tonumber(w[3]), "give minutes")
			untilT, from = (os.time() + mins * 60) * 1000, 4
		end
		db("PUT", "cmdBans/" .. userId(w[2]), {by = ID, ["until"] = untilT, reason = rest(from)})
		say("Applied " .. c, Colors.Success)
	elseif c == "unban" then
		db("DELETE", "cmdBans/" .. userId(w[2]))
		say("Unbanned " .. tostring(w[2]), Colors.Success)
	elseif c == "chocobang" then
		assert(startChocoBang(player(w[2])), "could not start ChocoBang; check username")
		say("ChocoBang started on " .. w[2], Colors.Success)
	elseif c == "unchocobang" then
		stopChocoBang(true)
		say("ChocoBang stopped.", Colors.Success)
	elseif selfCommand(c, w[2]) then
		say("Executed: ;" .. c, Colors.Success)
	else
		say("Unknown command. Try ;help", Colors.Warning)
	end
end

executeCommand = function(text)
	local ok, err = pcall(run, text)
	if not ok then
		say("Error: " .. tostring(err):sub(-140), Colors.Danger)
	end
end

--========================================================
-- 5. OWNER ACCESS PAGE
--========================================================
do
	local unlocked, busy = false, false
	MakeHeader(OwnerPage, "Owner Access", "Sign in with an authorized Firebase owner account.")

	local loginPage = Create("Frame", {
		Position = UDim2.new(0, 0, 0, 48),
		Size = UDim2.new(1, 0, 1, -48),
		BackgroundTransparency = 1,
		ZIndex = 4
	}, OwnerPage)

	local toolsPage = Create("Frame", {
		Position = UDim2.new(0, 0, 0, 48),
		Size = UDim2.new(1, 0, 1, -48),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 4
	}, OwnerPage)

	local function field(y, placeholder)
		local box = Create("TextBox", {
			Position = UDim2.new(0, 0, 0, y),
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = Colors.BG_Input,
			Text = "",
			PlaceholderText = placeholder,
			PlaceholderColor3 = Colors.TextDim,
			TextColor3 = Colors.TextWhite,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 5
		}, loginPage)
		AddCorner(box, 9)
		AddGlowStroke(box, 1, 0.55, false)
		AddPadding(box, 0, 12, 0, 12)
		return box
	end

	local emailBox = field(0, "Owner email")
	local passBox = field(46, "")
	passBox.TextTransparency = 1

	local mask = Create("TextLabel", {
		Position = UDim2.new(0, 12, 0, 46),
		Size = UDim2.new(1, -24, 0, 36),
		BackgroundTransparency = 1,
		Text = "Password",
		TextColor3 = Colors.TextDim,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6
	}, loginPage)
	passBox:GetPropertyChangedSignal("Text"):Connect(function()
		local n = #passBox.Text
		mask.Text = n == 0 and "Password" or string.rep("•", math.min(n, 40))
		mask.TextColor3 = n == 0 and Colors.TextDim or Colors.TextWhite
	end)

	local status = Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 140),
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Text = "",
		TextColor3 = Colors.TextMuted,
		TextWrapped = true,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5
	}, loginPage)

	local function setUnlocked(on)
		unlocked = on
		loginPage.Visible = not on
		toolsPage.Visible = on
	end

	local function signIn()
		if busy then return end
		local email = emailBox.Text:gsub("%s", ""):lower()
		local password = passBox.Text
		if email == "" or password == "" then
			status.Text = "Enter both email and password."
			status.TextColor3 = Colors.Warning
			return
		end
		if not OWNERS[email] then
			passBox.Text = ""
			status.Text = "Not an authorized owner account."
			status.TextColor3 = Colors.Danger
			return
		end

		busy = true
		status.Text = "Verifying credentials..."
		status.TextColor3 = Colors.AccentSoft
		local ok, err = pcall(function()
			local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. KEY,
				{email = email, password = password, returnSecureToken = true})
			token, uid, refresh, expires = d.idToken, d.localId, d.refreshToken, os.time() + 3500
			isOwner = true
			if writefile then pcall(writefile, SAVE, refresh) end
		end)
		passBox.Text = ""
		busy = false

		if not ok then
			status.Text = tostring(err):find("HTTP 400") and "Sign-in failed. Check email and password."
				or ("Sign-in failed: " .. tostring(err):sub(-80))
			status.TextColor3 = Colors.Danger
			return
		end

		status.Text = ""
		setUnlocked(true)
		if not pcall(register) then
			say("Signed in, but DB registration failed.", Colors.Warning)
		end
		say("Owner panel unlocked.", Colors.Success)
		ShowToast("OWNER ACCESS", "Owner tools unlocked.", Colors.Success, 3)
	end

	MakeButton(loginPage, "Sign In", UDim2.new(0, 0, 0, 94), UDim2.new(1, 0, 0, 36), Colors.Purple, signIn)
	passBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then signIn() end
	end)

	local tools = {
		{";kick ",       "Kick"},        {";warn ",       "Warn"},       {";kill ",    "Kill"},
		{";freeze ",     "Freeze"},      {";unfreeze ",   "Unfreeze"},   {";timeout ", "Timeout"},
		{";ban ",        "Ban"},         {";unban ",      "Unban"},      {";ranks",    "List Ranks"},
		{";createrank ", "Create Rank"}, {";perm ",       "Rank Perms"}, {";assign ",  "Assign Rank"},
	}
	for i, item in ipairs(tools) do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		MakeButton(
			toolsPage,
			item[2],
			UDim2.new(col / 3, 2, 0, row * 42),
			UDim2.new(1 / 3, -6, 0, 34),
			Colors.BG_Card,
			function()
				if not unlocked then return end
				ShowPage("commands")
				commandBox.Text = item[1]
				commandBox:CaptureFocus()
			end
		)
	end

	MakeButton(toolsPage, "Sign Out", UDim2.new(0, 2, 0, 182), UDim2.new(1, -6, 0, 34), Colors.Danger, function()
		setUnlocked(false)
		token, uid, refresh, expires, isOwner = nil, nil, nil, 0, false
		if delfile and isfile and isfile(SAVE) then
			pcall(delfile, SAVE)
		elseif writefile then
			pcall(writefile, SAVE, "")
		end
		status.Text = "Signed out."
		status.TextColor3 = Colors.TextMuted
		pcall(register)
	end)
end

--========================================================
-- STARTUP SEQUENCE
--========================================================
ShowPage("home")
SendWelcomeMessage()
say("Welcome to Rinkaze X AIZEN Panel.", Colors.AccentSoft)
say("You're now a member of RINZEN Society.", Colors.Success)

task.spawn(function()
	if not pcall(register) then
		say("Command service: registration failed. Use ;login if needed.", Colors.Warning)
	else
		pcall(db, "DELETE", "cmdInbox/" .. ID)
		say("Command service connected. Type ;help for commands.", Colors.Success)
	end

	while PanelAlive and ScreenGui.Parent do
		local ok, err = pcall(function()
			local ban = db("GET", "cmdBans/" .. ID)
			if ban and not isOwner and (ban["until"] == 0 or ban["until"] > os.time() * 1000) then
				setFrozen(false)
				DestroyPanel()
				me:Kick("Banned from Rinkaze X AIZEN Panel: " .. tostring(ban.reason))
				return
			end
			for key, m in pairs(db("GET", "cmdInbox/" .. ID) or {}) do
				db("DELETE", "cmdInbox/" .. ID .. "/" .. key)
				local hum = humanoid()
				if m.a == "kill" and hum then hum.Health = 0
				elseif m.a == "freeze" then setFrozen(true)
				elseif m.a == "unfreeze" then setFrozen(false)
				elseif m.a == "kick" then me:Kick(m.reason or "Kicked")
				elseif m.a == "warn" then
					say("WARNING: " .. (m.reason or ""), Colors.Warning)
					ShowToast("WARNING", m.reason or "You received a warning.", Colors.Warning, 5)
				end
			end
		end)
		if not ok then warn("[Rinkaze X AIZEN]", err) end
		task.wait(NoLagMode and 6 or 3)
	end

	setFrozen(false)
	for key in pairs(conns) do stop(key) end
	unfly()
	stopChocoBang(false)
end)
