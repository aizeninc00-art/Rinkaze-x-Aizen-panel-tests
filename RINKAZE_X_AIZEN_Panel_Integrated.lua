--// Rinkaze X AIZEN Panel — RINZEN Society Edition
--// Clean, modular, Delta-ready UI (zero dead controls, < 20 top-level locals)

local okMain, errMain = pcall(function()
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

	local me = Players.LocalPlayer
	local ParentGui = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
	if ParentGui:FindFirstChild("RinkazeXAizenPanel") then
		ParentGui:FindFirstChild("RinkazeXAizenPanel"):Destroy()
	end

	-- Shared state table (prevents hitting Luau 200-local limit)
	local S = {
		BASE_W = 660,
		BASE_H = 404,
		MINI_W = 660,
		MINI_H = 46,
		SIDEBAR_W = 54,
		TOPBAR_H = 44,
		NoLag = false,
		Floating = true,
		TopBarGif = true,
		PillScale = 1,
		WinScale = 1,
		Alive = true,
		Minimized = false,
		Frozen = false,
		FlySpeed = 50,
		UiConns = {},
		CmdConns = {},
		NavPills = {},
		Pages = {},
		NavButtons = {},
		TopFrames = {},
		HeroFrames = {},
		OldLight = nil,
		Token = nil,
		Uid = nil,
		Refresh = nil,
		Expires = 0,
		IsOwner = false,
		ChocoActive = false,
		ChocoTarget = nil,
		ChocoRender = nil,
		ChocoHeartbeat = nil,
		ChocoTrack = nil,
	}

	local C = {
		BG_Main     = Color3.fromRGB(15, 10, 23),
		BG_Sidebar  = Color3.fromRGB(20, 13, 31),
		BG_Card     = Color3.fromRGB(28, 18, 43),
		BG_CardDark = Color3.fromRGB(21, 13, 33),
		BG_Inner    = Color3.fromRGB(39, 26, 60),
		BG_Input    = Color3.fromRGB(19, 12, 30),
		Purple      = Color3.fromRGB(115, 51, 153),
		Accent      = Color3.fromRGB(155, 123, 255),
		AccentSoft  = Color3.fromRGB(178, 158, 255),
		Success     = Color3.fromRGB(96, 219, 156),
		Warning     = Color3.fromRGB(255, 200, 96),
		Danger      = Color3.fromRGB(255, 104, 120),
		TextWhite   = Color3.fromRGB(246, 243, 255),
		TextMuted   = Color3.fromRGB(190, 178, 222),
		TextDim     = Color3.fromRGB(132, 118, 166),
	}

	local function Track(conn)
		if conn then table.insert(S.UiConns, conn) end
		return conn
	end

	local function Create(class, props, parent)
		local inst = Instance.new(class)
		for k, v in pairs(props or {}) do inst[k] = v end
		if parent then inst.Parent = parent end
		return inst
	end

	local function Corner(p, r)
		return Create("UICorner", {CornerRadius = UDim.new(0, r or 10)}, p)
	end

	local function Pad(p, t, r, b, l)
		return Create("UIPadding", {
			PaddingTop = UDim.new(0, t or 0),
			PaddingRight = UDim.new(0, r or 0),
			PaddingBottom = UDim.new(0, b or 0),
			PaddingLeft = UDim.new(0, l or 0),
		}, p)
	end

	local function Grad(p, c1, c2, rot)
		return Create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, c1 or C.Purple),
				ColorSequenceKeypoint.new(1, c2 or C.Accent),
			}),
			Rotation = rot or 45
		}, p)
	end

	local function Glow(p, thick, transp, animated)
		local st = Create("UIStroke", {
			Thickness = thick or 1.2,
			Transparency = transp or 0.35,
			Color = Color3.fromRGB(255, 255, 255),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}, p)
		local g = Grad(st, C.Purple, C.Accent, 0)
		if animated then
			local conn
			conn = RunService.RenderStepped:Connect(function(dt)
				if not S.Alive or not st.Parent then
					if conn then conn:Disconnect() end
					return
				end
				if not S.NoLag then
					g.Rotation = (g.Rotation + dt * 32) % 360
				end
			end)
			Track(conn)
		end
		return st
	end

	local function Tween(obj, dur, props, style, dir)
		if not obj or not obj.Parent then return end
		local tw = TweenService:Create(
			obj,
			TweenInfo.new(dur, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
			props
		)
		tw:Play()
		return tw
	end

	local function Hover(btn, normalBg, hoverBg, sc)
		local u = btn:FindFirstChildOfClass("UIScale") or Create("UIScale", {Scale = 1}, btn)
		btn.MouseEnter:Connect(function()
			if S.NoLag then return end
			Tween(u, 0.14, {Scale = sc or 1.04})
			if hoverBg then Tween(btn, 0.14, {BackgroundColor3 = hoverBg}) end
		end)
		btn.MouseLeave:Connect(function()
			if S.NoLag then
				u.Scale = 1
				if normalBg then btn.BackgroundColor3 = normalBg end
				return
			end
			Tween(u, 0.14, {Scale = 1})
			if normalBg then Tween(btn, 0.14, {BackgroundColor3 = normalBg}) end
		end)
		btn.MouseButton1Down:Connect(function()
			if not S.NoLag then Tween(u, 0.07, {Scale = 0.95}) end
		end)
		btn.MouseButton1Up:Connect(function()
			if not S.NoLag then Tween(u, 0.12, {Scale = sc or 1.04}) end
		end)
	end

	local function Header(parent, title, sub)
		Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = title,
			Font = Enum.Font.GothamBlack,
			TextSize = 15,
			TextColor3 = C.TextWhite,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}, parent)
		Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14),
			Position = UDim2.new(0, 0, 0, 21),
			BackgroundTransparency = 1,
			Text = sub,
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextColor3 = C.TextDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}, parent)
	end

	local function Btn(parent, text, pos, size, bg, cb)
		local base = bg or C.BG_Card
		local b = Create("TextButton", {
			Position = pos,
			Size = size,
			BackgroundColor3 = base,
			Text = text,
			Font = Enum.Font.GothamSemibold,
			TextSize = 10,
			TextColor3 = C.TextWhite,
			TextWrapped = true,
			AutoButtonColor = false,
			ZIndex = 5
		}, parent)
		Corner(b, 9)
		Glow(b, 0.9, 0.62, false)
		Hover(b, base, C.Purple, 1.03)
		if cb then b.MouseButton1Click:Connect(cb) end
		return b
	end

	-- ScreenGui
	local Gui = Create("ScreenGui", {
		Name = "RinkazeXAizenPanel",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true
	}, ParentGui)

	-- Toast Notifications
	local ToastHolder = Create("Frame", {
		Name = "ToastHolder",
		Size = UDim2.new(0, 320, 0, 140),
		Position = UDim2.new(1, -18, 0, 18),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		ZIndex = 100
	}, Gui)
	Create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Top
	}, ToastHolder)

	local function Toast(title, body, col, dur)
		col = col or C.Accent
		dur = dur or 4.5
		local t = Create("Frame", {
			Size = UDim2.new(0, 300, 0, 58),
			BackgroundColor3 = C.BG_CardDark,
			BackgroundTransparency = 0.05,
			ClipsDescendants = true,
			ZIndex = 101
		}, ToastHolder)
		Corner(t, 12)
		Glow(t, 1.2, 0.25, false)
		Corner(Create("Frame", {
			Size = UDim2.new(0, 4, 1, -14),
			Position = UDim2.new(0, 8, 0, 7),
			BackgroundColor3 = col,
			ZIndex = 102
		}, t), 2)
		Create("TextLabel", {
			Size = UDim2.new(1, -28, 0, 18),
			Position = UDim2.new(0, 20, 0, 9),
			BackgroundTransparency = 1,
			Text = title,
			Font = Enum.Font.GothamBlack,
			TextSize = 11,
			TextColor3 = C.TextWhite,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 102
		}, t)
		Create("TextLabel", {
			Size = UDim2.new(1, -28, 0, 24),
			Position = UDim2.new(0, 20, 0, 27),
			BackgroundTransparency = 1,
			Text = body,
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextColor3 = C.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			ZIndex = 102
		}, t)
		local sc = Create("UIScale", {Scale = 0.9}, t)
		Tween(sc, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		task.delay(dur, function()
			if t and t.Parent then
				Tween(sc, 0.18, {Scale = 0.88})
				Tween(t, 0.18, {BackgroundTransparency = 1})
				task.wait(0.2)
				if t and t.Parent then t:Destroy() end
			end
		end)
	end

	local function Welcome()
		Toast("RINZEN SOCIETY", "You're now a member of RINZEN Society.", C.Accent, 5.5)
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = "Rinkaze X AIZEN Panel",
				Text = "You're now a member of RINZEN Society.",
				Duration = 5
			})
		end)
	end

	-- Main Window
	local Main = Create("Frame", {
		Name = "MainFrame",
		Size = UDim2.new(0, S.BASE_W, 0, S.BASE_H),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.BG_Main,
		BackgroundTransparency = 0.08,
		ClipsDescendants = true
	}, Gui)
	Corner(Main, 16)
	local MainStroke = Glow(Main, 1.6, 0.2, true)

	local BgWash = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.96,
		ZIndex = 0
	}, Main)
	Corner(BgWash, 16)
	Grad(BgWash, C.Purple, C.Accent, 135)

	local FitScale = Create("UIScale", {Scale = 0.9}, Main)
	local function UpdateScale()
		local vp = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		local rw = (vp.X - 24) / S.BASE_W
		local rh = (vp.Y - 24) / S.BASE_H
		local base = math.clamp(math.min(rw, rh, 1), 0.52, 1)
		if S.NoLag then
			FitScale.Scale = base * S.WinScale
		else
			Tween(FitScale, 0.28, {Scale = base * S.WinScale}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end
	UpdateScale()
	if workspace.CurrentCamera then
		Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale))
	end

	task.spawn(function()
		while S.Alive and Main.Parent do
			if not S.NoLag then
				Tween(MainStroke, 2, {Transparency = 0.08}, Enum.EasingStyle.Sine)
				task.wait(2)
				Tween(MainStroke, 2, {Transparency = 0.42}, Enum.EasingStyle.Sine)
				task.wait(2)
			else
				MainStroke.Transparency = 0.35
				task.wait(0.8)
			end
		end
	end)

	local function DestroyPanel()
		if not S.Alive then return end
		S.Alive = false
		for _, c in ipairs(S.UiConns) do pcall(function() c:Disconnect() end) end
		S.UiConns = {}
		Tween(FitScale, 0.16, {Scale = 0.72})
		task.wait(0.16)
		if Gui and Gui.Parent then Gui:Destroy() end
	end

	-- TopBar (with animated GIF background bar)
	local TopBar = Create("Frame", {
		Name = "TopBar",
		Size = UDim2.new(1, -S.SIDEBAR_W, 0, S.TOPBAR_H),
		Position = UDim2.new(0, S.SIDEBAR_W, 0, 0),
		BackgroundColor3 = C.BG_Sidebar,
		BackgroundTransparency = 0.45,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 10
	}, Main)

	local topBarGif = Create("Frame", {
		Name = "TopBarGifContainer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 10
	}, TopBar)

	local topOverlay = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.BG_Main,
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
	}, topOverlay)

	-- Safe dragging (single connection)
	do
		local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
		Track(TopBar.InputBegan:Connect(function(input)
			if not S.Floating then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = Main.Position
				local ec
				ec = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if ec then ec:Disconnect() end
					end
				end)
			end
		end))
		Track(TopBar.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end))
		Track(UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging and S.Floating then
				local d = input.Position - dragStart
				Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end))
	end

	Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = C.Accent,
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		ZIndex = 11
	}, TopBar)

	Create("TextLabel", {
		Size = UDim2.new(0, 260, 0, 18),
		Position = UDim2.new(0, 14, 0, 7),
		BackgroundTransparency = 1,
		Text = "Rinkaze X AIZEN Panel",
		Font = Enum.Font.GothamBlack,
		TextSize = 13,
		TextColor3 = C.TextWhite,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12
	}, TopBar)

	Create("TextLabel", {
		Size = UDim2.new(0, 260, 0, 14),
		Position = UDim2.new(0, 14, 0, 24),
		BackgroundTransparency = 1,
		Text = "RINZEN Society  •  " .. me.Name,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = C.TextMuted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12
	}, TopBar)

	local PageBadge = Create("Frame", {
		Size = UDim2.new(0, 92, 0, 22),
		Position = UDim2.new(1, -78, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = C.BG_Inner,
		BackgroundTransparency = 0.2,
		ZIndex = 12
	}, TopBar)
	Corner(PageBadge, 11)
	Glow(PageBadge, 0.9, 0.6, false)
	local PageBadgeLabel = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "HOME",
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = C.AccentSoft,
		ZIndex = 13
	}, PageBadge)

	local PageContainer = Create("Frame", {
		Name = "PageContainer",
		Size = UDim2.new(1, -S.SIDEBAR_W, 1, -S.TOPBAR_H),
		Position = UDim2.new(0, S.SIDEBAR_W, 0, S.TOPBAR_H),
		BackgroundTransparency = 1,
		ZIndex = 2
	}, Main)

	local function TopBtn(txt, xOff, hoverCol, cb)
		local b = Create("TextButton", {
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(1, xOff, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = C.BG_Card,
			BackgroundTransparency = 0.15,
			Text = txt,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = C.TextWhite,
			AutoButtonColor = false,
			ZIndex = 13
		}, TopBar)
		Corner(b, 8)
		Glow(b, 1, 0.65, false)
		Hover(b, C.BG_Card, hoverCol or C.Purple, 1.08)
		if cb then b.MouseButton1Click:Connect(cb) end
		return b
	end

	TopBtn("X", -10, C.Danger, DestroyPanel)
	TopBtn("-", -42, C.Purple, function()
		S.Minimized = not S.Minimized
		PageContainer.Visible = not S.Minimized
		Tween(Main, 0.25, {Size = S.Minimized and UDim2.new(0, S.MINI_W, 0, S.MINI_H) or UDim2.new(0, S.BASE_W, 0, S.BASE_H)})
	end)

	-- Sidebar
	local Sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, S.SIDEBAR_W, 1, 0),
		BackgroundColor3 = C.BG_Sidebar,
		BackgroundTransparency = 0.2,
		ZIndex = 10
	}, Main)
	Create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(1, -1, 0, 0),
		BackgroundColor3 = C.Accent,
		BackgroundTransparency = 0.85,
		BorderSizePixel = 0,
		ZIndex = 11
	}, Sidebar)

	local BrandBtn = Create("TextButton", {
		Size = UDim2.new(0, 34, 0, 34),
		Position = UDim2.new(0.5, 0, 0, 10),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = C.BG_Inner,
		Text = "R",
		Font = Enum.Font.GothamBlack,
		TextSize = 16,
		TextColor3 = C.TextWhite,
		AutoButtonColor = false,
		ZIndex = 12
	}, Sidebar)
	Corner(BrandBtn, 10)
	Glow(BrandBtn, 1.3, 0.2, true)
	Hover(BrandBtn, C.BG_Inner, C.Purple, 1.08)

	local function MakePage(name)
		local p = Create("Frame", {
			Name = name .. "Page",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 3
		}, PageContainer)
		Pad(p, 12, 14, 12, 14)
		S.Pages[name] = p
		return p
	end

	local HomePage     = MakePage("home")
	local CommandsPage = MakePage("commands")
	local SelfPage     = MakePage("self")
	local SettingsPage = MakePage("settings")
	local OwnerPage    = MakePage("owner")

	local function ShowPage(name)
		if S.Minimized then
			S.Minimized = false
			PageContainer.Visible = true
			Tween(Main, 0.25, {Size = UDim2.new(0, S.BASE_W, 0, S.BASE_H)})
		end
		for pName, frame in pairs(S.Pages) do frame.Visible = (pName == name) end
		for nName, info in pairs(S.NavButtons) do
			local active = (nName == name)
			info.Indicator.Visible = active
			if S.NoLag then
				info.Btn.BackgroundColor3 = active and C.Purple or C.BG_Card
				info.Btn.BackgroundTransparency = active and 0 or 0.7
				info.Btn.TextColor3 = active and C.TextWhite or C.TextMuted
			else
				Tween(info.Btn, 0.16, {
					BackgroundColor3 = active and C.Purple or C.BG_Card,
					BackgroundTransparency = active and 0 or 0.7,
					TextColor3 = active and C.TextWhite or C.TextMuted
				})
			end
		end
		PageBadgeLabel.Text = string.upper(name)
	end

	for _, def in ipairs({
		{Id = "home",     Icon = "H", Y = 62},
		{Id = "commands", Icon = ">_", Y = 108},
		{Id = "self",     Icon = "P", Y = 154},
		{Id = "settings", Icon = "S", Y = 200},
		{Id = "owner",    Icon = "O", Y = -44, Bottom = true},
	}) do
		local holder = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			Position = def.Bottom and UDim2.new(0.5, 0, 1, def.Y) or UDim2.new(0.5, 0, 0, def.Y),
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			ZIndex = 12
		}, Sidebar)
		local ind = Create("Frame", {
			Size = UDim2.new(0, 3, 0, 18),
			Position = UDim2.new(0, 2, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = C.Accent,
			Visible = false,
			ZIndex = 13
		}, holder)
		Corner(ind, 2)
		local b = Create("TextButton", {
			Size = UDim2.new(0, 34, 0, 34),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = C.BG_Card,
			BackgroundTransparency = 0.7,
			Text = def.Icon,
			Font = Enum.Font.GothamBlack,
			TextSize = 12,
			TextColor3 = C.TextMuted,
			AutoButtonColor = false,
			ZIndex = 13
		}, holder)
		Corner(b, 10)
		Hover(b, nil, nil, 1.08)
		b.MouseButton1Click:Connect(function() ShowPage(def.Id) end)
		S.NavButtons[def.Id] = {Btn = b, Indicator = ind}
		table.insert(S.NavPills, b)
	end

	BrandBtn.MouseButton1Click:Connect(function()
		ShowPage("home")
		Welcome()
	end)

	-- Shared references between UI & engine
	local say, executeCommand, commandBox, heroGif, statusLbl

	-- 1. HOME PAGE
	do
		local Hero = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 152),
			BackgroundColor3 = C.BG_CardDark,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 3
		}, HomePage)
		Corner(Hero, 14)
		Glow(Hero, 1.3, 0.25, true)

		heroGif = Create("Frame", {
			Size = UDim2.new(0.52, 0, 1, 0),
			Position = UDim2.new(0.48, 0, 0, 0),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 3
		}, Hero)
		Corner(heroGif, 14)

		local ov = Create("Frame", {
			Size = UDim2.new(0.62, 0, 1, 0),
			BackgroundColor3 = C.BG_CardDark,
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
		}, ov)

		statusLbl = Create("TextLabel", {
			Size = UDim2.new(0.46, -12, 0, 16),
			Position = UDim2.new(0.54, 0, 1, -22),
			BackgroundTransparency = 1,
			TextColor3 = C.TextMuted,
			TextStrokeTransparency = 0.4,
			Font = Enum.Font.GothamMedium,
			TextSize = 9,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "Loading GIF frames...",
			ZIndex = 6
		}, Hero)

		local badge = Create("Frame", {
			Size = UDim2.new(0, 114, 0, 20),
			Position = UDim2.new(0, 16, 0, 16),
			BackgroundColor3 = C.Purple,
			ZIndex = 6
		}, Hero)
		Corner(badge, 10)
		Grad(badge, C.Purple, C.Accent, 0)
		Create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "* RINZEN SOCIETY",
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = C.TextWhite,
			ZIndex = 7
		}, badge)

		Create("TextLabel", {
			Size = UDim2.new(0, 290, 0, 28),
			Position = UDim2.new(0, 16, 0, 44),
			BackgroundTransparency = 1,
			Text = "Rinkaze X AIZEN",
			Font = Enum.Font.GothamBlack,
			TextSize = 22,
			TextColor3 = C.TextWhite,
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
			TextColor3 = C.TextMuted,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 6
		}, Hero)

		Btn(Hero, "Open Commands", UDim2.new(0, 16, 1, -38), UDim2.new(0, 124, 0, 26), C.Purple, function()
			ShowPage("commands")
		end).ZIndex = 6
		Btn(Hero, "Player Tools", UDim2.new(0, 148, 1, -38), UDim2.new(0, 108, 0, 26), C.BG_Inner, function()
			ShowPage("self")
		end).ZIndex = 6

		local StatsRow = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 72),
			Position = UDim2.new(0, 0, 0, 164),
			BackgroundTransparency = 1,
			ZIndex = 3
		}, HomePage)

		local function Stat(idx, lbl, init)
			local card = Create("Frame", {
				Size = UDim2.new(0.25, -7, 1, 0),
				Position = UDim2.new((idx - 1) * 0.25, (idx - 1) * 2.3, 0, 0),
				BackgroundColor3 = C.BG_Card,
				BackgroundTransparency = 0.15,
				ZIndex = 4
			}, StatsRow)
			Corner(card, 12)
			Glow(card, 1, 0.55, false)
			Create("TextLabel", {
				Size = UDim2.new(1, -16, 0, 14),
				Position = UDim2.new(0, 10, 0, 12),
				BackgroundTransparency = 1,
				Text = lbl,
				Font = Enum.Font.GothamBold,
				TextSize = 9,
				TextColor3 = C.TextDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5
			}, card)
			return Create("TextLabel", {
				Size = UDim2.new(1, -16, 0, 26),
				Position = UDim2.new(0, 10, 0, 28),
				BackgroundTransparency = 1,
				Text = init,
				Font = Enum.Font.GothamBlack,
				TextSize = 15,
				TextColor3 = C.TextWhite,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5
			}, card)
		end

		local sFps = Stat(1, "LIVE FPS", "--")
		local sPing = Stat(2, "PING", "-- ms")
		local sPlayers = Stat(3, "SERVER PLAYERS", tostring(#Players:GetPlayers()))
		local sTime = Stat(4, "SESSION TIME", "00:00")

		local ServerCard = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 88),
			Position = UDim2.new(0, 0, 0, 248),
			BackgroundColor3 = C.BG_Card,
			BackgroundTransparency = 0.15,
			ZIndex = 3
		}, HomePage)
		Corner(ServerCard, 12)
		Glow(ServerCard, 1, 0.5, false)
		Create("TextLabel", {
			Size = UDim2.new(1, -24, 0, 18),
			Position = UDim2.new(0, 14, 0, 10),
			BackgroundTransparency = 1,
			Text = "Quick Utilities",
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = C.TextWhite,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}, ServerCard)
		Create("TextLabel", {
			Size = UDim2.new(1, -24, 0, 14),
			Position = UDim2.new(0, 14, 0, 28),
			BackgroundTransparency = 1,
			Text = "Place ID: " .. tostring(game.PlaceId) .. "  •  Status: Active",
			Font = Enum.Font.Gotham,
			TextSize = 10,
			TextColor3 = C.TextDim,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}, ServerCard)

		Btn(ServerCard, "Rejoin Server", UDim2.new(0, 14, 0, 48), UDim2.new(0.25, -14, 0, 28), C.BG_Inner, function()
			executeCommand(";rejoin")
		end)
		Btn(ServerCard, "Small Server", UDim2.new(0.25, 4, 0, 48), UDim2.new(0.25, -14, 0, 28), C.BG_Inner, function()
			executeCommand(";smallserver")
		end)
		Btn(ServerCard, "Copy Job ID", UDim2.new(0.50, 4, 0, 48), UDim2.new(0.25, -14, 0, 28), C.BG_Inner, function()
			if typeof(setclipboard) == "function" then
				setclipboard(tostring(game.JobId))
				Toast("COPIED", "Server Job ID copied.", C.Success, 3)
			else
				Toast("UNAVAILABLE", "Clipboard not supported here.", C.Warning, 3)
			end
		end)
		Btn(ServerCard, "Welcome Toast", UDim2.new(0.75, 4, 0, 48), UDim2.new(0.25, -18, 0, 28), C.Purple, Welcome)

		local t0, frames, accum = os.clock(), 0, 0
		Track(RunService.RenderStepped:Connect(function(dt)
			if not S.Alive then return end
			frames = frames + 1
			accum = accum + dt
			if accum >= 0.5 then
				sFps.Text = tostring(math.floor((frames / accum) + 0.5))
				frames, accum = 0, 0
			end
		end))
		task.spawn(function()
			while S.Alive and Gui.Parent do
				local el = math.floor(os.clock() - t0)
				sTime.Text = string.format("%02d:%02d", math.floor(el / 60), el % 60)
				sPlayers.Text = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
				local ok, ping = pcall(function()
					return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
				end)
				sPing.Text = (ok and ping) and (tostring(ping) .. " ms") or "-- ms"
				task.wait(1)
			end
		end)
	end

	-- 2. COMMANDS PAGE
	do
		Header(CommandsPage, "Command Center", "Type a command and press Enter, or tap a quick action below.")
		local Out = Create("ScrollingFrame", {
			Position = UDim2.new(0, 0, 0, 44),
			Size = UDim2.new(1, 0, 0, 152),
			BackgroundColor3 = C.BG_CardDark,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = C.Accent,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 4
		}, CommandsPage)
		Corner(Out, 10)
		Glow(Out, 1, 0.55, false)
		Pad(Out, 8, 10, 8, 10)
		Create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}, Out)

		local logIdx = 0
		say = function(msg, col)
			logIdx = logIdx + 1
			Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Text = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg)),
				Font = Enum.Font.Code,
				TextSize = 10,
				TextColor3 = col or C.TextWhite,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				LayoutOrder = logIdx,
				ZIndex = 5
			}, Out)
			if #Out:GetChildren() > 64 then
				for _, ch in ipairs(Out:GetChildren()) do
					if ch:IsA("TextLabel") then ch:Destroy(); break end
				end
			end
			task.defer(function()
				if Out and Out.Parent then
					Out.CanvasPosition = Vector2.new(0, Out.AbsoluteCanvasSize.Y)
				end
			end)
		end

		commandBox = Create("TextBox", {
			Position = UDim2.new(0, 0, 0, 206),
			Size = UDim2.new(1, -86, 0, 32),
			BackgroundColor3 = C.BG_Input,
			Text = "",
			PlaceholderText = "Type ;help or any command...",
			PlaceholderColor3 = C.TextDim,
			TextColor3 = C.TextWhite,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 5
		}, CommandsPage)
		Corner(commandBox, 9)
		Glow(commandBox, 1, 0.45, false)
		Pad(commandBox, 0, 10, 0, 10)

		Btn(CommandsPage, "Run", UDim2.new(1, -78, 0, 206), UDim2.new(0, 78, 0, 32), C.Purple, function()
			local t = commandBox.Text
			if t == "" then return end
			commandBox.Text = ""
			executeCommand(t)
		end)
		commandBox.FocusLost:Connect(function(enter)
			if not enter or commandBox.Text == "" then return end
			local t = commandBox.Text
			commandBox.Text = ""
			executeCommand(t)
		end)

		local qGrid = Create("Frame", {
			Position = UDim2.new(0, 0, 0, 248),
			Size = UDim2.new(1, 0, 0, 76),
			BackgroundTransparency = 1,
			ZIndex = 4
		}, CommandsPage)
		for i, item in ipairs({
			{";help", "Help"}, {";fly", "Fly"}, {";unfly", "Stop Fly"},
			{";noclip", "Noclip"}, {";clip", "Clip"}, {";infjump", "Inf Jump"},
			{";esp", "ESP On"}, {";unesp", "ESP Off"}, {";fullbright", "Fullbright"},
			{";unfullbright", "Reset Light"},
		}) do
			local col, row = (i - 1) % 5, math.floor((i - 1) / 5)
			Btn(qGrid, item[2], UDim2.new(col * 0.2, 2, 0, row * 38), UDim2.new(0.2, -5, 0, 32), C.BG_Card, function()
				executeCommand(item[1])
			end)
		end
	end

	-- 3. PLAYER TOOLS PAGE
	do
		Header(SelfPage, "Player Tools", "Direct toggles and instant actions for your own character.")
		local grid = Create("Frame", {
			Position = UDim2.new(0, 0, 0, 44),
			Size = UDim2.new(1, 0, 0, 178),
			BackgroundTransparency = 1,
			ZIndex = 4
		}, SelfPage)
		for i, def in ipairs({
			{"Fly ON", ";fly"}, {"Fly OFF", ";unfly"}, {"Noclip ON", ";noclip"}, {"Clip (Reset)", ";clip"},
			{"Inf Jump ON", ";infjump"}, {"Inf Jump OFF", ";uninfjump"}, {"ESP ON", ";esp"}, {"ESP OFF", ";unesp"},
			{"Fullbright", ";fullbright"}, {"Normal Light", ";unfullbright"}, {"Spin ON", ";spin 10"}, {"Spin OFF", ";unspin"},
			{"Sit", ";sit"}, {"Reset Char", ";reset"}, {"Stop Orbit", ";unorbit"}, {"Stop Choco", ";unchocobang"},
		}) do
			local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
			Btn(grid, def[1], UDim2.new(col * 0.25, 2, 0, row * 44), UDim2.new(0.25, -6, 0, 36), C.BG_Card, function()
				executeCommand(def[2])
			end)
		end

		local card = Create("Frame", {
			Position = UDim2.new(0, 0, 0, 232),
			Size = UDim2.new(1, 0, 0, 96),
			BackgroundColor3 = C.BG_Card,
			BackgroundTransparency = 0.15,
			ZIndex = 4
		}, SelfPage)
		Corner(card, 12)
		Glow(card, 1, 0.55, false)

		local function Row(y, lbl, ph, btxt, fn)
			Create("TextLabel", {
				Position = UDim2.new(0, 12, 0, y),
				Size = UDim2.new(0, 90, 0, 24),
				BackgroundTransparency = 1,
				Text = lbl,
				Font = Enum.Font.GothamSemibold,
				TextSize = 10,
				TextColor3 = C.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 5
			}, card)
			local box = Create("TextBox", {
				Position = UDim2.new(0, 108, 0, y),
				Size = UDim2.new(1, -206, 0, 24),
				BackgroundColor3 = C.BG_Input,
				Text = "",
				PlaceholderText = ph,
				PlaceholderColor3 = C.TextDim,
				TextColor3 = C.TextWhite,
				Font = Enum.Font.Gotham,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				ZIndex = 5
			}, card)
			Corner(box, 7)
			Pad(box, 0, 8, 0, 8)
			Btn(card, btxt, UDim2.new(1, -90, 0, y), UDim2.new(0, 78, 0, 24), C.Purple, function() fn(box.Text) end)
		end
		Row(10, "Walk / Fly", "Speed number (e.g. 50)", "Set Speed", function(v)
			local n = tonumber(v) or 50
			executeCommand(";speed " .. tostring(n))
			executeCommand(";flyspeed " .. tostring(n))
		end)
		Row(38, "Jump Power", "Jump value (e.g. 80)", "Set Jump", function(v)
			executeCommand(";jump " .. tostring(tonumber(v) or 50))
		end)
		Row(66, "Go to Player", "Username", "Teleport", function(v)
			if v ~= "" then executeCommand(";goto " .. v) end
		end)
	end

	-- 4. SETTINGS PAGE
	do
		Header(SettingsPage, "Interface Settings", "Customize scale, performance, and dragging. Applies instantly.")
		local st = Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 44),
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = "",
			TextColor3 = C.AccentSoft,
			Font = Enum.Font.GothamSemibold,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 4
		}, SettingsPage)

		local function refresh()
			st.Text = string.format(
				"Window: %d%%   •   Icons: %d%%   •   No-Lag: %s   •   Drag: %s   •   Top GIF: %s",
				math.floor(S.WinScale * 100 + 0.5),
				math.floor(S.PillScale * 100 + 0.5),
				S.NoLag and "ON" or "OFF",
				S.Floating and "ON" or "OFF",
				S.TopBarGif and "ON" or "OFF"
			)
		end

		local function applyPills()
			for _, b in ipairs(S.NavPills) do
				b.Size = UDim2.fromOffset(34 * S.PillScale, 34 * S.PillScale)
			end
		end

		local card = Create("Frame", {
			Position = UDim2.new(0, 0, 0, 74),
			Size = UDim2.new(1, 0, 0, 248),
			BackgroundColor3 = C.BG_Card,
			BackgroundTransparency = 0.15,
			ZIndex = 4
		}, SettingsPage)
		Corner(card, 12)
		Glow(card, 1, 0.55, false)

		Btn(card, "Window Scale -", UDim2.new(0, 14, 0, 16), UDim2.new(0.5, -20, 0, 36), C.BG_Inner, function()
			S.WinScale = math.clamp(S.WinScale - 0.05, 0.65, 1.15); UpdateScale(); refresh()
		end)
		Btn(card, "Window Scale +", UDim2.new(0.5, 6, 0, 16), UDim2.new(0.5, -20, 0, 36), C.BG_Inner, function()
			S.WinScale = math.clamp(S.WinScale + 0.05, 0.65, 1.15); UpdateScale(); refresh()
		end)
		Btn(card, "Sidebar Icons -", UDim2.new(0, 14, 0, 62), UDim2.new(0.5, -20, 0, 36), C.BG_Inner, function()
			S.PillScale = math.clamp(S.PillScale - 0.1, 0.7, 1.25); applyPills(); refresh()
		end)
		Btn(card, "Sidebar Icons +", UDim2.new(0.5, 6, 0, 62), UDim2.new(0.5, -20, 0, 36), C.BG_Inner, function()
			S.PillScale = math.clamp(S.PillScale + 0.1, 0.7, 1.25); applyPills(); refresh()
		end)
		Btn(card, "Toggle No-Lag Mode", UDim2.new(0, 14, 0, 108), UDim2.new(0.5, -20, 0, 36), C.Purple, function()
			S.NoLag = not S.NoLag
			if S.NoLag then
				for _, o in ipairs(heroGif:GetChildren()) do
					if o:IsA("ImageLabel") then o.Visible = (o.Name == "Frame_1") end
				end
				MainStroke.Transparency = 0.35
			end
			refresh()
			Toast("PERFORMANCE", S.NoLag and "No-Lag mode enabled." or "Animations restored.", C.Accent, 2.5)
		end)
		Btn(card, "Toggle Window Drag", UDim2.new(0.5, 6, 0, 108), UDim2.new(0.5, -20, 0, 36), C.BG_Inner, function()
			S.Floating = not S.Floating
			refresh()
		end)
		Btn(card, "Toggle Top Bar GIF", UDim2.new(0, 14, 0, 154), UDim2.new(1, -28, 0, 34), C.BG_Inner, function()
			S.TopBarGif = not S.TopBarGif
			topBarGif.Visible = S.TopBarGif and (#S.TopFrames > 0)
			refresh()
			Toast("BACKGROUND BAR", S.TopBarGif and "Top bar GIF enabled." or "Top bar GIF hidden.", C.Accent, 2.5)
		end)
		Btn(card, "Show RINZEN Welcome", UDim2.new(0, 14, 0, 198), UDim2.new(0.5, -20, 0, 36), C.BG_Inner, Welcome)
		Btn(card, "Close & Unload Panel", UDim2.new(0.5, 6, 0, 198), UDim2.new(0.5, -20, 0, 36), C.Danger, DestroyPanel)
		refresh()
	end

	-- Shared Animated GIF Loader (TopBar background bar + Hero card)
	task.spawn(function()
		local totalFrames, fps = 47, 30
		local folder, prefix, ext = "nox_frames", "1000365741_", "png"
		local rawBase = "https://raw.githubusercontent.com/aizeninc00-art/GIF-FRAMES/main/"
		local apiUrl = "https://api.github.com/repos/aizeninc00-art/GIF-FRAMES/contents"

		if typeof(makefolder) == "function" and typeof(isfolder) == "function" then
			if not isfolder(folder) then pcall(makefolder, folder) end
		end

		local function validFile(p)
			if typeof(isfile) ~= "function" or not isfile(p) then return false end
			local ok, d = pcall(readfile, p)
			return ok and type(d) == "string" and #d > 100
		end

		local function dl(url, p)
			if validFile(p) then return true end
			for _ = 1, 3 do
				local ok, d = pcall(function() return game:HttpGet(url) end)
				if ok and type(d) == "string" and #d > 100 and typeof(writefile) == "function" then
					pcall(writefile, p, d)
					return true
				end
				task.wait(0.12)
			end
			return false
		end

		local function entriesFromApi()
			local ok, body = pcall(function() return game:HttpGet(apiUrl) end)
			if not ok or type(body) ~= "string" then return nil end
			local dok, items = pcall(function() return HttpService:JSONDecode(body) end)
			if not dok or type(items) ~= "table" then return nil end
			local list = {}
			for _, it in ipairs(items) do
				if type(it) == "table" and it.type == "file" and type(it.name) == "string" and type(it.download_url) == "string" then
					local lw = it.name:lower()
					if lw:match("%.png$") or lw:match("%.jpg$") or lw:match("%.jpeg$") or lw:match("%.webp$") then
						table.insert(list, {name = it.name, url = it.download_url, path = folder .. "/" .. it.name})
					end
				end
			end
			table.sort(list, function(a, b) return a.name < b.name end)
			return #list > 0 and list or nil
		end

		local entries = {}
		for i = 1, totalFrames do
			local fn = prefix .. string.format("%03d", i) .. "." .. ext
			local lp = folder .. "/" .. fn
			if validFile(lp) then table.insert(entries, {name = fn, url = rawBase .. fn, path = lp}) end
		end
		if #entries < 10 then
			entries = entriesFromApi() or {}
			if #entries == 0 then
				for i = 1, totalFrames do
					local fn = prefix .. string.format("%03d", i) .. "." .. ext
					table.insert(entries, {name = fn, url = rawBase .. fn, path = folder .. "/" .. fn})
				end
			end
		end

		for idx, e in ipairs(entries) do
			if not S.Alive then return end
			if not validFile(e.path) then
				statusLbl.Text = "Loading GIF " .. idx .. "/" .. #entries
				dl(e.url, e.path)
			end
		end
		if not S.Alive then return end

		local assets = {}
		for _, e in ipairs(entries) do
			if validFile(e.path) and typeof(getcustomasset) == "function" then
				local ok, a = pcall(getcustomasset, e.path)
				if ok and a then table.insert(assets, a) end
			end
		end
		if #assets == 0 then
			statusLbl.Text = "GIF offline"
			return
		end

		pcall(function() ContentProvider:PreloadAsync(assets) end)
		if not S.Alive then return end

		for idx, id in ipairs(assets) do
			local h = Create("ImageLabel", {
				Name = "Frame_" .. idx,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Crop,
				Image = id,
				Visible = (idx == 1),
				ZIndex = 3
			}, heroGif)
			Corner(h, 14)
			table.insert(S.HeroFrames, h)

			local t = Create("ImageLabel", {
				Name = "TopFrame_" .. idx,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ImageTransparency = 0.15,
				ScaleType = Enum.ScaleType.Crop,
				Image = id,
				Visible = (idx == 1),
				ZIndex = 10
			}, topBarGif)
			table.insert(S.TopFrames, t)
		end

		statusLbl.Visible = false
		heroGif.Visible = true
		topBarGif.Visible = S.TopBarGif

		local interval, acc, cur = 1 / fps, 0, 1
		Track(RunService.RenderStepped:Connect(function(dt)
			if not S.Alive or #S.HeroFrames == 0 or S.NoLag then return end
			acc = acc + dt
			if acc >= interval then
				acc = acc % interval
				local prev = cur
				cur = (cur % #S.HeroFrames) + 1
				if heroGif.Parent then
					S.HeroFrames[cur].Visible = true
					if prev ~= cur then S.HeroFrames[prev].Visible = false end
				end
				if S.TopBarGif and topBarGif.Parent then
					S.TopFrames[cur].Visible = true
					if prev ~= cur then S.TopFrames[prev].Visible = false end
				end
			end
		end))
	end)

	-- COMMAND ENGINE & FIREBASE BACKEND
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
			Body = body and (form and body or HttpService:JSONEncode(body)) or nil,
		})
		assert(res and res.StatusCode == 200, "HTTP " .. tostring(res and res.StatusCode or "ERR"))
		return HttpService:JSONDecode(res.Body)
	end

	if typeof(isfile) == "function" and isfile(SAVE) then
		local ok, rf = pcall(readfile, SAVE)
		if ok and rf ~= "" then S.Refresh = rf end
	end

	local function auth()
		if S.Token and os.time() < S.Expires then return S.Token end
		if S.Refresh then
			local d = call("POST", "https://securetoken.googleapis.com/v1/token?key=" .. KEY,
				"grant_type=refresh_token&refresh_token=" .. S.Refresh, true)
			S.Token, S.Uid, S.Refresh = d.id_token, d.user_id, d.refresh_token
		else
			local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" .. KEY,
				{returnSecureToken = true})
			S.Token, S.Uid, S.Refresh = d.idToken, d.localId, d.refreshToken
		end
		S.Expires = os.time() + 3500
		if typeof(writefile) == "function" then pcall(writefile, SAVE, S.Refresh) end
		return S.Token
	end

	local function db(method, path, body)
		return call(method, DB .. "/" .. path .. ".json?auth=" .. auth(), body)
	end

	local function register()
		local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=" .. KEY, {idToken = auth()})
		local u = d and d.users and d.users[1]
		S.IsOwner = (u and OWNERS[u.email] == true) or false
		db("PUT", "cmdUsers/" .. ID, {uid = S.Uid, name = me.Name, owner = S.IsOwner or nil})
	end

	local function userId(name)
		assert(name and name ~= "", "give a username")
		return tostring(Players:GetUserIdFromNameAsync((name:gsub("@", ""))))
	end
	local function humanoid() return me.Character and me.Character:FindFirstChildOfClass("Humanoid") end
	local function rootOf(p) return p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") end
	local function player(name) return assert(Players:GetPlayerByUserId(tonumber(userId(name))), "they aren't in this server") end
	local function stopConn(k) if S.CmdConns[k] then S.CmdConns[k]:Disconnect(); S.CmdConns[k] = nil end end
	local function setFrozen(on)
		S.Frozen = on
		local r = rootOf(me)
		if r then r.Anchored = on end
	end

	local function stopChoco(reset)
		S.ChocoActive, S.ChocoTarget = false, nil
		if S.ChocoRender then S.ChocoRender:Disconnect(); S.ChocoRender = nil end
		if S.ChocoHeartbeat then S.ChocoHeartbeat:Disconnect(); S.ChocoHeartbeat = nil end
		if S.ChocoTrack then S.ChocoTrack:Stop(); S.ChocoTrack = nil end
		local h, r = humanoid(), rootOf(me)
		if h then h.Sit = false; h:ChangeState(Enum.HumanoidStateType.GettingUp) end
		if r then
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			if reset then r.CFrame = r.CFrame + Vector3.new(0, 3, 0) end
		end
	end

	local function updateChoco()
		if not S.ChocoActive or not S.ChocoTarget or not S.ChocoTarget.Parent or not S.ChocoTarget.Character then
			stopChoco(false); return false
		end
		local th, r, h = S.ChocoTarget.Character:FindFirstChild("Head"), rootOf(me), humanoid()
		if not th or not r or not h then stopChoco(false); return false end
		h.Sit = true
		if not S.ChocoTrack then
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://105919095840646"
			S.ChocoTrack = h:LoadAnimation(a)
			S.ChocoTrack.Looped = true
		end
		if not S.ChocoTrack.IsPlaying then S.ChocoTrack:Play(0.02) end
		local pred = th.Position + th.AssemblyLinearVelocity * 0.08
		local _, yRot = th.CFrame:ToOrientation()
		local cf = CFrame.new(pred) * CFrame.Angles(0, yRot, 0) * CFrame.new(0, 1.8, 0)
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = cf
		if me.Character then pcall(function() me.Character:PivotTo(cf) end) end
		return true
	end

	local function unfly()
		stopConn("fly")
		local r, h = rootOf(me), humanoid()
		if r then r.Anchored = S.Frozen end
		if h then h.PlatformStand = false end
	end

	local function clearEsp()
		for _, p in ipairs(Players:GetPlayers()) do
			local h = p.Character and p.Character:FindFirstChild("CmdEsp")
			if h then h:Destroy() end
		end
	end

	local function selfCmd(c, arg)
		local hum = humanoid()
		if c == "speed" or c == "walkspeed" then
			assert(hum, "no character"); hum.WalkSpeed = tonumber(arg) or 16
		elseif c == "jump" then
			assert(hum, "no character"); hum.UseJumpPower = true; hum.JumpPower = tonumber(arg) or 50
		elseif c == "fly" then
			S.FlySpeed = tonumber(arg) or S.FlySpeed
			unfly()
			S.CmdConns.fly = RunService.Heartbeat:Connect(function(dt)
				local r, h, cam = rootOf(me), humanoid(), workspace.CurrentCamera
				if S.Frozen or not (r and h and cam) then return end
				r.Anchored, h.PlatformStand = true, true
				local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
				local flat = Vector3.new(look.X, 0, look.Z)
				if flat.Magnitude < 0.01 then return end
				local mv = look * h.MoveDirection:Dot(flat.Unit) + right * h.MoveDirection:Dot(right)
				local pos = r.Position + mv * S.FlySpeed * dt
				r.CFrame = CFrame.lookAt(pos, pos + flat)
			end)
		elseif c == "flyspeed" then S.FlySpeed = tonumber(arg) or 50
		elseif c == "resetspeed" then if hum then hum.WalkSpeed = 16 end; S.FlySpeed = 50
		elseif c == "unfly" then unfly()
		elseif c == "spin" then
			stopConn("spin")
			local sp = tonumber(arg) or 10
			S.CmdConns.spin = RunService.Heartbeat:Connect(function(dt)
				local r = rootOf(me)
				if r and not S.Frozen then r.CFrame = r.CFrame * CFrame.Angles(0, sp * dt, 0) end
			end)
		elseif c == "unspin" then stopConn("spin")
		elseif c == "orbit" then
			local target, angle = player(arg), 0
			assert(target ~= me, "pick another player")
			stopConn("orbit")
			S.CmdConns.orbit = RunService.Heartbeat:Connect(function(dt)
				local mine, theirs = rootOf(me), rootOf(target)
				if S.Frozen or not (mine and theirs) then return end
				angle = angle + dt * 2
				local pos = theirs.Position + Vector3.new(math.cos(angle) * 8, 0, math.sin(angle) * 8)
				mine.CFrame = CFrame.lookAt(pos, theirs.Position)
				mine.AssemblyLinearVelocity = Vector3.zero
			end)
		elseif c == "unorbit" then stopConn("orbit")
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
			stopConn("noclip")
			S.CmdConns.noclip = RunService.Stepped:Connect(function()
				for _, v in ipairs(me.Character and me.Character:GetDescendants() or {}) do
					if v:IsA("BasePart") then v.CanCollide = false end
				end
			end)
		elseif c == "clip" then
			stopConn("noclip")
			local r = rootOf(me); if r then r.CanCollide = true end
		elseif c == "infjump" then
			stopConn("jump")
			S.CmdConns.jump = UserInputService.JumpRequest:Connect(function()
				local h = humanoid()
				if h and not S.Frozen then h:ChangeState(Enum.HumanoidStateType.Jumping) end
			end)
		elseif c == "uninfjump" then stopConn("jump")
		elseif c == "goto" then
			assert(not S.Frozen, "you are frozen")
			local t = assert(rootOf(player(arg)), "no character")
			if me.Character then me.Character:PivotTo(t.CFrame * CFrame.new(0, 0, 4)) end
		elseif c == "view" then
			local th = player(arg).Character and player(arg).Character:FindFirstChildOfClass("Humanoid")
			assert(th, "no target humanoid")
			workspace.CurrentCamera.CameraSubject = th
		elseif c == "unview" then
			if hum then workspace.CurrentCamera.CameraSubject = hum end
		elseif c == "esp" then
			clearEsp()
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= me and p.Character then
					local h = Instance.new("Highlight")
					h.Name, h.FillColor, h.OutlineColor, h.Parent = "CmdEsp", C.Accent, C.TextWhite, p.Character
				end
			end
		elseif c == "unesp" then clearEsp()
		elseif c == "sit" then assert(hum, "no character"); hum.Sit = true
		elseif c == "reset" then assert(hum, "no character"); hum.Health = 0
		elseif c == "fullbright" then
			S.OldLight = S.OldLight or {Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime}
			Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = Color3.new(1, 1, 1), 2, 14
		elseif c == "unfullbright" then
			if S.OldLight then Lighting.Ambient, Lighting.Brightness, Lighting.ClockTime = table.unpack(S.OldLight) end
		elseif c == "rejoin" then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, me)
		else return false end
		return true
	end

	local HELP = "SELF: ;speed n ;jump n ;fly [n] ;unfly ;flyspeed n ;resetspeed ;noclip ;clip ;infjump ;uninfjump ;goto user ;view user ;unview ;esp ;unesp ;sit ;reset ;fullbright ;unfullbright ;rejoin ;spin [n] ;unspin ;orbit user ;unorbit ;smallserver ;chocobang user ;unchocobang | OWNER: ;login email pass ;ranks ;createrank name lvl ;perm rank cmd on/off ;assign user rank ;unassign user ;kill/freeze/unfreeze/kick/warn user [reason] ;timeout user mins [reason] ;ban user [reason] ;unban user"

	local function run(text)
		local w = string.split(text, " ")
		local c = (w[1] or ""):lower():gsub("^;", "")
		local function rest(i) return table.concat(w, " ", i) end

		if c == "help" then say(HELP, C.AccentSoft)
		elseif c == "login" then
			local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. KEY,
				{email = w[2], password = rest(3), returnSecureToken = true})
			S.Token, S.Uid, S.Refresh, S.Expires = d.idToken, d.localId, d.refreshToken, os.time() + 3500
			if typeof(writefile) == "function" then pcall(writefile, SAVE, S.Refresh) end
			register()
			say(S.IsOwner and "Logged in as owner." or "Not an owner account.", S.IsOwner and C.Success or C.Warning)
		elseif c == "ranks" then
			local ranks = db("GET", "cmdRanks")
			if not ranks then return say("No ranks yet.", C.TextMuted) end
			for name, r in pairs(ranks) do
				local p = {}
				for k in pairs(r.perms or {}) do table.insert(p, k) end
				say(name .. " (" .. tostring(r.level) .. "): " .. table.concat(p, ", "), C.AccentSoft)
			end
		elseif c == "createrank" then
			assert(w[2], "give a rank name")
			db("PUT", "cmdRanks/" .. w[2]:lower() .. "/level", tonumber(w[3]) or 1)
			say("Rank saved.", C.Success)
		elseif c == "perm" then
			assert(w[2] and w[3], "usage: ;perm rank cmd on/off")
			local rank, cmd = w[2]:lower(), w[3]:lower()
			assert(db("GET", "cmdRanks/" .. rank), "no such rank")
			for _, p in ipairs(cmd == "freeze" and {"freeze", "unfreeze"} or {cmd}) do
				if w[4] == "off" then db("DELETE", "cmdRanks/" .. rank .. "/perms/" .. p)
				else db("PUT", "cmdRanks/" .. rank .. "/perms/" .. p, true) end
			end
			say("Permission updated.", C.Success)
		elseif c == "assign" then
			assert(w[2] and w[3], "usage: ;assign user rank")
			local rank = w[3]:lower()
			assert(db("GET", "cmdRanks/" .. rank), "no such rank")
			db("PUT", "cmdRoles/" .. userId(w[2]), rank)
			say("Rank assigned.", C.Success)
		elseif c == "unassign" then
			db("DELETE", "cmdRoles/" .. userId(w[2])); say("Rank removed.", C.Success)
		elseif c == "kill" or c == "freeze" or c == "unfreeze" or c == "kick" or c == "warn" then
			local id = userId(w[2])
			assert(db("GET", "cmdUsers/" .. id), "target isn't running the panel")
			db("POST", "cmdInbox/" .. id, {a = c, by = ID, reason = rest(3)})
			say("Sent " .. c .. " to " .. w[2], C.Success)
		elseif c == "ban" or c == "timeout" then
			local untilT, from = 0, 3
			if c == "timeout" then
				local mins = assert(tonumber(w[3]), "give minutes")
				untilT, from = (os.time() + mins * 60) * 1000, 4
			end
			db("PUT", "cmdBans/" .. userId(w[2]), {by = ID, ["until"] = untilT, reason = rest(from)})
			say("Applied " .. c, C.Success)
		elseif c == "unban" then
			db("DELETE", "cmdBans/" .. userId(w[2])); say("Unbanned " .. tostring(w[2]), C.Success)
		elseif c == "chocobang" then
			local t = player(w[2])
			stopChoco(false)
			assert(t and t ~= me and t.Character and t.Character:FindFirstChild("Head"), "could not start ChocoBang")
			S.ChocoTarget, S.ChocoActive = t, true
			updateChoco()
			S.ChocoRender = RunService.RenderStepped:Connect(updateChoco)
			S.ChocoHeartbeat = RunService.Heartbeat:Connect(updateChoco)
			say("ChocoBang started on " .. w[2], C.Success)
		elseif c == "unchocobang" then stopChoco(true); say("ChocoBang stopped.", C.Success)
		elseif selfCmd(c, w[2]) then say("Executed: ;" .. c, C.Success)
		else say("Unknown command. Try ;help", C.Warning) end
	end

	executeCommand = function(text)
		local ok, err = pcall(run, text)
		if not ok then say("Error: " .. tostring(err):sub(-140), C.Danger) end
	end

	-- 5. OWNER ACCESS PAGE
	do
		local unlocked, busy = false, false
		Header(OwnerPage, "Owner Access", "Sign in with an authorized Firebase owner account.")
		local loginP = Create("Frame", {Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, ZIndex = 4}, OwnerPage)
		local toolsP = Create("Frame", {Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, Visible = false, ZIndex = 4}, OwnerPage)

		local function field(y, ph)
			local box = Create("TextBox", {
				Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 36),
				BackgroundColor3 = C.BG_Input, Text = "", PlaceholderText = ph,
				PlaceholderColor3 = C.TextDim, TextColor3 = C.TextWhite,
				Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false, ZIndex = 5
			}, loginP)
			Corner(box, 9); Glow(box, 1, 0.55, false); Pad(box, 0, 12, 0, 12)
			return box
		end

		local emailBox = field(0, "Owner email")
		local passBox = field(46, "")
		passBox.TextTransparency = 1
		local mask = Create("TextLabel", {
			Position = UDim2.new(0, 12, 0, 46), Size = UDim2.new(1, -24, 0, 36),
			BackgroundTransparency = 1, Text = "Password", TextColor3 = C.TextDim,
			Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6
		}, loginP)
		passBox:GetPropertyChangedSignal("Text"):Connect(function()
			local n = #passBox.Text
			mask.Text = n == 0 and "Password" or string.rep("*", math.min(n, 40))
			mask.TextColor3 = n == 0 and C.TextDim or C.TextWhite
		end)
		local st = Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 140), Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1, Text = "", TextColor3 = C.TextMuted, TextWrapped = true,
			Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5
		}, loginP)

		local function signIn()
			if busy then return end
			local email = emailBox.Text:gsub("%s", ""):lower()
			local pw = passBox.Text
			if email == "" or pw == "" then st.Text, st.TextColor3 = "Enter both email and password.", C.Warning; return end
			if not OWNERS[email] then passBox.Text = ""; st.Text, st.TextColor3 = "Not an authorized owner account.", C.Danger; return end
			busy, st.Text, st.TextColor3 = true, "Verifying credentials...", C.AccentSoft
			local ok, err = pcall(function()
				local d = call("POST", "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=" .. KEY,
					{email = email, password = pw, returnSecureToken = true})
				S.Token, S.Uid, S.Refresh, S.Expires, S.IsOwner = d.idToken, d.localId, d.refreshToken, os.time() + 3500, true
				if typeof(writefile) == "function" then pcall(writefile, SAVE, S.Refresh) end
			end)
			passBox.Text, busy = "", false
			if not ok then st.Text, st.TextColor3 = "Sign-in failed: " .. tostring(err):sub(-80), C.Danger; return end
			st.Text, unlocked, loginP.Visible, toolsP.Visible = "", true, false, true
			pcall(register)
			say("Owner panel unlocked.", C.Success)
			Toast("OWNER ACCESS", "Owner tools unlocked.", C.Success, 3)
		end

		Btn(loginP, "Sign In", UDim2.new(0, 0, 0, 94), UDim2.new(1, 0, 0, 36), C.Purple, signIn)
		passBox.FocusLost:Connect(function(enter) if enter then signIn() end end)

		for i, item in ipairs({
			{";kick ", "Kick"}, {";warn ", "Warn"}, {";kill ", "Kill"},
			{";freeze ", "Freeze"}, {";unfreeze ", "Unfreeze"}, {";timeout ", "Timeout"},
			{";ban ", "Ban"}, {";unban ", "Unban"}, {";ranks", "List Ranks"},
			{";createrank ", "Create Rank"}, {";perm ", "Rank Perms"}, {";assign ", "Assign Rank"},
		}) do
			local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
			Btn(toolsP, item[2], UDim2.new(col / 3, 2, 0, row * 42), UDim2.new(1 / 3, -6, 0, 34), C.BG_Card, function()
				if not unlocked then return end
				ShowPage("commands")
				commandBox.Text = item[1]
				commandBox:CaptureFocus()
			end)
		end
		Btn(toolsP, "Sign Out", UDim2.new(0, 2, 0, 182), UDim2.new(1, -6, 0, 34), C.Danger, function()
			unlocked, loginP.Visible, toolsP.Visible = false, true, false
			S.Token, S.Uid, S.Refresh, S.Expires, S.IsOwner = nil, nil, nil, 0, false
			if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(SAVE) then pcall(delfile, SAVE)
			elseif typeof(writefile) == "function" then pcall(writefile, SAVE, "") end
			st.Text, st.TextColor3 = "Signed out.", C.TextMuted
			pcall(register)
		end)
	end

	-- Startup
	ShowPage("home")
	Welcome()
	say("Welcome to Rinkaze X AIZEN Panel.", C.AccentSoft)
	say("You're now a member of RINZEN Society.", C.Success)

	task.spawn(function()
		if not pcall(register) then
			say("Command service: registration failed. Use ;login if needed.", C.Warning)
		else
			pcall(db, "DELETE", "cmdInbox/" .. ID)
			say("Command service connected. Type ;help.", C.Success)
		end
		while S.Alive and Gui.Parent do
			local ok, err = pcall(function()
				local ban = db("GET", "cmdBans/" .. ID)
				if ban and not S.IsOwner and (ban["until"] == 0 or ban["until"] > os.time() * 1000) then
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
						say("WARNING: " .. (m.reason or ""), C.Warning)
						Toast("WARNING", m.reason or "You received a warning.", C.Warning, 5)
					end
				end
			end)
			if not ok then warn("[Rinkaze X AIZEN]", err) end
			task.wait(S.NoLag and 6 or 3)
		end
		setFrozen(false)
		for k in pairs(S.CmdConns) do stopConn(k) end
		unfly()
		stopChoco(false)
	end)
end)

if not okMain then
	warn("[Rinkaze X AIZEN Panel] Failed to start:", errMain)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Rinkaze X AIZEN Panel Error",
			Text = tostring(errMain):sub(1, 140),
			Duration = 8
		})
	end)
end
