local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

local Lucide = nil
pcall(function()
	Lucide = loadstring(game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua"))()
end)

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({Connections = {}}, Signal)
end

function Signal:Connect(Callback)
	local Connection = {Callback = Callback, Connected = true}
	Connection.Disconnect = function(self)
		self.Connected = false
	end
	table.insert(self.Connections, Connection)
	return Connection
end

function Signal:Fire(...)
	for _, Connection in ipairs(self.Connections) do
		if Connection.Connected then
			task.spawn(Connection.Callback, ...)
		end
	end
end

local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Camera = workspace.CurrentCamera
local Viewport = Camera.ViewportSize

local Library = {
	Version = "2.0.0",
	IsMobile = IsMobile,
	IsPC = not IsMobile,
	Open = true,
	IsLocked = false,
	ToggleKeybind = Enum.KeyCode.RightShift,
	Flags = {},
	ThemeObjects = {},
	Signals = {ThemeChanged = Signal.new()},
	Theme = {
		Background = Color3.fromRGB(12, 12, 18),
		PageBackground = Color3.fromRGB(9, 9, 16),
		Outline = Color3.fromRGB(65, 65, 95),
		Inline = Color3.fromRGB(30, 30, 44),
		ElementBackground = Color3.fromRGB(22, 22, 33),
		ElementStroke = Color3.fromRGB(60, 60, 88),
		Text = Color3.fromRGB(235, 235, 248),
		TextDark = Color3.fromRGB(140, 140, 165),
		Accent = Color3.fromRGB(139, 92, 246),
		AccentDark = Color3.fromRGB(109, 62, 216),
		BackgroundImage = "",
	},
}

Library._Connections = {}

local RowHeight = IsMobile and 32 or 27
local ItemHeight = IsMobile and 28 or 23
local SidebarWidth = IsMobile and 112 or 148
local TopbarHeight = IsMobile and 40 or 38
local FontSize = IsMobile and 14 or 13
local SmallFont = IsMobile and 12 or 11

local function New(ClassName, Properties, Children)
	local Object = Instance.new(ClassName)
	for Property, Value in pairs(Properties or {}) do
		Object[Property] = Value
	end
	for _, Child in ipairs(Children or {}) do
		Child.Parent = Object
	end
	return Object
end

local function Tween(Object, Time, Properties, Style, Direction)
	local T = TweenService:Create(Object, TweenInfo.new(Time, Style or Enum.EasingStyle.Quint, Direction or Enum.EasingDirection.Out), Properties)
	T:Play()
	return T
end

local function SetIcon(ImageLabel, Name)
	if not Lucide then return false end
	local Data = Lucide.GetAsset(Name)
	if not Data or not Data.Url then return false end
	ImageLabel.Image = Data.Url
	ImageLabel.ImageRectSize = Data.ImageRectSize
	ImageLabel.ImageRectOffset = Data.ImageRectOffset
	return true
end

local function CreateIcon(Parent, Name, Size, Color, ZIndex)
	local Img = New("ImageLabel", {
		Parent = Parent,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(Size, Size),
		ImageColor3 = Color or Color3.fromRGB(255, 255, 255),
		ZIndex = ZIndex or 2,
	})
	if not SetIcon(Img, Name) then
		Img:Destroy()
		return nil
	end
	return Img
end

local function MakeDraggable(Handle, Target, LockRef)
	local Dragging = false
	local DragStart, StartPos
	Handle.InputBegan:Connect(function(Input)
		if LockRef and LockRef.IsLocked then return end
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			DragStart = Input.Position
			StartPos = Target.Position
			Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					Dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(Input)
		if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			local Delta = Input.Position - DragStart
			Target.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + Delta.X, StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y)
		end
	end)
end

local function Track(Connection)
	table.insert(Library._Connections, Connection)
	return Connection
end

function Library:AddThemeObject(Object, Properties)
	if not Object then return Object end
	table.insert(self.ThemeObjects, {Object = Object, Properties = Properties})
	return Object
end

function Library:UpdateTheme()
	for _, Entry in ipairs(self.ThemeObjects) do
		if Entry.Object and Entry.Object.Parent then
			for Property, Key in pairs(Entry.Properties) do
				pcall(function()
					Entry.Object[Property] = self.Theme[Key]
				end)
			end
		end
	end
end

function Library:RegisterFlag(Flag, Element)
	if Flag and Flag ~= "" then
		self.Flags[Flag] = Element
	end
end

function Library:SetLocked(State)
	self.IsLocked = State and true or false
	if self.Signals.LockChanged then
		self.Signals.LockChanged:Fire(self.IsLocked)
	end
end

function Library:SetSnowEnabled(State)
	State = State and true or false
	if self.SnowEnabled == State then return end
	self.SnowEnabled = State
	local Snow = self._Snow
	if not Snow then return end
	Snow.Container.Visible = State
	if State and not Snow.Connection then
		Snow.Connection = Track(RunService.RenderStepped:Connect(function(Delta)
			local H = Snow.Container.AbsoluteSize.Y
			local W = Snow.Container.AbsoluteSize.X
			local T = os.clock()
			for _, Flake in ipairs(Snow.Flakes) do
				Flake.Y = Flake.Y + Flake.Speed * Delta
				if Flake.Y > H + 12 then
					Flake.Y = math.random(-40, -12)
					Flake.X = math.random(0, W)
				end
				local X = Flake.X + math.sin(T * Flake.DriftSpeed + Flake.Phase) * Flake.Drift
				Flake.Obj.Position = UDim2.fromOffset(X, Flake.Y)
			end
		end))
	elseif not State and Snow.Connection then
		Snow.Connection:Disconnect()
		Snow.Connection = nil
	end
end

function Library:SetMobileButtonVisible(State)
	if self._MobileButton then
		self._MobileButton.Visible = State and true or false
	end
end

function Library:Notify(Info)
	Info = Info or {}
	local Container = self._NotifyGui
	if not Container then return nil end

	local Duration = Info.Duration or 5
	self._NotifyId = (self._NotifyId or 0) + 1
	local Id = self._NotifyId

	local Card = New("CanvasGroup", {
		Parent = Container,
		BackgroundColor3 = self.Theme.Background,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		LayoutOrder = -Id,
		Position = UDim2.fromOffset(50, 0),
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 10)}),
		New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}),
	})
	self:AddThemeObject(Card, {BackgroundColor3 = "Background"})
	local CardStroke = Card:FindFirstChildWhichIsA("UIStroke")
	self:AddThemeObject(CardStroke, {Color = "Outline"})

	New("Frame", {
		Parent = Card,
		Name = "ProgressBar",
		BackgroundColor3 = self.Theme.Accent,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 24, 0, 2),
		LayoutOrder = 2,
	}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

	local Body = New("Frame", {
		Parent = Card,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, {
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3)}),
	})

	local HasIcon = false
	if Info.Icon ~= false then
		HasIcon = CreateIcon(Body, Info.Icon or "bell", 18, self.Theme.Accent) ~= nil
	end
	if HasIcon then
		local IconImg = Body:FindFirstChildWhichIsA("ImageLabel")
		IconImg.LayoutOrder = 1
		IconImg.ImageTransparency = 0
	end

	local TitleLabel = New("TextLabel", {
		Parent = Body,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		LayoutOrder = 2,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Text = Info.Title or "Notification",
		TextColor3 = self.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self:AddThemeObject(TitleLabel, {TextColor3 = "Text"})

	if Info.Content and Info.Content ~= "" then
		local ContentLabel = New("TextLabel", {
			Parent = Body,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 3,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			Text = Info.Content,
			TextColor3 = self.Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		})
		self:AddThemeObject(ContentLabel, {TextColor3 = "TextDark"})
	end

	local Closed = false
	local function Close()
		if Closed then return end
		Closed = true
		Tween(Card, 0.25, {GroupTransparency = 1, Position = UDim2.fromOffset(50, 0)})
		task.delay(0.28, function()
			if Card.Parent then Card:Destroy() end
		end)
	end

	local CloseBtn = New("TextButton", {
		Parent = Card,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 2),
		Size = UDim2.fromOffset(18, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Text = "×",
		TextColor3 = self.Theme.TextDark,
	})
	CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, 0.12, {TextColor3 = self.Theme.Accent}) end)
	CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, 0.12, {TextColor3 = self.Theme.TextDark}) end)
	CloseBtn.MouseButton1Click:Connect(Close)

	Tween(Card, 0.3, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
	local ProgressBar = Card:FindFirstChild("ProgressBar")
	if ProgressBar then
		TweenService:Create(ProgressBar, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 0, 2)})
	end

	task.delay(Duration, Close)

	return {Close = Close}
end

function Library:CreateWindow(Options)
	Options = Options or {}
	local Title = Options.Title or "MoonLight"
	local SubTitle = Options.SubTitle or "v" .. self.Version
	local TitleIcon = Options.Icon or ""
	self.ToggleKeybind = Options.Keybind or Enum.KeyCode.RightShift
	self.Theme.BackgroundImage = Options.BackgroundImage or self.Theme.BackgroundImage

	local ScreenGui = New("ScreenGui", {
		Name = "MoonLight",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
	})
	pcall(function()
		ScreenGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ScreenGui.Parent then
		ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	pcall(function()
		local Blur = Instance.new("BlurEffect")
		Blur.Name = "MoonLightBlur"
		Blur.Size = 18
		Blur.Parent = Lighting
	end)

	local NotifyContainer = New("Frame", {
		Name = "Notifications",
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(IsMobile and 230 or 280, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right}),
	})
	self._NotifyGui = NotifyContainer

	local Watermark = New("CanvasGroup", {
		Name = "Watermark",
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		BackgroundColor3 = self.Theme.Background,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(0, 28),
		AutomaticSize = Enum.AutomaticSize.X,
	}, {
		New("UICorner", {CornerRadius = UDim.new(1, 0)}),
		New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
		New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
	})
	self:AddThemeObject(Watermark, {BackgroundColor3 = "Background"})
	self:AddThemeObject(Watermark:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	CreateIcon(Watermark, "moon", 14, self.Theme.Accent)

	local WatermarkTitle = New("TextLabel", {
		Parent = Watermark,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Text = Title,
		TextColor3 = Color3.fromRGB(255, 255, 255),
	})
	local WatermarkStats = New("TextLabel", {
		Parent = Watermark,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 3,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		Text = "...",
		TextColor3 = self.Theme.TextDark,
	})
	self:AddThemeObject(WatermarkStats, {TextColor3 = "TextDark"})

	do
		local Acc, Frames = 0, 0
		Track(RunService.RenderStepped:Connect(function(Delta)
			Acc = Acc + Delta
			Frames = Frames + 1
			if Acc >= 0.5 then
				local Fps = math.floor(Frames / Acc + 0.5)
				Acc, Frames = 0, 0
				local Ping = 0
				pcall(function() Ping = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5) end)
				WatermarkStats.Text = Fps .. " FPS | " .. Ping .. " ms | " .. os.date("%H:%M:%S")
			end
		end))
	end

	local SnowContainer = New("Frame", {
		Name = "Snow",
		Parent = ScreenGui,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 90,
	})
	self._Snow = {Container = SnowContainer, Flakes = {}, Connection = nil}
	self.SnowEnabled = false

	do
		local Count = IsMobile and 30 or 45
		for i = 1, Count do
			local Size = math.random(20, 48) / 10
			local Flake = New("Frame", {
				Parent = SnowContainer,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = math.random(20, 55) / 100,
				BorderSizePixel = 0,
				Size = UDim2.fromOffset(Size, Size),
				Position = UDim2.fromOffset(math.random(0, 2000), math.random(0, 1200)),
			}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
			table.insert(self._Snow.Flakes, {
				Obj = Flake,
				X = math.random(0, 1000),
				Y = math.random(0, 1000),
				Speed = math.random(40, 110),
				Drift = math.random(10, 40),
				DriftSpeed = math.random(5, 15) / 10,
				Phase = math.random(0, 100) / 10,
			})
		end
	end

	local MobileButton
	if IsMobile then
		MobileButton = New("TextButton", {
			Name = "MobileToggle",
			Parent = ScreenGui,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -50, 1, -110),
			Size = UDim2.fromOffset(58, 58),
			BackgroundColor3 = self.Theme.Background,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Text = "Close",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			AutoButtonColor = false,
			ZIndex = 95,
		}, {
			New("UICorner", {CornerRadius = UDim.new(1, 0)}),
			New("UIStroke", {Color = self.Theme.Accent, Thickness = 1, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		})
		self:AddThemeObject(MobileButton, {BackgroundColor3 = "Background"})
		MakeDraggable(MobileButton, MobileButton, nil)
		self._MobileButton = MobileButton
	end

	local MainSize
	if IsMobile then
		MainSize = UDim2.fromOffset(math.clamp(Viewport.X - 20, 300, 460), math.clamp(Viewport.Y - 140, 380, 640))
	else
		MainSize = UDim2.fromOffset(600, 440)
	end

	local Loader = New("Frame", {
		Parent = ScreenGui,
		BackgroundColor3 = Color3.fromRGB(5, 5, 9),
		BackgroundTransparency = 0.05,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 100,
	})

	local LoaderHolder = New("CanvasGroup", {
		Parent = Loader,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})

	if Lucide then
		local LogoIcon = CreateIcon(LoaderHolder, "moon", 36, self.Theme.Accent)
		if LogoIcon then
			LogoIcon.AnchorPoint = Vector2.new(0.5, 0.5)
			LogoIcon.Position = UDim2.new(0.5, 0, 0.5, -104)
		end
	end

	New("TextLabel", {
		Parent = LoaderHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -60),
		Size = UDim2.fromOffset(400, 40),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = IsMobile and 26 or 32,
		Text = Title,
		TextColor3 = Color3.fromRGB(255, 255, 255),
	}, {
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 140, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 70, 230)),
			}),
			Rotation = 15,
		}),
	})

	New("TextLabel", {
		Parent = LoaderHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -26),
		Size = UDim2.fromOffset(300, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		Text = "Loading interface...",
		TextColor3 = Color3.fromRGB(140, 140, 165),
	})

	local Orbit = New("Frame", {
		Parent = LoaderHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 20),
		Size = UDim2.fromOffset(48, 48),
		BackgroundTransparency = 1,
	}, {
		New("Frame", {
			Size = UDim2.fromOffset(9, 9),
			Position = UDim2.new(0.5, -4, 0, -4),
			BackgroundColor3 = self.Theme.Accent,
			BorderSizePixel = 0,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})}),
	})

	local function Spin()
		if not Orbit.Parent then return end
		local T = TweenService:Create(Orbit, TweenInfo.new(0.8, Enum.EasingStyle.Linear), {Rotation = Orbit.Rotation + 360})
		T.Completed:Connect(Spin)
		T:Play()
	end
	Spin()

	local BarBG = New("Frame", {
		Parent = LoaderHolder,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 72),
		Size = UDim2.fromOffset(IsMobile and 200 or 260, 4),
		BackgroundColor3 = self.Theme.Inline,
		BorderSizePixel = 0,
	}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

	local BarFill = New("Frame", {
		Parent = BarBG,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = self.Theme.Accent,
		BorderSizePixel = 0,
	}, {
		New("UICorner", {CornerRadius = UDim.new(1, 0)}),
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, self.Theme.Accent),
				ColorSequenceKeypoint.new(1, self.Theme.AccentDark),
			}),
		}),
	})

	local Main = New("Frame", {
		Name = "Main",
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = MainSize,
		BackgroundColor3 = self.Theme.Background,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 12)}),
		New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.92),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(1, 0.9),
			}),
			Rotation = 90,
		}),
	})

	local BackgroundImageLabel = New("ImageLabel", {
		Name = "BackgroundImage",
		Parent = Main,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Image = self.Theme.BackgroundImage,
		ImageTransparency = self.Theme.BackgroundImage ~= "" and 0.35 or 1,
		ZIndex = 0,
	})
	Main:FindFirstChildWhichIsA("UICorner"):Clone().Parent = BackgroundImageLabel

	local MainScale = New("UIScale", {Parent = Main, Scale = 0.94})

	self:AddThemeObject(Main, {BackgroundColor3 = "Background"})
	self:AddThemeObject(Main:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})
	self:AddThemeObject(BackgroundImageLabel, {Image = "BackgroundImage"})

	local function RefreshBackgroundImage()
		local Img = self.Theme.BackgroundImage or ""
		BackgroundImageLabel.Image = Img
		BackgroundImageLabel.ImageTransparency = Img ~= "" and 0.35 or 1
	end
	RefreshBackgroundImage()

	local Topbar = New("Frame", {
		Parent = Main,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		ZIndex = 2,
	})

	MakeDraggable(Topbar, Main, Library)

	local TitleOffset = 12
	if TitleIcon ~= "" then
		local IconImg = New("ImageLabel", {
			Parent = Topbar,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(10, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(20, 20),
			Image = TitleIcon,
			ImageTransparency = 0,
			ZIndex = 2,
		})
		TitleOffset = 36
	end

	local TitleLabel = New("TextLabel", {
		Parent = Topbar,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(TitleOffset, 0),
		Size = UDim2.new(1, -(TitleOffset + 160), 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = IsMobile and 15 or 16,
		Text = Title,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
	}, {
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 160, 255)),
				ColorSequenceKeypoint.new(1, self.Theme.Accent),
			}),
		}),
	})

	local SubTitleLabel = New("TextLabel", {
		Parent = Topbar,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -96, 0.5, 0),
		Size = UDim2.fromOffset(60, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = SmallFont,
		Text = SubTitle,
		TextColor3 = self.Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})
	self:AddThemeObject(SubTitleLabel, {TextColor3 = "TextDark"})

	local function TopButton(Offset, IconName, FallbackText)
		local Btn = New("TextButton", {
			Parent = Topbar,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, Offset, 0.5, 0),
			Size = UDim2.fromOffset(IsMobile and 24 or 22, IsMobile and 24 or 22),
			BackgroundColor3 = self.Theme.Inline,
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
		local IconImg = CreateIcon(Btn, IconName, 12, self.Theme.TextDark)
		local Fallback
		if not IconImg then
			Fallback = New("TextLabel", {
				Parent = Btn,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				Text = FallbackText,
				TextColor3 = self.Theme.TextDark,
			})
		end
		local function Tint(Color)
			if IconImg then
				Tween(IconImg, 0.15, {ImageColor3 = Color})
			elseif Fallback then
				Tween(Fallback, 0.15, {TextColor3 = Color})
			end
		end
		Btn.MouseEnter:Connect(function() Tint(self.Theme.Accent) end)
		Btn.MouseLeave:Connect(function() Tint(self.IsLocked and self.Theme.Accent or self.Theme.TextDark) end)
		return Btn, Tint
	end

	local LockBtn, LockTint = TopButton(-62, "lock-open", "L")
	local MinBtn, MinTint = TopButton(-34, "minus", "-")
	local CloseBtn, CloseTint = TopButton(-8, "x", "X")

	local LockIconImg = LockBtn:FindFirstChildWhichIsA("ImageLabel")
	local LockFallback = LockBtn:FindFirstChildWhichIsA("TextLabel")

	local function RefreshLockVisual()
		if LockIconImg then
			SetIcon(LockIconImg, Library.IsLocked and "lock" or "lock-open")
			LockIconImg.ImageColor3 = Library.IsLocked and Library.Theme.Accent or Library.Theme.TextDark
		elseif LockFallback then
			LockFallback.Text = Library.IsLocked and "Lock" or "Unlock"
			LockFallback.TextSize = 10
			LockFallback.TextColor3 = Library.IsLocked and Library.Theme.Accent or Library.Theme.TextDark
		end
		if Library.IsLocked then
			Library:Notify({Title = "UI Locked", Content = "Window dragging has been disabled.", Icon = "lock", Duration = 2.5})
		end
	end

	LockBtn.MouseButton1Click:Connect(function()
		Library:SetLocked(not Library.IsLocked)
		RefreshLockVisual()
	end)

	local Minimized = false
	MinBtn.MouseButton1Click:Connect(function()
		Minimized = not Minimized
		Tween(Main, 0.25, {Size = Minimized and UDim2.fromOffset(MainSize.X.Offset, TopbarHeight) or MainSize})
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		Tween(Main, 0.22, {BackgroundTransparency = 1})
		Tween(MainScale, 0.22, {Scale = 0.94})
		task.delay(0.24, function()
			ScreenGui:Destroy()
			pcall(function() Lighting.MoonLightBlur:Destroy() end)
		end)
	end)

	New("Frame", {
		Parent = Main,
		Position = UDim2.new(0, 0, 0, TopbarHeight),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = self.Theme.Outline,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	New("Frame", {
		Parent = Main,
		Position = UDim2.new(0, 0, 0, TopbarHeight + 1),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = self.Theme.Accent,
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 2,
	})

	local Sidebar = New("Frame", {
		Parent = Main,
		Position = UDim2.new(0, 8, 0, TopbarHeight + 10),
		Size = UDim2.new(0, SidebarWidth, 1, -(TopbarHeight + 18)),
		BackgroundColor3 = self.Theme.Background,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 10)}),
		New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}),
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}),
	})
	self:AddThemeObject(Sidebar, {BackgroundColor3 = "Background"})
	self:AddThemeObject(Sidebar:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	local PageContainer = New("Frame", {
		Parent = Main,
		Position = UDim2.new(0, 16 + SidebarWidth, 0, TopbarHeight + 10),
		Size = UDim2.new(1, -(SidebarWidth + 24), 1, -(TopbarHeight + 18)),
		BackgroundTransparency = 1,
		ZIndex = 2,
	})

	local ActiveTab = nil
	local TabCount = 0
	local OpenTabs = {}

	local Window = {Tabs = OpenTabs, Watermark = Watermark, BackgroundImage = BackgroundImageLabel}

	function Library:Toggle()
		self.Open = not self.Open
		if MobileButton then
			MobileButton.Text = self.Open and "Close" or "Open"
		end
		if self.Open then
			Main.Visible = true
			Tween(Main, 0.28, {BackgroundTransparency = 0.3})
			Tween(MainScale, 0.28, {Scale = 1})
		else
			Tween(Main, 0.22, {BackgroundTransparency = 0.6})
			local T = Tween(MainScale, 0.22, {Scale = 0.94})
			T.Completed:Connect(function()
				if not self.Open then Main.Visible = false end
			end)
		end
	end

	function Window:Toggle()
		Library:Toggle()
	end

	function Window:Notify(Info)
		return Library:Notify(Info)
	end

	function Window:SetWatermarkVisible(State)
		Watermark.Visible = State and true or false
	end

	function Window:SetBackgroundImage(Image)
		self.Theme.BackgroundImage = Image or ""
		RefreshBackgroundImage()
	end

	function Window:Unload()
		for _, Connection in ipairs(Library._Connections) do
			pcall(function() Connection:Disconnect() end)
		end
		ScreenGui:Destroy()
		pcall(function() Lighting.MoonLightBlur:Destroy() end)
	end

	UserInputService.InputBegan:Connect(function(Input, GameProcessed)
		if GameProcessed then return end
		if Input.KeyCode == Library.ToggleKeybind then
			Library:Toggle()
		end
	end)

	if MobileButton then
		MobileButton.MouseButton1Click:Connect(function()
			Library:Toggle()
		end)
	end

	function Window:CreateTab(Name, Icon)
		TabCount = TabCount + 1
		local Order = TabCount

		local TabButton = New("TextButton", {
			Parent = Sidebar,
			BackgroundColor3 = self.Theme.Inline,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, IsMobile and 32 or 28),
			LayoutOrder = Order,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		}, {New("UICorner", {CornerRadius = UDim.new(0, 7)})})

		local Indicator = New("Frame", {
			Parent = TabButton,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(3, 14),
			BackgroundColor3 = self.Theme.Accent,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

		local IconImg
		local TextOffset = 12
		if Icon and type(Icon) == "string" then
			IconImg = CreateIcon(TabButton, Icon, 14, self.Theme.TextDark)
			if IconImg then
				IconImg.AnchorPoint = Vector2.new(0, 0.5)
				IconImg.Position = UDim2.new(0, 10, 0.5, 0)
				TextOffset = 30
			end
		end

		local TabLabel = New("TextLabel", {
			Parent = TabButton,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(TextOffset, 0),
			Size = UDim2.new(1, -TextOffset - 2, 1, 0),
			Font = Enum.Font.GothamMedium,
			TextSize = FontSize,
			Text = Name,
			TextColor3 = self.Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		})

		local TabPage = New("ScrollingFrame", {
			Parent = PageContainer,
			BackgroundColor3 = self.Theme.PageBackground,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Visible = false,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ScrollBarThickness = IsMobile and 4 or 3,
			ScrollBarImageColor3 = self.Theme.Accent,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ZIndex = 2,
		}, {
			New("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
			New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14)}),
		})
		self:AddThemeObject(TabPage, {BackgroundColor3 = "PageBackground", ScrollBarImageColor3 = "Accent"})

		local Tab = {Page = TabPage, Button = TabButton}

		local function Activate()
			if ActiveTab == Tab then return end
			if ActiveTab then
				ActiveTab.Page.Visible = false
				Tween(ActiveTab.Button, 0.18, {BackgroundTransparency = 1})
				Tween(ActiveTab.Button:FindFirstChildWhichIsA("TextLabel"), 0.18, {TextColor3 = self.Theme.TextDark})
				Tween(ActiveTab.Button:FindFirstChildWhichIsA("Frame"), 0.18, {BackgroundTransparency = 1})
				local OldIcon = ActiveTab.Button:FindFirstChildWhichIsA("ImageLabel")
				if OldIcon then Tween(OldIcon, 0.18, {ImageColor3 = self.Theme.TextDark}) end
			end
			ActiveTab = Tab
			TabPage.Visible = true
			TabPage.CanvasPosition = Vector2.new(0, 0)
			Tween(TabButton, 0.18, {BackgroundTransparency = 0.3})
			Tween(TabLabel, 0.18, {TextColor3 = self.Theme.Accent})
			Tween(Indicator, 0.18, {BackgroundTransparency = 0})
			if IconImg then Tween(IconImg, 0.18, {ImageColor3 = self.Theme.Accent}) end
		end

		TabButton.MouseButton1Click:Connect(Activate)
		TabButton.MouseEnter:Connect(function()
			if ActiveTab ~= Tab then
				Tween(TabLabel, 0.15, {TextColor3 = self.Theme.Text})
				if IconImg then Tween(IconImg, 0.15, {ImageColor3 = self.Theme.Text}) end
			end
		end)
		TabButton.MouseLeave:Connect(function()
			if ActiveTab ~= Tab then
				Tween(TabLabel, 0.15, {TextColor3 = self.Theme.TextDark})
				if IconImg then Tween(IconImg, 0.15, {ImageColor3 = self.Theme.TextDark}) end
			end
		end)

		if not ActiveTab then
			Activate()
		end

		function Tab:CreateGroup(Name)
			local GroupOrder = 0
			local function NextOrder()
				GroupOrder = GroupOrder + 1
				return GroupOrder
			end

			local GroupFrame = New("Frame", {
				Parent = TabPage,
				BackgroundColor3 = self.Theme.Background,
				BackgroundTransparency = 0.45,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 1,
				ZIndex = 3,
			}, {
				New("UICorner", {CornerRadius = UDim.new(0, 10)}),
				New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
				New("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
				New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, IsMobile and 8 or 6)}),
			})
			self:AddThemeObject(GroupFrame, {BackgroundColor3 = "Background"})
			self:AddThemeObject(GroupFrame:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

			local GroupTitle = New("TextLabel", {
				Parent = GroupFrame,
				BackgroundColor3 = self.Theme.PageBackground,
				BorderSizePixel = 0,
				Position = UDim2.fromOffset(8, -9),
				Size = UDim2.fromOffset(0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				Font = Enum.Font.GothamBold,
				TextSize = IsMobile and 13 or 12,
				Text = " " .. tostring(Name) .. " ",
				TextColor3 = self.Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 4,
			})
			self:AddThemeObject(GroupTitle, {TextColor3 = "Text", BackgroundColor3 = "PageBackground"})

			local Group = {Frame = GroupFrame}

			local function CreateRow(Height)
				local Root = New("Frame", {
					Parent = GroupFrame,
					BackgroundColor3 = self.Theme.ElementBackground,
					BackgroundTransparency = 0.25,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, Height or RowHeight),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				}, {New("UICorner", {CornerRadius = UDim.new(0, 6)})})
				self:AddThemeObject(Root, {BackgroundColor3 = "ElementBackground"})
				return Root
			end

			local function CreateLabel(Parent, Text, Width)
				local Label = New("TextLabel", {
					Parent = Parent,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, Width or -64, 1, 0),
					Font = Enum.Font.Gotham,
					TextSize = FontSize,
					Text = Text,
					TextColor3 = self.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 5,
				})
				self:AddThemeObject(Label, {TextColor3 = "Text"})
				return Label
			end

			function Group:AddToggle(Info)
				Info = Info or {}
				local Text = Info.Text or "Toggle"
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end
				local Value = Info.Default and true or false

				local Root = CreateRow(RowHeight)
				CreateLabel(Root, Text)

				local HolderW = IsMobile and 46 or 40
				local HolderH = IsMobile and 24 or 20
				local KnobSize = IsMobile and 18 or 15

				local Holder = New("TextButton", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(HolderW, HolderH),
					BackgroundColor3 = Value and self.Theme.Accent or self.Theme.Inline,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
				local HolderStroke = New("UIStroke", {Parent = Holder, Color = Value and self.Theme.Accent or self.Theme.ElementStroke, Thickness = 1, Transparency = 0.3})
				local Knob = New("Frame", {
					Parent = Holder,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = Value and UDim2.new(1, -(KnobSize + 3), 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
					Size = UDim2.fromOffset(KnobSize, KnobSize),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					ZIndex = 6,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

				local ToggleObj = {Type = "Toggle", Value = Value}

				local function Render()
					if Value then
						Tween(Holder, 0.18, {BackgroundColor3 = self.Theme.Accent})
						Tween(HolderStroke, 0.18, {Color = self.Theme.Accent})
						Tween(Knob, 0.18, {Position = UDim2.new(1, -(KnobSize + 3), 0.5, 0)})
					else
						Tween(Holder, 0.18, {BackgroundColor3 = self.Theme.Inline})
						Tween(HolderStroke, 0.18, {Color = self.Theme.ElementStroke})
						Tween(Knob, 0.18, {Position = UDim2.new(0, 3, 0.5, 0)})
					end
				end

				function ToggleObj:SetValue(New, Silent)
					Value = New and true or false
					self.Value = Value
					Render()
					if not Silent then task.spawn(Callback, Value) end
				end
				function ToggleObj:GetValue()
					return Value
				end

				Holder.MouseButton1Click:Connect(function()
					ToggleObj:SetValue(not Value)
				end)

				self:RegisterFlag(Flag, ToggleObj)
				return ToggleObj
			end

			function Group:AddButton(Info)
				Info = Info or {}
				local Text = Info.Text or "Button"
				local Callback = Info.Callback or function() end
				local DoubleClick = Info.DoubleClick and true or false

				local Root = New("TextButton", {
					Parent = GroupFrame,
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, RowHeight),
					LayoutOrder = NextOrder(),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 4,
				}, {New("UICorner", {CornerRadius = UDim.new(0, 6)})})
				self:AddThemeObject(Root, {BackgroundColor3 = "Inline"})

				local Label = New("TextLabel", {
					Parent = Root,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Font = Enum.Font.GothamMedium,
					TextSize = FontSize,
					Text = Text,
					TextColor3 = self.Theme.Text,
					ZIndex = 5,
				})
				self:AddThemeObject(Label, {TextColor3 = "Text"})

				local ScaleObj = New("UIScale", {Parent = Root, Scale = 1})

				Root.MouseEnter:Connect(function()
					Tween(Root, 0.15, {BackgroundColor3 = self.Theme.Accent})
					Tween(Label, 0.15, {TextColor3 = Color3.fromRGB(255, 255, 255)})
				end)
				Root.MouseLeave:Connect(function()
					Tween(Root, 0.15, {BackgroundColor3 = self.Theme.Inline})
					Tween(Label, 0.15, {TextColor3 = self.Theme.Text})
				end)

				local LastClick = 0
				Root.MouseButton1Click:Connect(function()
					Tween(ScaleObj, 0.07, {Scale = 0.97})
					task.delay(0.08, function()
						if Root.Parent then Tween(ScaleObj, 0.12, {Scale = 1}) end
					end)
					local Now = tick()
					if DoubleClick and Now - LastClick > 0.35 then
						LastClick = Now
						return
					end
					LastClick = Now
					task.spawn(Callback, Root)
				end)

				local ButtonObj = {Type = "Button"}
				function ButtonObj:SetValue() end
				function ButtonObj:GetValue() return true end
				return ButtonObj
			end

			function Group:AddSlider(Info)
				Info = Info or {}
				local Text = Info.Text or "Slider"
				local Min = Info.Min or 0
				local Max = Info.Max or 100
				local Default = math.clamp(Info.Default or Min, Min, Max)
				local Decimals = Info.Decimals or 0
				local Suffix = Info.Suffix or ""
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end

				local Value = Default
				local Height = IsMobile and 44 or 38
				local TrackH = IsMobile and 6 or 4
				local KnobSize = IsMobile and 14 or 12

				local Root = CreateRow(Height)
				New("UIPadding", {Parent = Root, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

				local Label = New("TextLabel", {
					Parent = Root,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -60, 0, 16),
					Font = Enum.Font.Gotham,
					TextSize = FontSize,
					Text = Text,
					TextColor3 = self.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 5,
				})
				self:AddThemeObject(Label, {TextColor3 = "Text"})

				local ValueBox = New("TextBox", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, -1),
					Size = UDim2.fromOffset(IsMobile and 58 or 52, 18),
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					Font = Enum.Font.Gotham,
					TextSize = SmallFont,
					Text = "",
					TextColor3 = self.Theme.Text,
					ClearTextOnFocus = false,
					PlaceholderText = "",
					ZIndex = 5,
				}, {New("UICorner", {CornerRadius = UDim.new(0, 4)})})
				self:AddThemeObject(ValueBox, {BackgroundColor3 = "Inline", TextColor3 = "Text"})

				local Track = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 1, -(TrackH + 6)),
					Size = UDim2.new(1, 0, 0, TrackH),
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(1, 0)}),
					New("UIStroke", {Color = self.Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(Track, {BackgroundColor3 = "Inline"})

				local Fill = New("Frame", {
					Parent = Track,
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundColor3 = self.Theme.Accent,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, {
					New("UICorner", {CornerRadius = UDim.new(1, 0)}),
					New("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, self.Theme.Accent),
							ColorSequenceKeypoint.new(1, self.Theme.AccentDark),
						}),
					}),
				})

				local Knob = New("Frame", {
					Parent = Track,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.fromOffset(KnobSize, KnobSize),
					BackgroundColor3 = self.Theme.Accent,
					BorderSizePixel = 0,
					ZIndex = 7,
				}, {
					New("UICorner", {CornerRadius = UDim.new(1, 0)}),
					New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.6}),
				})

				local Hitbox = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, -4, 1, -(TrackH + 16)),
					Size = UDim2.new(1, 8, 0, TrackH + 20),
					BackgroundTransparency = 1,
					ZIndex = 8,
				})

				local function Format()
					return string.format("%." .. Decimals .. "f", Value) .. Suffix
				end

				local function Render(Alpha, Animate)
					local TargetSize = UDim2.new(Alpha, 0, 1, 0)
					local TargetPos = UDim2.new(Alpha, 0, 0.5, 0)
					if Animate then
						Tween(Fill, 0.12, {Size = TargetSize})
						Tween(Knob, 0.12, {Position = TargetPos})
					else
						Fill.Size = TargetSize
						Knob.Position = TargetPos
					end
					ValueBox.Text = Format()
				end

				local function SetFromAlpha(Alpha, Silent)
					Alpha = math.clamp(Alpha, 0, 1)
					local Precision = 10 ^ Decimals
					Value = math.clamp(math.floor((Min + (Max - Min) * Alpha) * Precision + 0.5) / Precision, Min, Max)
					local RealAlpha = (Max - Min) ~= 0 and (Value - Min) / (Max - Min) or 0
					Render(RealAlpha, true)
					if not Silent then task.spawn(Callback, Value) end
				end

				local SliderObj = {Type = "Slider", Value = Value}

				function SliderObj:SetValue(New, Silent)
					New = tonumber(New) or Min
					New = math.clamp(New, Min, Max)
					Value = New
					local Alpha = (Max - Min) ~= 0 and (New - Min) / (Max - Min) or 0
					Render(Alpha, not Silent)
					if not Silent then task.spawn(Callback, Value) end
				end
				function SliderObj:GetValue()
					return Value
				end

				local Dragging = false
				Hitbox.InputBegan:Connect(function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
						Dragging = true
						SetFromAlpha((Input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X)
						Input.Changed:Connect(function()
							if Input.UserInputState == Enum.UserInputState.End then
								Dragging = false
							end
						end)
					end
				end)
				UserInputService.InputChanged:Connect(function(Input)
					if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
						SetFromAlpha((Input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X)
					end
				end)

				ValueBox.FocusLost:Connect(function()
					local Parsed = tonumber(ValueBox.Text:match("[%d%.%-]+"))
					if Parsed then
						SliderObj:SetValue(Parsed)
					else
						ValueBox.Text = Format()
					end
				end)

				Render((Max - Min) ~= 0 and (Default - Min) / (Max - Min) or 0, false)
				self:RegisterFlag(Flag, SliderObj)
				return SliderObj
			end

			function Group:AddDropdown(Info)
				Info = Info or {}
				local Text = Info.Text or "Dropdown"
				local Values = Info.Values or {}
				local Multi = Info.Multi and true or false
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end
				local MaxVisible = Info.MaxVisible or 6

				local Value
				if Multi then
					Value = {}
					if type(Info.Default) == "table" then
						for _, Item in ipairs(Info.Default) do
							Value[Item] = true
						end
					end
				else
					Value = Info.Default
				end

				local Root = New("Frame", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, RowHeight),
					LayoutOrder = NextOrder(),
					ClipsDescendants = true,
					ZIndex = 4,
				})

				local Row = CreateRow(RowHeight)
				Row.Parent = Root
				CreateLabel(Row, Text, -(IsMobile and 150 or 180))

				local BoxW = IsMobile and 128 or 168
				local Box = New("TextButton", {
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(BoxW, RowHeight - 8),
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 6)}),
					New("UIStroke", {Color = self.Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(Box, {BackgroundColor3 = "Inline"})

				local SelectedLabel = New("TextLabel", {
					Parent = Box,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -26, 1, 0),
					Font = Enum.Font.Gotham,
					TextSize = SmallFont + 1,
					Text = "",
					TextColor3 = self.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 6,
				})
				self:AddThemeObject(SelectedLabel, {TextColor3 = "Text"})

				local Arrow = New("TextLabel", {
					Parent = Box,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(14, 14),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					TextSize = 12,
					Text = "›",
					TextColor3 = self.Theme.TextDark,
					ZIndex = 6,
				})
				Arrow.Rotation = 90
				self:AddThemeObject(Arrow, {TextColor3 = "TextDark"})

				local PopupHeight = 10
				local Popup = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 0, RowHeight + 5),
					Size = UDim2.new(1, 0, 0, PopupHeight),
					BackgroundColor3 = self.Theme.Inline,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 8)}),
					New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.4}),
					New("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}),
				})
				self:AddThemeObject(Popup, {BackgroundColor3 = "Inline"})
				self:AddThemeObject(Popup:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

				local Scroll = New("ScrollingFrame", {
					Parent = Popup,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = IsMobile and 3 or 2,
					ScrollBarImageColor3 = self.Theme.Accent,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ZIndex = 11,
				})
				self:AddThemeObject(Scroll, {ScrollBarImageColor3 = "Accent"})

				local ItemHolder = New("Frame", {
					Parent = Scroll,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 12,
				}, {
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}),
				})

				local Open = false
				local ItemRefs = {}

				local function GetMultiList()
					local List = {}
					for Item in pairs(Value) do
						table.insert(List, Item)
					end
					table.sort(List)
					return List
				end

				local function GetDisplayText()
					if Multi then
						local List = GetMultiList()
						return #List > 0 and table.concat(List, ", ") or "Select..."
					end
					return Value and tostring(Value) or "Select..."
				end

				local function RenderChecks()
					for _, Ref in ipairs(ItemRefs) do
						local Selected = Multi and (Value[Ref.Option] and true or false) or (Value == Ref.Option)
						Tween(Ref.Check, 0.12, {TextTransparency = Selected and 0 or 1})
						Tween(Ref.ItemLabel, 0.12, {TextColor3 = Selected and self.Theme.Accent or self.Theme.Text})
					end
				end

				local DropdownObj = {Type = "Dropdown", Value = Multi and GetMultiList() or Value}

				local function UpdateValueCache()
					DropdownObj.Value = Multi and GetMultiList() or Value
				end

				local function SetOpen(State)
					Open = State
					Tween(Arrow, 0.18, {Rotation = Open and 270 or 90})
					if Open then
						Popup.Visible = true
						Tween(Root, 0.2, {Size = UDim2.new(1, 0, 0, RowHeight + 5 + PopupHeight)})
					else
						Tween(Root, 0.2, {Size = UDim2.new(1, 0, 0, RowHeight)}).Completed:Connect(function()
							if not Open then Popup.Visible = false end
						end)
					end
				end

				local function ComputeHeight()
					local Count = #Values
					if Multi then Count = Count + 1 end
					PopupHeight = math.clamp(Count, 1, MaxVisible) * (ItemHeight + 2) + 10
				end

				local function BuildItems()
					for _, Child in ipairs(ItemHolder:GetChildren()) do
						if Child:IsA("GuiObject") then Child:Destroy() end
					end
					ItemRefs = {}
					local Index = 0
					for _, Option in ipairs(Values) do
						Index = Index + 1
						local Item = New("TextButton", {
							Parent = ItemHolder,
							BackgroundColor3 = self.Theme.ElementBackground,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Size = UDim2.new(1, 0, 0, ItemHeight),
							LayoutOrder = Index,
							Text = "",
							AutoButtonColor = false,
							ZIndex = 12,
						}, {New("UICorner", {CornerRadius = UDim.new(0, 5)})})

						local Check = New("TextLabel", {
							Parent = Item,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(6, 0),
							Size = UDim2.fromOffset(14, ItemHeight),
							Font = Enum.Font.GothamBold,
							TextSize = 11,
							Text = "●",
							TextColor3 = self.Theme.Accent,
							TextTransparency = 1,
							ZIndex = 13,
						})
						local ItemLabel = New("TextLabel", {
							Parent = Item,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(22, 0),
							Size = UDim2.new(1, -26, 1, 0),
							Font = Enum.Font.Gotham,
							TextSize = IsMobile and 13 or 12,
							Text = tostring(Option),
							TextColor3 = self.Theme.Text,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							ZIndex = 13,
						})
						self:AddThemeObject(ItemLabel, {TextColor3 = "Text"})

						Item.MouseEnter:Connect(function() Tween(Item, 0.12, {BackgroundTransparency = 0.4}) end)
						Item.MouseLeave:Connect(function() Tween(Item, 0.12, {BackgroundTransparency = 1}) end)
						Item.MouseButton1Click:Connect(function()
							if Multi then
								if Value[Option] then
									Value[Option] = nil
								else
									Value[Option] = true
								end
								RenderChecks()
								UpdateValueCache()
								SelectedLabel.Text = GetDisplayText()
								task.spawn(Callback, GetMultiList())
							else
								Value = Option
								RenderChecks()
								UpdateValueCache()
								SelectedLabel.Text = GetDisplayText()
								SetOpen(false)
								task.spawn(Callback, Value)
							end
						end)

						table.insert(ItemRefs, {Option = Option, Item = Item, Check = Check, ItemLabel = ItemLabel})
					end

					if Multi then
						Index = Index + 1
						local Clear = New("TextButton", {
							Parent = ItemHolder,
							BackgroundColor3 = self.Theme.ElementBackground,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Size = UDim2.new(1, 0, 0, ItemHeight),
							LayoutOrder = Index,
							Text = "",
							AutoButtonColor = false,
							ZIndex = 12,
						}, {New("UICorner", {CornerRadius = UDim.new(0, 5)})})
						local ClearLabel = New("TextLabel", {
							Parent = Clear,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(22, 0),
							Size = UDim2.new(1, -26, 1, 0),
							Font = Enum.Font.Gotham,
							TextSize = IsMobile and 13 or 12,
							Text = "Clear Selections",
							TextColor3 = self.Theme.TextDark,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = 13,
						})
						Clear.MouseEnter:Connect(function() Tween(Clear, 0.12, {BackgroundTransparency = 0.4}) Tween(ClearLabel, 0.12, {TextColor3 = self.Theme.Text}) end)
						Clear.MouseLeave:Connect(function() Tween(Clear, 0.12, {BackgroundTransparency = 1}) Tween(ClearLabel, 0.12, {TextColor3 = self.Theme.TextDark}) end)
						Clear.MouseButton1Click:Connect(function()
							Value = {}
							RenderChecks()
							UpdateValueCache()
							SelectedLabel.Text = GetDisplayText()
							task.spawn(Callback, GetMultiList())
						end)
					end

					ComputeHeight()
					Popup.Size = UDim2.new(1, 0, 0, PopupHeight)
					if Open then
						Root.Size = UDim2.new(1, 0, 0, RowHeight + 5 + PopupHeight)
					end
				end

				function DropdownObj:SetValue(New, Silent)
					if Multi then
						Value = {}
						if type(New) == "table" then
							for _, Item in ipairs(New) do
								Value[Item] = true
							end
						end
					else
						Value = New
					end
					RenderChecks()
					UpdateValueCache()
					SelectedLabel.Text = GetDisplayText()
					if not Silent then
						task.spawn(Callback, Multi and GetMultiList() or Value)
					end
				end
				function DropdownObj:GetValue()
					return Multi and GetMultiList() or Value
				end
				function DropdownObj:Refresh(NewValues)
					Values = NewValues or Values
					BuildItems()
					RenderChecks()
					UpdateValueCache()
					SelectedLabel.Text = GetDisplayText()
				end

				Box.MouseButton1Click:Connect(function()
					SetOpen(not Open)
				end)

				BuildItems()
				RenderChecks()
				SelectedLabel.Text = GetDisplayText()
				self:RegisterFlag(Flag, DropdownObj)
				return DropdownObj
			end

			function Group:AddColorPicker(Info)
				Info = Info or {}
				local Text = Info.Text or "Color Picker"
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end
				local Value = Info.Default or Color3.fromRGB(255, 255, 255)

				local Hue, Sat, Val = Color3.toHSV(Value)
				local Open = false

				local SVSize = IsMobile and 132 or 112
				local InputH = IsMobile and 30 or 26
				local PickerHeight = 8 + SVSize + 8 + InputH + 8

				local Root = New("Frame", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, RowHeight),
					LayoutOrder = NextOrder(),
					ClipsDescendants = true,
					ZIndex = 4,
				})

				local Row = CreateRow(RowHeight)
				Row.Parent = Root
				CreateLabel(Row, Text, -60)

				local Swatch = New("TextButton", {
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(IsMobile and 48 or 44, RowHeight - 8),
					BackgroundColor3 = Value,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 6)}),
					New("UIStroke", {Color = Color3.fromRGB(240, 240, 255), Thickness = 1, Transparency = 0.5}),
				})

				local Picker = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 0, RowHeight + 6),
					Size = UDim2.new(1, 0, 0, PickerHeight),
					BackgroundColor3 = self.Theme.Inline,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 8)}),
					New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.4}),
					New("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}),
				})
				self:AddThemeObject(Picker, {BackgroundColor3 = "Inline"})
				self:AddThemeObject(Picker:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

				local SVRow = New("Frame", {
					Parent = Picker,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, SVSize),
					LayoutOrder = 1,
					ZIndex = 11,
				})

				local SV = New("Frame", {
					Parent = SVRow,
					BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
					BorderSizePixel = 0,
					Size = UDim2.new(1, -26, 1, 0),
					ZIndex = 11,
				}, {New("UICorner", {CornerRadius = UDim.new(0, 6)})})

				New("Frame", {
					Parent = SV,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 12,
				}, {
					New("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(1, 1),
						}),
					}),
				})

				New("Frame", {
					Parent = SV,
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 12,
				}, {
					New("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(1, 0),
						}),
						Rotation = 90,
					}),
				})

				local SVHit = New("Frame", {
					Parent = SVRow,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -26, 1, 0),
					ZIndex = 15,
				})

				local SVCursor = New("Frame", {
					Parent = SV,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(14, 14),
					BackgroundTransparency = 1,
					ZIndex = 16,
				}, {
					New("UICorner", {CornerRadius = UDim.new(1, 0)}),
					New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 2, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
					New("Frame", {
						Size = UDim2.fromOffset(6, 6),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						BackgroundColor3 = Value,
						BorderSizePixel = 0,
						ZIndex = 17,
					}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})}),
				})
				local CursorDot = SVCursor:FindFirstChildWhichIsA("Frame")

				local HueStrip = New("Frame", {
					Parent = SVRow,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.fromOffset(14, SVSize),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					ZIndex = 11,
				}, {
					New("UICorner", {CornerRadius = UDim.new(1, 0)}),
					New("UIGradient", {
						Rotation = 90,
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
							ColorSequenceKeypoint.new(1/6, Color3.fromHSV(1/6, 1, 1)),
							ColorSequenceKeypoint.new(2/6, Color3.fromHSV(2/6, 1, 1)),
							ColorSequenceKeypoint.new(3/6, Color3.fromHSV(3/6, 1, 1)),
							ColorSequenceKeypoint.new(4/6, Color3.fromHSV(4/6, 1, 1)),
							ColorSequenceKeypoint.new(5/6, Color3.fromHSV(5/6, 1, 1)),
							ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
						}),
					}),
				})

				local HueHit = New("Frame", {
					Parent = HueStrip,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 14,
				})

				local HueCursor = New("Frame", {
					Parent = HueStrip,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, Hue, 0),
					Size = UDim2.fromOffset(IsMobile and 20 or 18, 8),
					BackgroundColor3 = Color3.fromHSV(Hue, 1, 1),
					BorderSizePixel = 0,
					ZIndex = 15,
				}, {
					New("UICorner", {CornerRadius = UDim.new(1, 0)}),
					New("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.2}),
				})

				local InputRow = New("Frame", {
					Parent = Picker,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, InputH),
					LayoutOrder = 2,
					ZIndex = 11,
				})

				local Syncing = false

				local function MakeBox(Position, Size, Placeholder)
					local Box = New("TextBox", {
						Parent = InputRow,
						Position = Position,
						Size = Size,
						BackgroundColor3 = self.Theme.Inline,
						BorderSizePixel = 0,
						Font = Enum.Font.Gotham,
						TextSize = SmallFont,
						Text = "",
						TextColor3 = self.Theme.Text,
						PlaceholderText = Placeholder,
						PlaceholderColor3 = self.Theme.TextDark,
						ClearTextOnFocus = false,
						ZIndex = 12,
					}, {New("UICorner", {CornerRadius = UDim.new(0, 4)})})
					self:AddThemeObject(Box, {BackgroundColor3 = "Inline", TextColor3 = "Text"})
					return Box
				end

				local BoxR = MakeBox(UDim2.fromScale(0, 0), UDim2.fromScale(0.2, 1), "R")
				local BoxG = MakeBox(UDim2.fromScale(0.23, 0), UDim2.fromScale(0.2, 1), "G")
				local BoxB = MakeBox(UDim2.fromScale(0.46, 0), UDim2.fromScale(0.2, 1), "B")
				local HexBox = MakeBox(UDim2.fromScale(0.69, 0), UDim2.fromScale(0.31, 1), "#FFFFFF")
				local Boxes = {R = BoxR, G = BoxG, B = BoxB}

				local function SetOpen(State)
					Open = State
					if Open then
						Picker.Visible = true
						Tween(Root, 0.22, {Size = UDim2.new(1, 0, 0, RowHeight + 6 + PickerHeight)})
					else
						Tween(Root, 0.22, {Size = UDim2.new(1, 0, 0, RowHeight)}).Completed:Connect(function()
							if not Open then Picker.Visible = false end
						end)
					end
				end

				local PickerObj = {Type = "ColorPicker", Value = Value}

				local function Update(Silent)
					Value = Color3.fromHSV(Hue, Sat, Val)
					SV.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
					SVCursor.Position = UDim2.new(Sat, 0, 1 - Val, 0)
					HueCursor.Position = UDim2.new(0.5, 0, Hue, 0)
					HueCursor.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
					Swatch.BackgroundColor3 = Value
					CursorDot.BackgroundColor3 = Value
					local R = math.floor(Value.R * 255 + 0.5)
					local G = math.floor(Value.G * 255 + 0.5)
					local B = math.floor(Value.B * 255 + 0.5)
					Syncing = true
					BoxR.Text = tostring(R)
					BoxG.Text = tostring(G)
					BoxB.Text = tostring(B)
					local HexText = string.format("#%02X%02X%02X", R, G, B)
					if HexBox.Text:upper() ~= HexText then
						HexBox.Text = HexText
					end
					Syncing = false
					PickerObj.Value = Value
					if not Silent then task.spawn(Callback, Value) end
				end

				function PickerObj:SetValue(New, Silent)
					if type(New) == "table" then
						New = Color3.fromRGB(New.R or 255, New.G or 255, New.B or 255)
					end
					if typeof(New) ~= "Color3" then return end
					Hue, Sat, Val = Color3.toHSV(New)
					Update(Silent)
				end
				function PickerObj:GetValue()
					return Color3.fromHSV(Hue, Sat, Val)
				end
				function PickerObj:ToggleOpen(State)
					SetOpen(State)
				end

				local SVDragging = false
				local HueDragging = false

				SVHit.InputBegan:Connect(function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
						SVDragging = true
						Sat = math.clamp((Input.Position.X - SV.AbsolutePosition.X) / SV.AbsoluteSize.X, 0, 1)
						Val = 1 - math.clamp((Input.Position.Y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y, 0, 1)
						Update()
						Input.Changed:Connect(function()
							if Input.UserInputState == Enum.UserInputState.End then
								SVDragging = false
							end
						end)
					end
				end)

				HueHit.InputBegan:Connect(function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
						HueDragging = true
						Hue = math.clamp((Input.Position.Y - HueStrip.AbsolutePosition.Y) / HueStrip.AbsoluteSize.Y, 0, 1)
						Update()
						Input.Changed:Connect(function()
							if Input.UserInputState == Enum.UserInputState.End then
								HueDragging = false
							end
						end)
					end
				end)

				UserInputService.InputChanged:Connect(function(Input)
					if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then return end
					if SVDragging then
						Sat = math.clamp((Input.Position.X - SV.AbsolutePosition.X) / SV.AbsoluteSize.X, 0, 1)
						Val = 1 - math.clamp((Input.Position.Y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y, 0, 1)
						Update()
					elseif HueDragging then
						Hue = math.clamp((Input.Position.Y - HueStrip.AbsolutePosition.Y) / HueStrip.AbsoluteSize.Y, 0, 1)
						Update()
					end
				end)

				for Key, Box in pairs(Boxes) do
					Box.FocusLost:Connect(function()
						if Syncing then return end
						local Num = math.clamp(tonumber(Box.Text) or 0, 0, 255)
						local R = math.floor(Value.R * 255 + 0.5)
						local G = math.floor(Value.G * 255 + 0.5)
						local B = math.floor(Value.B * 255 + 0.5)
						if Key == "R" then R = Num elseif Key == "G" then G = Num else B = Num end
						PickerObj:SetValue(Color3.fromRGB(R, G, B))
					end)
				end

				HexBox.FocusLost:Connect(function()
					if Syncing then return end
					local Hex = HexBox.Text:gsub("#", "")
					local R, G, B = Hex:match("^(%x%x)(%x%x)(%x%x)$")
					if R and G and B then
						PickerObj:SetValue(Color3.fromRGB(tonumber(R, 16), tonumber(G, 16), tonumber(B, 16)))
					else
						Update(true)
					end
				end)

				Swatch.MouseButton1Click:Connect(function()
					SetOpen(not Open)
				end)

				Update(true)
				self:RegisterFlag(Flag, PickerObj)
				return PickerObj
			end

			function Group:AddKeybind(Info)
				Info = Info or {}
				local Text = Info.Text or "Keybind"
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end
				local Mode = Info.Mode or "Toggle"
				local Value = Info.Default or Enum.KeyCode.Unknown
				local Active = false
				local Binding = false

				local Root = CreateRow(RowHeight)
				CreateLabel(Root, Text, -(IsMobile and 160 or 148))

				local BindBtn = New("TextButton", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -(IsMobile and 70 or 62), 0.5, 0),
					Size = UDim2.fromOffset(IsMobile and 84 or 76, RowHeight - 8),
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					Font = Enum.Font.GothamMedium,
					TextSize = SmallFont + 1,
					Text = Value.Name ~= "Unknown" and Value.Name or "None",
					TextColor3 = self.Theme.TextDark,
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 5)}),
					New("UIStroke", {Color = self.Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(BindBtn, {BackgroundColor3 = "Inline", TextColor3 = "TextDark"})

				local ModeBtn = New("TextButton", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(IsMobile and 60 or 52, RowHeight - 8),
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					Font = Enum.Font.GothamMedium,
					TextSize = SmallFont + 1,
					Text = Mode,
					TextColor3 = self.Theme.TextDark,
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 5)}),
					New("UIStroke", {Color = self.Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(ModeBtn, {BackgroundColor3 = "Inline", TextColor3 = "TextDark"})

				local BindStroke = BindBtn:FindFirstChildWhichIsA("UIStroke")

				local function Render()
					Tween(BindBtn, 0.15, {TextColor3 = Active and self.Theme.Accent or self.Theme.TextDark})
					Tween(BindStroke, 0.15, {Color = Active and self.Theme.Accent or self.Theme.ElementStroke})
				end

				BindBtn.MouseButton1Click:Connect(function()
					if Binding then return end
					Binding = true
					BindBtn.Text = "..."
					local Connection
					Connection = UserInputService.InputBegan:Connect(function(Input)
						if Input.UserInputType == Enum.UserInputType.Keyboard then
							if Input.KeyCode == Enum.KeyCode.Escape then
								Value = Enum.KeyCode.Unknown
								BindBtn.Text = "None"
							else
								Value = Input.KeyCode
								BindBtn.Text = Value.Name
							end
							Binding = false
							Connection:Disconnect()
						end
					end)
				end)

				ModeBtn.MouseButton1Click:Connect(function()
					Mode = Mode == "Toggle" and "Hold" or Mode == "Hold" and "Always" or "Toggle"
					ModeBtn.Text = Mode
					Active = false
					Render()
				end)

				UserInputService.InputBegan:Connect(function(Input, GameProcessed)
					if Binding or GameProcessed then return end
					if Input.UserInputType ~= Enum.UserInputType.Keyboard then return end
					if Input.KeyCode ~= Value then return end
					if Mode == "Hold" then
						if not Active then
							Active = true
							Render()
							task.spawn(Callback, true)
						end
					elseif Mode == "Toggle" then
						Active = not Active
						Render()
						task.spawn(Callback, Active)
					elseif Mode == "Always" then
						Active = not Active
						Render()
						task.spawn(Callback, Active)
					end
				end)

				UserInputService.InputEnded:Connect(function(Input)
					if Mode ~= "Hold" then return end
					if Input.UserInputType ~= Enum.UserInputType.Keyboard then return end
					if Input.KeyCode ~= Value then return end
					if Active then
						Active = false
						Render()
						task.spawn(Callback, false)
					end
				end)

				local KeybindObj = {Type = "Keybind", Value = Value.Name}

				function KeybindObj:SetValue(New, Silent)
					if typeof(New) == "EnumItem" then
						Value = New
					elseif type(New) == "string" and Enum.KeyCode[New] then
						Value = Enum.KeyCode[New]
					else
						Value = Enum.KeyCode.Unknown
					end
					BindBtn.Text = Value.Name ~= "Unknown" and Value.Name or "None"
					self.Value = Value.Name
				end
				function KeybindObj:GetValue()
					return Value.Name
				end

				self:RegisterFlag(Flag, KeybindObj)
				return KeybindObj
			end

			function Group:AddTextbox(Info)
				Info = Info or {}
				local Text = Info.Text or "Textbox"
				local Flag = Info.Flag or Text
				local Default = Info.Default or ""
				local Placeholder = Info.Placeholder or "..."
				local Callback = Info.Callback or function() end

				local Root = CreateRow(RowHeight)
				CreateLabel(Root, Text, -(IsMobile and 152 or 172))

				local Box = New("TextBox", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(IsMobile and 140 or 160, RowHeight - 8),
					BackgroundColor3 = self.Theme.Inline,
					BorderSizePixel = 0,
					Font = Enum.Font.Gotham,
					TextSize = SmallFont + 1,
					Text = Default,
					TextColor3 = self.Theme.Text,
					PlaceholderText = Placeholder,
					PlaceholderColor3 = self.Theme.TextDark,
					ClearTextOnFocus = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 5)}),
					New("UIPadding", {PaddingLeft = UDim.new(0, 6)}),
				})
				self:AddThemeObject(Box, {BackgroundColor3 = "Inline", TextColor3 = "Text"})

				Box.FocusLost:Connect(function(EnterPressed)
					task.spawn(Callback, Box.Text, EnterPressed)
				end)

				local TextboxObj = {Type = "Textbox", Value = Default}
				function TextboxObj:SetValue(New)
					Box.Text = tostring(New or "")
					self.Value = Box.Text
				end
				function TextboxObj:GetValue()
					return Box.Text
				end

				self:RegisterFlag(Flag, TextboxObj)
				return TextboxObj
			end

			function Group:AddLabel(Text)
				local Label = New("TextLabel", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 18),
					LayoutOrder = NextOrder(),
					Font = Enum.Font.Gotham,
					TextSize = FontSize,
					Text = tostring(Text),
					TextColor3 = self.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					ZIndex = 4,
				})
				self:AddThemeObject(Label, {TextColor3 = "Text"})
				local LabelObj = {Type = "Label"}
				function LabelObj:SetValue(New) Label.Text = tostring(New) end
				function LabelObj:GetValue() return Label.Text end
				return LabelObj
			end

			function Group:AddDivider()
				local Root = New("Frame", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 6),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				})
				New("Frame", {
					Parent = Root,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = self.Theme.Outline,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					ZIndex = 5,
				})
				local DividerObj = {Type = "Divider"}
				function DividerObj:SetValue() end
				function DividerObj:GetValue() return true end
				return DividerObj
			end

			return Group
		end

		table.insert(OpenTabs, Tab)
		return Tab
	end

	table.insert(self.ThemeObjects, {
		Object = BackgroundImageLabel,
		Properties = {Image = "BackgroundImage"},
	})
	local _origUpdateTheme = self.UpdateTheme
	function self:UpdateTheme()
		_origUpdateTheme(self)
		RefreshBackgroundImage()
	end

	task.delay(0.15, function()
		local Progress = TweenService:Create(BarFill, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Size = UDim2.new(1, 0, 1, 0)})
		Progress:Play()
		Progress.Completed:Connect(function()
			task.wait(0.15)
			local Fade = Tween(LoaderHolder, 0.3, {GroupTransparency = 1})
			Tween(Loader, 0.35, {BackgroundTransparency = 1})
			Fade.Completed:Connect(function()
				Loader:Destroy()
				Main.Visible = true
				Tween(Main, 0.35, {BackgroundTransparency = 0.3})
				Tween(MainScale, 0.35, {Scale = 1})
			end)
		end)
	end)

	return Window
end

return Library