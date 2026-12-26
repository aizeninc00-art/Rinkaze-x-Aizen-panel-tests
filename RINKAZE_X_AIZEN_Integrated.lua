--// VanadoraHub - Purple Gradient Edition + Exact Box Fit Anime GIF (Delta Ready)
--// Theme: Pantone Purple (#733399) + #8d76ff (Ambient Rotating Glow + Smooth Tweens)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local LocalPlayer = Players.LocalPlayer

-- Safe Parent for Delta / Executors
local ParentGui = (gethui and gethui()) or game:GetService("CoreGui")
if ParentGui:FindFirstChild("VanadoraHubUI") then
	ParentGui:FindFirstChild("VanadoraHubUI"):Destroy()
end

-- Compact Base Size
local BASE_W, BASE_H = 630, 388
local MINI_W, MINI_H = 630, 48

-- Theme Colors
local Colors = {
	BG_Main     = Color3.fromRGB(22, 13, 31),
	BG_Card     = Color3.fromRGB(34, 20, 48),
	BG_CardDark = Color3.fromRGB(27, 15, 38),
	BG_Inner    = Color3.fromRGB(45, 27, 64),
	PantonePurp = Color3.fromRGB(115, 51, 153),
	BrightPurp  = Color3.fromHex("#8d76ff"),
	TextWhite   = Color3.fromRGB(248, 245, 255),
	TextMuted   = Color3.fromRGB(215, 205, 240),
}

-- Performance settings (can be changed from the Settings page)
local NoLagMode = false
local FloatingMode = true
local PillScale = 1
local UserWindowScale = 1

-- Helpers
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

local function AddGradient(parent, c1, c2, rot)
	return Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, c1 or Colors.PantonePurp),
			ColorSequenceKeypoint.new(1, c2 or Colors.BrightPurp),
		}),
		Rotation = rot or 45
	}, parent)
end

local function AddGlowStroke(parent, thickness, transparency, animated)
	local stroke = Create("UIStroke", {
		Thickness = thickness or 1.2,
		Transparency = transparency or 0.25,
		Color = Color3.fromRGB(255, 255, 255),
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, parent)
	local grad = AddGradient(stroke, Colors.PantonePurp, Colors.BrightPurp, 0)
	if animated then
		RunService.RenderStepped:Connect(function(dt)
			if not stroke.Parent then return end
			if NoLagMode then return end
			grad.Rotation = (grad.Rotation + dt * 38) % 360
		end)
	end
	return stroke, grad
end

local function Tween(obj, time, props, style, dir)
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
		Tween(uiScale, 0.18, {Scale = scaleAmt or 1.04})
		if hoverBg then Tween(btn, 0.18, {BackgroundColor3 = hoverBg}) end
	end)
	btn.MouseLeave:Connect(function()
		Tween(uiScale, 0.18, {Scale = 1})
		if normalBg then Tween(btn, 0.18, {BackgroundColor3 = normalBg}) end
	end)
	btn.MouseButton1Down:Connect(function()
		Tween(uiScale, 0.08, {Scale = 0.95})
	end)
	btn.MouseButton1Up:Connect(function()
		Tween(uiScale, 0.14, {Scale = scaleAmt or 1.04})
	end)
end

-- ScreenGui
local ScreenGui = Create("ScreenGui", {
	Name = "VanadoraHubUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true
}, ParentGui)

-- Main Frame
local Main = Create("Frame", {
	Name = "MainFrame",
	Size = UDim2.new(0, BASE_W, 0, BASE_H),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Colors.BG_Main,
	BackgroundTransparency = 0.16,
	ClipsDescendants = true
}, ScreenGui)
AddCorner(Main, 18)
local MainStroke = AddGlowStroke(Main, 1.8, 0.15, true)

-- Auto-fit on small phone screens
local FitScale = Create("UIScale", {Scale = 0.82}, Main)
local function UpdateFitScale()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local ratioW = (vp.X - 24) / BASE_W
	local ratioH = (vp.Y - 24) / BASE_H
	local target = math.clamp(math.min(ratioW, ratioH, 1), 0.55, 1)
	FitScale.Scale = target * 0.85 * UserWindowScale
	if not NoLagMode then
		Tween(FitScale, 0.4, {Scale = target * UserWindowScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	else
		FitScale.Scale = target * UserWindowScale
	end
end
UpdateFitScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateFitScale)
end

-- Ambient Breathing Pulse on Main Border
task.spawn(function()
	while Main.Parent do
		Tween(MainStroke, 1.8, {Transparency = 0.05}, Enum.EasingStyle.Sine)
		task.wait(1.8)
		Tween(MainStroke, 1.8, {Transparency = 0.45}, Enum.EasingStyle.Sine)
		task.wait(1.8)
	end
end)

-- Subtle Background Gradient Overlay
local BgTint = Create("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	BackgroundTransparency = 0.96,
	ZIndex = 0
}, Main)
AddCorner(BgTint, 18)
AddGradient(BgTint, Colors.PantonePurp, Colors.BrightPurp, 135)

-- Draggable Logic
local dragging, dragInput, dragStart, startPos
local function UpdateDrag(input)
	local delta = input.Position - dragStart
	Tween(Main, 0.08, {
		Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	})
end

--====================================
-- 1. LEFT SIDEBAR (Icons)
--====================================
local LeftBar = Create("Frame", {
	Size = UDim2.new(0, 46, 1, 0),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 0.35,
	ZIndex = 2
}, Main)
AddCorner(LeftBar, 18)

local LogoBtn = Create("TextButton", {
	Size = UDim2.new(0, 30, 0, 30),
	Position = UDim2.new(0.5, 0, 0, 10),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Colors.BG_Inner,
	Text = "V",
	Font = Enum.Font.GothamBlack,
	TextSize = 15,
	TextColor3 = Colors.TextWhite,
	AutoButtonColor = false
}, LeftBar)
AddCorner(LogoBtn, 10)
AddGlowStroke(LogoBtn, 1.3, 0.2, true)
AddHover(LogoBtn, Colors.BG_Inner, Colors.PantonePurp, 1.08)

local NavIcons = {"🏠", "🎮", "❖", "📁", "🌙", "🛍", "💬"}
for i, icon in ipairs(NavIcons) do
	local isFirst = (i == 1)
	local b = Create("TextButton", {
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(0.5, 0, 0, 48 + (i - 1) * 38),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = isFirst and Colors.BrightPurp or Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = isFirst and 0 or 1,
		Text = icon,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Colors.TextWhite,
		AutoButtonColor = false
	}, LeftBar)
	AddCorner(b, 14)
	if isFirst then
		AddGradient(b, Colors.PantonePurp, Colors.BrightPurp, 45)
		AddHover(b, Colors.BrightPurp, Colors.PantonePurp, 1.1)
	else
		AddHover(b, nil, nil, 1.14)
		b.MouseEnter:Connect(function()
			Tween(b, 0.18, {BackgroundTransparency = 0.65, BackgroundColor3 = Colors.BG_Inner})
		end)
		b.MouseLeave:Connect(function()
			Tween(b, 0.18, {BackgroundTransparency = 1})
		end)
	end
end

local AddBtn = Create("TextButton", {
	Size = UDim2.new(0, 28, 0, 28),
	Position = UDim2.new(0.5, 0, 1, -38),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Colors.BrightPurp,
	Text = "+",
	Font = Enum.Font.GothamBold,
	TextSize = 17,
	TextColor3 = Colors.TextWhite,
	AutoButtonColor = false
}, LeftBar)
AddCorner(AddBtn, 14)
AddGradient(AddBtn, Colors.PantonePurp, Colors.BrightPurp, 90)
AddHover(AddBtn, Colors.BrightPurp, Colors.PantonePurp, 1.12)

--====================================
-- 2. TOP BAR (Greeting + Search + Controls)
--====================================
local TopBar = Create("Frame", {
	Size = UDim2.new(1, -104, 0, 40),
	Position = UDim2.new(0, 52, 0, 4),
	BackgroundTransparency = 1,
	ZIndex = 3
}, Main)

TopBar.InputBegan:Connect(function(input)
	if not FloatingMode then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then UpdateDrag(input) end
end)

Create("TextLabel", {
	Size = UDim2.new(0, 180, 1, 0),
	Position = UDim2.new(0, 6, 0, 0),
	BackgroundTransparency = 1,
	Text = "Hi, " .. LocalPlayer.Name,
	Font = Enum.Font.GothamSemibold,
	TextSize = 12,
	TextColor3 = Colors.TextMuted,
	TextXAlignment = Enum.TextXAlignment.Left
}, TopBar)

local SearchBox = Create("TextBox", {
	Size = UDim2.new(0, 165, 0, 26),
	Position = UDim2.new(0.5, -10, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 0.25,
	PlaceholderText = "🔍  Search...",
	PlaceholderColor3 = Colors.TextMuted,
	Text = "",
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextColor3 = Colors.TextWhite,
	ClearTextOnFocus = false
}, TopBar)
AddCorner(SearchBox, 13)
AddGlowStroke(SearchBox, 1, 0.6, false)

local function TopIconBtn(text, xOffset, onClick)
	local b = Create("TextButton", {
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(1, xOffset, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Colors.BG_Card,
		BackgroundTransparency = 0.25,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Colors.TextWhite,
		AutoButtonColor = false
	}, TopBar)
	AddCorner(b, 12)
	AddGlowStroke(b, 1, 0.65, false)
	AddHover(b, Colors.BG_Card, Colors.PantonePurp, 1.1)
	if onClick then b.MouseButton1Click:Connect(onClick) end
	return b
end

TopIconBtn("✕", -4, function()
	Tween(FitScale, 0.2, {Scale = 0.7})
	task.wait(0.18)
	ScreenGui:Destroy()
end)
local minimized = false
TopIconBtn("—", -32, function()
	minimized = not minimized
	Tween(Main, 0.3, {Size = minimized and UDim2.new(0, MINI_W, 0, MINI_H) or UDim2.new(0, BASE_W, 0, BASE_H)})
end)
TopIconBtn("🔔", -60)
TopIconBtn("🛒", -88)

--====================================
-- 3. CENTER CONTENT COLUMN
--====================================
local CenterCol = Create("Frame", {
	Size = UDim2.new(0, 336, 1, -54),
	Position = UDim2.new(0, 56, 0, 46),
	BackgroundTransparency = 1
}, Main)

-- Hero Banner (VanadoraHub with Exact Box Fit Anime GIF)
local Hero = Create("Frame", {
	Name = "VanadoraHeroCard",
	Size = UDim2.new(1, 0, 0, 124),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 2
}, CenterCol)
AddCorner(Hero, 15)
AddGlowStroke(Hero, 1.3, 0.2, true)

-- Exact full-height right-side box fit so artwork fills its box edge-to-edge without inner gaps
local frameContainer = Create("Frame", {
	Name = "HeroFrameContainer",
	Size = UDim2.new(0.55, 0, 1, 0),
	Position = UDim2.new(0.45, 0, 0, 0),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
	ZIndex = 2
}, Hero)
AddCorner(frameContainer, 15)

local statusLabel = Create("TextLabel", {
	Size = UDim2.new(0.53, -8, 0, 16),
	Position = UDim2.new(0.46, 0, 1, -18),
	BackgroundTransparency = 1,
	TextColor3 = Colors.TextWhite,
	TextStrokeTransparency = 0.3,
	Font = Enum.Font.GothamMedium,
	TextSize = 8.5,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "Preparing frames...",
	ZIndex = 4
}, Hero)

-- Hero Foreground Content (Left side)
local PopularPill = Create("Frame", {
	Size = UDim2.new(0, 62, 0, 18),
	Position = UDim2.new(0, 12, 0, 11),
	BackgroundColor3 = Color3.fromRGB(255, 240, 180),
	ZIndex = 5
}, Hero)
AddCorner(PopularPill, 9)
Create("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "🔥 Popular",
	Font = Enum.Font.GothamBold,
	TextSize = 9,
	TextColor3 = Color3.fromRGB(45, 20, 60),
	ZIndex = 5
}, PopularPill)

Create("TextLabel", {
	Size = UDim2.new(0, 175, 0, 26),
	Position = UDim2.new(0, 12, 0, 34),
	BackgroundTransparency = 1,
	Text = "VanadoraHub",
	Font = Enum.Font.GothamBlack,
	TextSize = 19,
	TextColor3 = Colors.TextWhite,
	TextStrokeColor3 = Color3.fromRGB(15, 8, 24),
	TextStrokeTransparency = 0.25,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 5
}, Hero)

Create("TextLabel", {
	Size = UDim2.new(0, 165, 0, 28),
	Position = UDim2.new(0, 12, 0, 60),
	BackgroundTransparency = 1,
	Text = "Smooth multi-game hub with shining purple theme.",
	Font = Enum.Font.GothamSemibold,
	TextSize = 9,
	TextColor3 = Colors.TextWhite,
	TextStrokeColor3 = Color3.fromRGB(15, 8, 24),
	TextStrokeTransparency = 0.35,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 5
}, Hero)

local ReviewBtn = Create("TextButton", {
	Size = UDim2.new(0, 80, 0, 22),
	Position = UDim2.new(0, 12, 1, -32),
	BackgroundColor3 = Color3.fromRGB(255, 255, 255),
	Text = "★ +53 Reviews",
	Font = Enum.Font.GothamBold,
	TextSize = 9,
	TextColor3 = Color3.fromRGB(35, 18, 52),
	AutoButtonColor = false,
	ZIndex = 5
}, Hero)
AddCorner(ReviewBtn, 11)
AddHover(ReviewBtn, Color3.fromRGB(255, 255, 255), Color3.fromRGB(235, 225, 255), 1.05)

-- Animated Frame Loader for VanadoraHub Box
local totalFrames = 47
local fps = 60
local folderName = "nox_frames"
local prefix = "1000365741_"
local ext = "png"
local rawBaseUrl = "https://raw.githubusercontent.com/aizeninc00-art/GIF-FRAMES/main/"

if makefolder and not isfolder(folderName) then
	makefolder(folderName)
end

local function getFrameName(i)
	return prefix .. string.format("%03d", i) .. "." .. ext
end

local function getLocalPath(i)
	return folderName .. "/" .. getFrameName(i)
end

local function hasValidFile(path)
	if not isfile or not isfile(path) then
		return false
	end
	local ok, data = pcall(readfile, path)
	return ok and type(data) == "string" and #data > 100
end

local function downloadAllFrames(statusLbl)
	for i = 1, totalFrames do
		local localPath = getLocalPath(i)
		if not hasValidFile(localPath) then
			statusLbl.Text = "Downloading " .. i .. "/" .. totalFrames
			local url = rawBaseUrl .. getFrameName(i)
			for attempt = 1, 3 do
				local ok, data = pcall(function()
					return game:HttpGet(url)
				end)
				if ok and type(data) == "string" and #data > 100 and writefile then
					writefile(localPath, data)
					break
				end
				task.wait(0.15)
			end
		end
	end
end

task.spawn(function()
	downloadAllFrames(statusLabel)

	statusLabel.Text = "Preloading..."
	local assets = {}
	for i = 1, totalFrames do
		local path = getLocalPath(i)
		if hasValidFile(path) and getcustomasset then
			local ok, asset = pcall(getcustomasset, path)
			if ok and asset then
				table.insert(assets, asset)
			end
		end
	end

	if #assets == 0 then
		statusLabel.Text = "No frames"
		return
	end

	pcall(function()
		ContentProvider:PreloadAsync(assets)
	end)

	local frameLabels = {}
	for idx, assetId in ipairs(assets) do
		local img = Instance.new("ImageLabel")
		img.Name = "Frame_" .. idx
		img.Size = UDim2.fromScale(1, 1)
		img.Position = UDim2.fromScale(0.5, 0.5)
		img.AnchorPoint = Vector2.new(0.5, 0.5)
		img.BackgroundTransparency = 1
		img.ImageTransparency = 0
		img.ScaleType = Enum.ScaleType.Crop
		img.Image = assetId
		img.Visible = (idx == 1)
		img.ZIndex = 2
		img.Parent = frameContainer
		AddCorner(img, 15)
		table.insert(frameLabels, img)
	end

	statusLabel.Visible = false
	frameContainer.Visible = true

	local frameInterval = 1 / fps
	local accumulator = 0
	local currentIndex = 1

	RunService.RenderStepped:Connect(function(dt)
		if not frameContainer or not frameContainer.Parent or #frameLabels == 0 or NoLagMode then
			return
		end
		accumulator += dt
		local activeInterval = NoLagMode and (1 / 8) or frameInterval
		if accumulator >= activeInterval then
			accumulator = accumulator % activeInterval

			local prevLabel = frameLabels[currentIndex]
			currentIndex += 1
			if currentIndex > #frameLabels then
				currentIndex = 1
			end
			local nextLabel = frameLabels[currentIndex]

			if nextLabel then
				nextLabel.Visible = true
			end
			if prevLabel and prevLabel ~= nextLabel then
				prevLabel.Visible = false
			end
		end
	end)
end)

-- Featured Hub Label
Create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 2, 0, 130),
	BackgroundTransparency = 1,
	Text = "Featured Hub",
	Font = Enum.Font.GothamBold,
	TextSize = 10.5,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left
}, CenterCol)

-- Featured Hub Card
local Featured = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 112),
	Position = UDim2.new(0, 0, 0, 148),
	BackgroundColor3 = Colors.BG_Card,
	BackgroundTransparency = 0.25
}, CenterCol)
AddCorner(Featured, 14)
AddGlowStroke(Featured, 1.1, 0.45, false)

Create("TextLabel", {
	Size = UDim2.new(0, 210, 0, 22),
	Position = UDim2.new(0, 12, 0, 16),
	BackgroundTransparency = 1,
	Text = "V   VANADORA",
	Font = Enum.Font.GothamBlack,
	TextSize = 17,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left
}, Featured)

local HubTag = Create("Frame", {
	Size = UDim2.new(0, 42, 0, 18),
	Position = UDim2.new(0, 152, 0, 18),
	BackgroundColor3 = Colors.BrightPurp
}, Featured)
AddCorner(HubTag, 7)
AddGradient(HubTag, Colors.PantonePurp, Colors.BrightPurp, 0)
Create("TextLabel", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "HUB",
	Font = Enum.Font.GothamBlack,
	TextSize = 9.5,
	TextColor3 = Colors.TextWhite
}, HubTag)

Create("TextLabel", {
	Size = UDim2.new(0, 290, 0, 24),
	Position = UDim2.new(0, 12, 0, 42),
	BackgroundTransparency = 1,
	Text = "Fast multi-game Roblox automation with clean animations.",
	Font = Enum.Font.Gotham,
	TextSize = 9,
	TextColor3 = Colors.TextMuted,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left
}, Featured)

local LaunchBtn = Create("TextButton", {
	Size = UDim2.new(0, 102, 0, 26),
	Position = UDim2.new(0, 12, 1, -34),
	BackgroundColor3 = Colors.BrightPurp,
	Text = "▶  Launch Hub",
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = Colors.TextWhite,
	AutoButtonColor = false
}, Featured)
AddCorner(LaunchBtn, 13)
AddGradient(LaunchBtn, Colors.PantonePurp, Colors.BrightPurp, 45)
AddHover(LaunchBtn, Colors.BrightPurp, Colors.PantonePurp, 1.06)

local ShuffleBtn = Create("TextButton", {
	Size = UDim2.new(0, 86, 0, 26),
	Position = UDim2.new(0, 122, 1, -34),
	BackgroundColor3 = Colors.BG_Inner,
	Text = "↻  Shuffle",
	Font = Enum.Font.GothamSemibold,
	TextSize = 10,
	TextColor3 = Colors.TextWhite,
	AutoButtonColor = false
}, Featured)
AddCorner(ShuffleBtn, 13)
AddGlowStroke(ShuffleBtn, 1, 0.55, false)
AddHover(ShuffleBtn, Colors.BG_Inner, Colors.PantonePurp, 1.05)

-- Latest Loaded Label
Create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 2, 0, 266),
	BackgroundTransparency = 1,
	Text = "Latest Loaded",
	Font = Enum.Font.GothamBold,
	TextSize = 10.5,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left
}, CenterCol)

-- Latest Loaded Card
local Latest = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 48),
	Position = UDim2.new(0, 0, 0, 284),
	BackgroundColor3 = Colors.BG_Card,
	BackgroundTransparency = 0.25
}, CenterCol)
AddCorner(Latest, 14)
AddGlowStroke(Latest, 1.1, 0.45, false)

Create("TextLabel", {
	Size = UDim2.new(0, 140, 0, 16),
	Position = UDim2.new(0, 12, 0, 7),
	BackgroundTransparency = 1,
	Text = "VanadoraHub • Running",
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left
}, Latest)

local ProgressBg = Create("Frame", {
	Size = UDim2.new(0, 195, 0, 5),
	Position = UDim2.new(0, 12, 0, 31),
	BackgroundColor3 = Colors.BG_Inner
}, Latest)
AddCorner(ProgressBg, 3)

local ProgressFill = Create("Frame", {
	Size = UDim2.new(0.75, 0, 1, 0),
	BackgroundColor3 = Colors.BrightPurp
}, ProgressBg)
AddCorner(ProgressFill, 3)
AddGradient(ProgressFill, Colors.PantonePurp, Colors.BrightPurp, 0)

for i, sym in ipairs({"⏸", "○", "✕"}) do
	local b = Create("TextButton", {
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(1, -10 - (3 - i) * 29, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = (i == 1) and Colors.BrightPurp or Colors.BG_Inner,
		Text = sym,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = Colors.TextWhite,
		AutoButtonColor = false
	}, Latest)
	AddCorner(b, 12)
	AddHover(b, b.BackgroundColor3, Colors.PantonePurp, 1.08)
end

--====================================
-- 4. RIGHT COLUMN (Script Cards + Stats)
--====================================
local RightCol = Create("Frame", {
	Size = UDim2.new(0, 184, 1, -54),
	Position = UDim2.new(0, 400, 0, 46),
	BackgroundTransparency = 1
}, Main)

local ScriptList = {
	"Blox Fruits (Auto-Raid)",
	"Demon Blade (Farm)",
	"Grand Piece Hub"
}
for i, title in ipairs(ScriptList) do
	local card = Create("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		Position = UDim2.new(0, 0, 0, (i - 1) * 42),
		BackgroundColor3 = Colors.BG_Card,
		BackgroundTransparency = 0.25,
		Text = "  • " .. title,
		Font = Enum.Font.GothamSemibold,
		TextSize = 9.5,
		TextColor3 = Colors.TextWhite,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false
	}, RightCol)
	AddCorner(card, 12)
	AddGlowStroke(card, 1, 0.55, false)
	AddHover(card, Colors.BG_Card, Colors.BG_Inner, 1.03)
end

-- Your Statistic Label
Create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 16),
	Position = UDim2.new(0, 2, 0, 130),
	BackgroundTransparency = 1,
	Text = "Your Statistic",
	Font = Enum.Font.GothamBold,
	TextSize = 10.5,
	TextColor3 = Colors.TextWhite,
	TextXAlignment = Enum.TextXAlignment.Left
}, RightCol)

local StatCard = Create("Frame", {
	Size = UDim2.new(1, 0, 0, 184),
	Position = UDim2.new(0, 0, 0, 148),
	BackgroundColor3 = Colors.BG_Card,
	BackgroundTransparency = 0.25
}, RightCol)
AddCorner(StatCard, 14)
AddGlowStroke(StatCard, 1.1, 0.4, false)

-- Glowing Ring
local Ring = Create("Frame", {
	Size = UDim2.new(0, 88, 0, 88),
	Position = UDim2.new(0.5, 0, 0, 18),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Colors.BG_Main,
	BackgroundTransparency = 0.2
}, StatCard)
AddCorner(Ring, 44)
AddGlowStroke(Ring, 5.5, 0.05, true)

Create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 0.32, 0),
	BackgroundTransparency = 1,
	Text = "TOTAL HOURS",
	Font = Enum.Font.Gotham,
	TextSize = 7,
	TextColor3 = Colors.TextMuted
}, Ring)

Create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 20),
	Position = UDim2.new(0, 0, 0.46, 0),
	BackgroundTransparency = 1,
	Text = "12,340h",
	Font = Enum.Font.GothamBlack,
	TextSize = 13,
	TextColor3 = Colors.TextWhite
}, Ring)

-- 3 Mini Stat Pills
local MiniStats = {
	{Label = "Combat", Val = "2,340h"},
	{Label = "Farm",   Val = "5,420h"},
	{Label = "Raids",  Val = "4,580h"},
}
for i, st in ipairs(MiniStats) do
	local p = Create("Frame", {
		Size = UDim2.new(0, 52, 0, 44),
		Position = UDim2.new(0, 8 + (i - 1) * 58, 1, -54),
		BackgroundColor3 = Colors.BG_Inner,
		BackgroundTransparency = 0.25
	}, StatCard)
	AddCorner(p, 10)
	Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 0, 8),
		BackgroundTransparency = 1,
		Text = st.Val,
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = Colors.TextWhite
	}, p)
	Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 0, 0, 23),
		BackgroundTransparency = 1,
		Text = st.Label,
		Font = Enum.Font.Gotham,
		TextSize = 8,
		TextColor3 = Colors.TextMuted
	}, p)
end

--====================================
-- 5. FAR RIGHT AVATAR BAR
--====================================
local FarRight = Create("Frame", {
	Size = UDim2.new(0, 36, 1, -12),
	Position = UDim2.new(1, -42, 0, 6),
	BackgroundColor3 = Colors.BG_CardDark,
	BackgroundTransparency = 0.35
}, Main)
AddCorner(FarRight, 18)
AddGlowStroke(FarRight, 1, 0.5, false)

for i = 1, 5 do
	local av = Create("Frame", {
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(0.5, 0, 0, 10 + (i - 1) * 32),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Colors.BG_Inner,
		BackgroundTransparency = 0.25
	}, FarRight)
	AddCorner(av, 12)
	AddGlowStroke(av, 1, 0.4, false)
end

local BottomIcons = {"🔔", "🌐", "⋮"}
for i, ic in ipairs(BottomIcons) do
	local b = Create("TextButton", {
		Size = UDim2.new(0, 24, 0, 24),
		Position = UDim2.new(0.5, 0, 1, -88 + (i - 1) * 28),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = (i == 2) and Colors.BrightPurp or Colors.BG_Inner,
		Text = ic,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = Colors.TextWhite,
		AutoButtonColor = false
	}, FarRight)
	AddCorner(b, 12)
	AddHover(b, b.BackgroundColor3, Colors.PantonePurp, 1.1)
end


--========================================================
-- COMMANDS + SETTINGS INTEGRATION (single shared window)
--========================================================
local CommandsPanel = Create("Frame", {
    Name = "CommandsPanel",
    Size = UDim2.new(1, -68, 1, -54),
    Position = UDim2.new(0, 56, 0, 46),
    BackgroundColor3 = Colors.BG_Main,
    BackgroundTransparency = 0.08,
    Visible = false,
    ZIndex = 20
}, Main)
AddCorner(CommandsPanel, 14)
AddGlowStroke(CommandsPanel, 1.1, 0.35, false)

local SettingsPanel = Create("Frame", {
    Name = "SettingsPanel",
    Size = UDim2.new(1, -68, 1, -54),
    Position = UDim2.new(0, 56, 0, 46),
    BackgroundColor3 = Colors.BG_Main,
    BackgroundTransparency = 0.08,
    Visible = false,
    ZIndex = 20
}, Main)
AddCorner(SettingsPanel, 14)
AddGlowStroke(SettingsPanel, 1.1, 0.35, false)

local function makePageTitle(parent, title, subtitle)
    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 24),
        Position = UDim2.new(0, 12, 0, 8),
        BackgroundTransparency = 1,
        Text = title,
        Font = Enum.Font.GothamBlack,
        TextSize = 16,
        TextColor3 = Colors.TextWhite,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 21
    }, parent)
    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 12, 0, 31),
        BackgroundTransparency = 1,
        Text = subtitle,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextColor3 = Colors.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 21
    }, parent)
end

makePageTitle(CommandsPanel, "Command Center", "Run commands here or tap a quick command below.")
makePageTitle(SettingsPanel, "Interface Settings", "Changes apply immediately to this window.")

local function makeActionButton(parent, text, pos, size, callback)
    local b = Create("TextButton", {
        Position = pos, Size = size,
        BackgroundColor3 = Colors.BG_Card,
        Text = text, Font = Enum.Font.GothamSemibold,
        TextSize = 9, TextColor3 = Colors.TextWhite,
        TextWrapped = true, AutoButtonColor = false,
        ZIndex = 22
    }, parent)
    AddCorner(b, 9)
    AddGlowStroke(b, 0.8, 0.65, false)
    if not NoLagMode then AddHover(b, Colors.BG_Card, Colors.PantonePurp, 1.025) end
    b.MouseButton1Click:Connect(callback)
    return b
end

local commandOutput = Create("TextLabel", {
    Name = "CommandOutput",
    Position = UDim2.new(0, 12, 0, 56),
    Size = UDim2.new(1, -24, 0, 118),
    BackgroundColor3 = Colors.BG_CardDark,
    BackgroundTransparency = 0.08,
    Text = "Connecting command service...",
    TextColor3 = Colors.TextWhite,
    Font = Enum.Font.Code,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Bottom,
    TextWrapped = true,
    ClipsDescendants = true,
    ZIndex = 21
}, CommandsPanel)
AddCorner(commandOutput, 9)

local commandBox = Create("TextBox", {
    Name = "CommandInput",
    Position = UDim2.new(0, 12, 0, 182),
    Size = UDim2.new(1, -24, 0, 30),
    BackgroundColor3 = Colors.BG_Inner,
    Text = "",
    PlaceholderText = "Type ;help or a command...",
    PlaceholderColor3 = Colors.TextMuted,
    TextColor3 = Colors.TextWhite,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    ClearTextOnFocus = false,
    ZIndex = 22
}, CommandsPanel)
AddCorner(commandBox, 8)

local quickCommands = {
    {";help",  "Help"},
    {";fly",   "Fly"},
    {";unfly", "Stop Fly"},
    {";noclip","Noclip"},
    {";clip",  "Clip"},
    {";infjump","Infinite Jump"},
    {";fullbright","Fullbright"},
    {";unfullbright","Restore Light"},
    {";smallserver","Fewest Players"},
    {";unorbit","Stop Orbit"}
}
local quickHolder = Create("Frame", {
    Position = UDim2.new(0, 12, 0, 220),
    Size = UDim2.new(1, -24, 0, 82),
    BackgroundTransparency = 1,
    ZIndex = 21
}, CommandsPanel)
for i, item in ipairs(quickCommands) do
    local col = (i - 1) % 5
    local row = math.floor((i - 1) / 5)
    makeActionButton(quickHolder, item[2],
        UDim2.new(col * 0.2, 2, 0, row * 38),
        UDim2.new(0.2, -5, 0, 32),
        function()
            commandBox.Text = item[1]
            commandBox:CaptureFocus()
        end)
end

local lines = {}
local function say(message)
    table.insert(lines, tostring(message))
    if #lines > 8 then table.remove(lines, 1) end
    commandOutput.Text = table.concat(lines, "\n")
end

-- Command engine copied into the shared UI. It no longer creates a second ScreenGui.
-- Command-service configuration and authentication (retains the original backend).
local Http = game:GetService("HttpService")
local me = LocalPlayer
local http = request or http_request or (syn and syn.request)
local DB = "https://rinkaze-x-aizen-rechat-default-rtdb.firebaseio.com"
local KEY = "AIzaSyC1vABl47FB7KmUNYf_k34SBJwmSUILQEE"
local OWNERS = {["aizeninc00@gmail.com"] = true, ["falconxyash9@gmail.com"] = true}
local SAVE = "commands_auth_" .. me.UserId .. ".txt"
local ID = tostring(me.UserId)

local function call(method, url, body, form)
    assert(http, "HTTP request function is unavailable in this executor")
    local res = http({
        Url = url, Method = method,
        Headers = {["Content-Type"] = form and "application/x-www-form-urlencoded" or "application/json"},
        Body = body and (form and body or Http:JSONEncode(body)) or nil,
    })
    assert(res.StatusCode == 200, "HTTP " .. tostring(res.StatusCode))
    return Http:JSONDecode(res.Body)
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
    if writefile then writefile(SAVE, refresh) end
    return token
end

local function db(method, path, body)
    local t = auth()
    return call(method, DB .. "/" .. path .. ".json?auth=" .. t, body)
end

local function register()
    local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" .. KEY, {idToken = auth()})
    isOwner = OWNERS[d.users[1].email] == true
    db("PUT", "cmdUsers/" .. ID, {uid = uid, name = me.Name, owner = isOwner or nil})
end

local function userId(name)
    assert(name, "give a username")
    return tostring(Players:GetUserIdFromNameAsync((name:gsub("@", ""))))
end

local frozen = false
local function setFrozen(on)
    frozen = on
    local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
    if root then root.Anchored = on end
end

-- commands that only affect your own character or screen
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local conns = {}

local function humanoid() return me.Character and me.Character:FindFirstChildOfClass("Humanoid") end
local function rootOf(p) return p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
local function player(name)
    return assert(Players:GetPlayerByUserId(tonumber(userId(name))), "they aren't in this server")
end
local function stop(key)
    if conns[key] then conns[key]:Disconnect() conns[key] = nil end
end

-- ChocoBang command: positions your own character above the selected player's head.
local chocoActive, chocoTarget = false, nil
local chocoRender, chocoHeartbeat, chocoTrack = nil, nil, nil
local CHOCO_EMOTE_ID = "rbxassetid://105919095840646"

local function stopChocoBang(resetPos)
    chocoActive, chocoTarget = false, nil
    if chocoRender then chocoRender:Disconnect() chocoRender = nil end
    if chocoHeartbeat then chocoHeartbeat:Disconnect() chocoHeartbeat = nil end
    if chocoTrack then chocoTrack:Stop() chocoTrack = nil end

    local char = me.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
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

local function unfly()
    stop("fly")
    local root, hum = rootOf(me), humanoid()
    if root then root.Anchored = frozen end
    if hum then hum.PlatformStand = false end
end

local flySpeed = 50
local function fly()
    unfly()
    conns.fly = RunService.Heartbeat:Connect(function(dt)
        local root, hum, cam = rootOf(me), humanoid(), workspace.CurrentCamera
        if frozen or not (root and hum) then return end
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
    if c == "speed" then hum.WalkSpeed = tonumber(arg) or 16
    elseif c == "jump" then hum.UseJumpPower, hum.JumpPower = true, tonumber(arg) or 50
    elseif c == "fly" then flySpeed = tonumber(arg) or flySpeed fly()
    elseif c == "flyspeed" then flySpeed = tonumber(arg) or 50
    elseif c == "walkspeed" then hum.WalkSpeed = tonumber(arg) or 16
    elseif c == "resetspeed" then hum.WalkSpeed, flySpeed = 16, 50
    elseif c == "spin" then
        stop("spin")
        local speed = tonumber(arg) or 10
        conns.spin = RunService.Heartbeat:Connect(function(dt)
            local root = rootOf(me)
            if root and not frozen then root.CFrame *= CFrame.Angles(0, speed * dt, 0) end
        end)
    elseif c == "unspin" then stop("spin")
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
    elseif c == "unorbit" then stop("orbit")
    elseif c == "smallserver" or c == "fewest" then
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        local best
        for _, sv in ipairs(Http:JSONDecode(game:HttpGet(url)).data) do
            if sv.id ~= game.JobId and sv.playing and sv.playing < sv.maxPlayers and (not best or sv.playing < best.playing) then
                best = sv
            end
        end
        assert(best, "no other server found")
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, best.id, me)
    elseif c == "unfly" then unfly()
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
        conns.jump = UIS.JumpRequest:Connect(function()
            local h = humanoid()
            if h and not frozen then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    elseif c == "uninfjump" then stop("jump")
    elseif c == "goto" then
        assert(not frozen, "you are frozen")
        local target = assert(rootOf(player(arg)), "no character")
        me.Character:PivotTo(target.CFrame * CFrame.new(0, 0, 4))
    elseif c == "view" then
        workspace.CurrentCamera.CameraSubject = player(arg).Character:FindFirstChildOfClass("Humanoid")
    elseif c == "unview" then workspace.CurrentCamera.CameraSubject = hum
    elseif c == "esp" then
        clearEsp()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= me and p.Character then
                local h = Instance.new("Highlight")
                h.Name, h.Parent = "CmdEsp", p.Character
            end
        end
    elseif c == "unesp" then clearEsp()
    elseif c == "sit" then hum.Sit = true
    elseif c == "reset" then hum.Health = 0
    elseif c == "fullbright" then
        oldLight = oldLight or {Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime}
        Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = Color3.new(1, 1, 1), 2, 14
    elseif c == "unfullbright" and oldLight then
        Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = table.unpack(oldLight)
    elseif c == "rejoin" then
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, me)
    else return false end
    return true
end

local HELP = ";login email password | ;ranks | ;createrank name level | ;perm rank command on/off | ;assign user rank | ;unassign user | ;kill user | ;freeze user | ;unfreeze user | ;kick user reason | ;warn user reason | ;timeout user minutes reason | ;ban user reason | ;unban user | SELF: ;speed n ;jump n ;fly n ;unfly ;noclip ;clip ;infjump ;uninfjump ;goto user ;view user ;unview ;esp ;unesp ;sit ;reset ;fullbright ;unfullbright ;rejoin ;walkspeed n ;flyspeed n ;resetspeed ;spin n ;unspin ;orbit user ;unorbit ;smallserver ;chocobang user ;unchocobang"

local function run(text)
    local w = string.split(text, " ")
    local c = w[1]:lower():gsub("^;", "")
    local function rest(i) return table.concat(w, " ", i) end

    if c == "help" then say(HELP)
    elseif c == "login" then
        local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. KEY,
            {email = w[2], password = rest(3), returnSecureToken = true})
        token, uid, refresh, expires = d.idToken, d.localId, d.refreshToken, os.time() + 3500
        if writefile then writefile(SAVE, refresh) end
        register()
        say(isOwner and "Logged in as owner" or "Not an owner account")
    elseif c == "ranks" then
        local ranks = db("GET", "cmdRanks")
        if not ranks then return say("No ranks yet") end
        for name, r in pairs(ranks) do
            local p = {}
            for k in pairs(r.perms or {}) do table.insert(p, k) end
            say(name .. " (" .. r.level .. "): " .. table.concat(p, ", "))
        end
    elseif c == "createrank" then
        db("PUT", "cmdRanks/" .. w[2]:lower() .. "/level", tonumber(w[3]) or 1)
        say("Rank saved")
    elseif c == "perm" then
        local rank, cmd = w[2]:lower(), w[3]:lower()
        assert(db("GET", "cmdRanks/" .. rank), "no such rank")
        local list = cmd == "freeze" and {"freeze", "unfreeze"} or {cmd}
        for _, p in ipairs(list) do
            if w[4] == "off" then db("DELETE", "cmdRanks/" .. rank .. "/perms/" .. p)
            else db("PUT", "cmdRanks/" .. rank .. "/perms/" .. p, true) end
        end
        say("Permission updated")
    elseif c == "assign" then
        local rank = w[3]:lower()
        assert(db("GET", "cmdRanks/" .. rank), "no such rank")
        db("PUT", "cmdRoles/" .. userId(w[2]), rank)
        say("Rank assigned")
    elseif c == "unassign" then
        db("DELETE", "cmdRoles/" .. userId(w[2])) say("Rank removed")
    elseif c == "kill" or c == "freeze" or c == "unfreeze" or c == "kick" or c == "warn" then
        local id = userId(w[2])
        assert(db("GET", "cmdUsers/" .. id), "they aren't running commands.lua")
        db("POST", "cmdInbox/" .. id, {a = c, by = ID, reason = rest(3)})
        say("Sent " .. c)
    elseif c == "ban" or c == "timeout" then
        local untilT, from = 0, 3
        if c == "timeout" then
            local mins = assert(tonumber(w[3]), "give minutes")
            untilT, from = (os.time() + mins * 60) * 1000, 4
        end
        db("PUT", "cmdBans/" .. userId(w[2]), {by = ID, ["until"] = untilT, reason = rest(from)})
        say("Done")
    elseif c == "unban" then
        db("DELETE", "cmdBans/" .. userId(w[2])) say("Unbanned")
    elseif c == "chocobang" then
        assert(startChocoBang(player(w[2])), "could not start ChocoBang; check the username and target character")
        say("ChocoBang started on " .. w[2])
    elseif c == "unchocobang" then
        stopChocoBang(true)
        say("ChocoBang stopped")
    elseif selfCommand(c, w[2]) then say("Done: " .. c)
    else say("Unknown command, try ;help") end
end



local function executeCommand(text)
    local ok, err = pcall(run, text)
    if not ok then say("Failed: " .. tostring(err):sub(-140)) end
end

commandBox.FocusLost:Connect(function(enterPressed)
    local text = commandBox.Text
    if not enterPressed or text == "" then return end
    commandBox.Text = ""
    executeCommand(text)
end)

local settingsStatus = Create("TextLabel", {
    Position = UDim2.new(0, 12, 0, 55),
    Size = UDim2.new(1, -24, 0, 22),
    BackgroundTransparency = 1,
    Text = "Window: 100%  •  Pills: 100%  •  No-lag: OFF",
    TextColor3 = Colors.TextMuted,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 21
}, SettingsPanel)

local navPills = {}
-- Find the existing sidebar navigation buttons and apply the pill-size setting to them.
for _, child in ipairs(LeftBar:GetChildren()) do
    if child:IsA("TextButton") and child ~= LogoBtn and child ~= AddBtn then
        table.insert(navPills, child)
    end
end

local function refreshSettingsText()
    settingsStatus.Text = string.format(
        "Window: %d%%  •  Pills: %d%%  •  No-lag: %s  •  Floating: %s",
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
            scale = Instance.new("UIScale")
            scale.Name = "PillSettingScale"
            scale.Parent = button
        end
        scale.Scale = PillScale
    end
end

makeActionButton(SettingsPanel, "Pills −", UDim2.new(0, 12, 0, 88), UDim2.new(0, 100, 0, 34), function()
    PillScale = math.clamp(PillScale - 0.1, 0.6, 1.3)
    applyPillScale(); refreshSettingsText()
end)
makeActionButton(SettingsPanel, "Pills +", UDim2.new(0, 120, 0, 88), UDim2.new(0, 100, 0, 34), function()
    PillScale = math.clamp(PillScale + 0.1, 0.6, 1.3)
    applyPillScale(); refreshSettingsText()
end)
makeActionButton(SettingsPanel, "Window −", UDim2.new(0, 12, 0, 132), UDim2.new(0, 100, 0, 34), function()
    UserWindowScale = math.clamp(UserWindowScale - 0.05, 0.65, 1.15)
    UpdateFitScale(); refreshSettingsText()
end)
makeActionButton(SettingsPanel, "Window +", UDim2.new(0, 120, 0, 132), UDim2.new(0, 100, 0, 34), function()
    UserWindowScale = math.clamp(UserWindowScale + 0.05, 0.65, 1.15)
    UpdateFitScale(); refreshSettingsText()
end)
local lagButton
lagButton = makeActionButton(SettingsPanel, "Toggle No-lag UI", UDim2.new(0, 12, 0, 176), UDim2.new(0, 208, 0, 34), function()
    NoLagMode = not NoLagMode
    if NoLagMode then
        -- Remove decorative image animation workload while preserving the banner artwork.
        if frameContainer then
            for _, obj in ipairs(frameContainer:GetChildren()) do
                if obj:IsA("ImageLabel") then obj.Visible = (obj.Name == "Frame_001" or obj.Name == "Frame_1") end
            end
        end
        MainStroke.Transparency = 0.35
    end
    refreshSettingsText()
end)
makeActionButton(SettingsPanel, "Toggle Floating / Drag", UDim2.new(0, 12, 0, 220), UDim2.new(0, 208, 0, 34), function()
    FloatingMode = not FloatingMode
    TopBar.Active = FloatingMode
    TopBar.InputBegan:Connect(function(input)
        if not FloatingMode then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    refreshSettingsText()
end)

local function showPage(page)
    local isCommands = page == "commands"
    local isSettings = page == "settings"
    CommandsPanel.Visible = isCommands
    SettingsPanel.Visible = isSettings
    CenterCol.Visible = not (isCommands or isSettings)
    RightCol.Visible = not (isCommands or isSettings)
end

-- Owner-only panel: asks for Firebase email/password once per run.
-- The real protection is the database rules; this UI check alone can be bypassed.
do
    local unlocked, busy = false, false

    local OwnerPanel = Create("Frame", {
        Name = "OwnerPanel",
        Size = UDim2.new(1, -68, 1, -54),
        Position = UDim2.new(0, 56, 0, 46),
        BackgroundColor3 = Colors.BG_Main,
        BackgroundTransparency = 0.08,
        Visible = false,
        ZIndex = 20
    }, Main)
    AddCorner(OwnerPanel, 14)
    AddGlowStroke(OwnerPanel, 1.1, 0.35, false)
    makePageTitle(OwnerPanel, "Owner Access", "Sign in with an owner Firebase account.")

    local function page()
        return Create("Frame", {
            Position = UDim2.new(0, 12, 0, 58),
            Size = UDim2.new(1, -24, 1, -66),
            BackgroundTransparency = 1,
            ZIndex = 21
        }, OwnerPanel)
    end
    local loginPage, toolsPage = page(), page()
    toolsPage.Visible = false

    local function field(y, placeholder)
        local box = Create("TextBox", {
            Position = UDim2.new(0, 0, 0, y),
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Colors.BG_Inner,
            Text = "",
            PlaceholderText = placeholder,
            PlaceholderColor3 = Colors.TextMuted,
            TextColor3 = Colors.TextWhite,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            ClearTextOnFocus = false,
            ZIndex = 22
        }, loginPage)
        AddCorner(box, 8)
        return box
    end

    local emailBox = field(0, "Owner email")
    local passBox = field(44, "")
    passBox.TextTransparency = 1 -- Roblox has no password box, so draw dots over it
    local mask = Create("TextLabel", {
        Position = passBox.Position,
        Size = passBox.Size,
        BackgroundTransparency = 1,
        Text = "Password",
        TextColor3 = Colors.TextMuted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        ZIndex = 23
    }, loginPage)
    passBox:GetPropertyChangedSignal("Text"):Connect(function()
        local n = #passBox.Text
        mask.Text = n == 0 and "Password" or string.rep("•", math.min(n, 40))
    end)

    local status = Create("TextLabel", {
        Position = UDim2.new(0, 0, 0, 132),
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Colors.TextMuted,
        TextWrapped = true,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        ZIndex = 22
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
        if email == "" or password == "" then status.Text = "Enter email and password." return end
        if not OWNERS[email] then
            passBox.Text = ""
            status.Text = "Not an owner account."
            return
        end

        busy, status.Text = true, "Checking..."
        local ok, err = pcall(function()
            local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. KEY,
                {email = email, password = password, returnSecureToken = true})
            token, uid, refresh, expires = d.idToken, d.localId, d.refreshToken, os.time() + 3500
            isOwner = true
            if writefile then writefile(SAVE, refresh) end
        end)
        passBox.Text = ""
        busy = false

        if not ok then
            status.Text = tostring(err):find("HTTP 400") and "Sign-in failed. Check email and password."
                or "Sign-in failed: " .. tostring(err):sub(-80)
            return
        end
        status.Text = ""
        setUnlocked(true)
        if not pcall(register) then say("Signed in, but registration failed. Check database rules.") end
        say("Owner panel unlocked")
    end

    makeActionButton(loginPage, "Sign in", UDim2.new(0, 0, 0, 90), UDim2.new(1, 0, 0, 34), signIn)
    passBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then signIn() end
    end)

    -- Buttons fill the command box, so you can type the username and press enter.
    local tools = {
        {";kick ", "Kick"}, {";warn ", "Warn"}, {";kill ", "Kill"},
        {";freeze ", "Freeze"}, {";unfreeze ", "Unfreeze"}, {";timeout ", "Timeout"},
        {";ban ", "Ban"}, {";unban ", "Unban"}, {";ranks", "Ranks"},
        {";createrank ", "Create Rank"}, {";perm ", "Rank Perms"}, {";assign ", "Assign Rank"},
    }
    for i, item in ipairs(tools) do
        local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
        makeActionButton(toolsPage, item[2],
            UDim2.new(col / 3, 2, 0, row * 40),
            UDim2.new(1 / 3, -5, 0, 34),
            function()
                if not unlocked then return end
                showPage("commands")
                commandBox.Text = item[1]
                commandBox:CaptureFocus()
            end)
    end

    makeActionButton(toolsPage, "Sign out", UDim2.new(0, 2, 0, 176), UDim2.new(1, -5, 0, 34), function()
        setUnlocked(false)
        token, uid, refresh, expires, isOwner = nil, nil, nil, 0, false
        if delfile and isfile and isfile(SAVE) then delfile(SAVE)
        elseif writefile then writefile(SAVE, "") end
        status.Text = "Signed out."
        pcall(register)
    end)

    local basePage = showPage
    showPage = function(name)
        basePage(name)
        OwnerPanel.Visible = name == "owner"
        if name == "owner" then
            CenterCol.Visible, RightCol.Visible = false, false
        end
    end

    TopIconBtn("👑", -144, function()
        showPage(OwnerPanel.Visible and "home" or "owner")
    end)
end

-- Reuse the existing plus pill for Commands and add one Settings shortcut.
AddBtn.Text = "⌘"
AddBtn.MouseButton1Click:Connect(function()
    showPage(CommandsPanel.Visible and "home" or "commands")
end)
TopIconBtn("⚙", -116, function()
    showPage(SettingsPanel.Visible and "home" or "settings")
end)

-- Start backend polling without creating or owning another UI.
task.spawn(function()
    if not pcall(register) then say("Command service: registration failed. Try ;login if required.") end
    pcall(db, "DELETE", "cmdInbox/" .. ID)
    say("Command service ready. Type ;help.")
    while ScreenGui.Parent do
        local ok, err = pcall(function()
            local ban = db("GET", "cmdBans/" .. ID)
            if ban and not isOwner and (ban["until"] == 0 or ban["until"] > os.time() * 1000) then
                ScreenGui:Destroy()
                setFrozen(false)
                me:Kick("Banned from this script: " .. tostring(ban.reason))
                return
            end
            for key, m in pairs(db("GET", "cmdInbox/" .. ID) or {}) do
                db("DELETE", "cmdInbox/" .. ID .. "/" .. key)
                local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
                if m.a == "kill" and hum then hum.Health = 0
                elseif m.a == "freeze" then setFrozen(true)
                elseif m.a == "unfreeze" then setFrozen(false)
                elseif m.a == "kick" then me:Kick(m.reason or "Kicked")
                elseif m.a == "warn" then say("WARNING: " .. (m.reason or "")) end
            end
        end)
        if not ok then warn("[Commands]", err) end
        task.wait(NoLagMode and 6 or 3)
    end
    setFrozen(false)
    for key in pairs(conns) do stop(key) end
    unfly()
    stopChocoBang(false)
end)

refreshSettingsText()

