local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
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

local function GetViewport()
	local Camera = workspace.CurrentCamera
	local Viewport = Camera and Camera.ViewportSize or Vector2.new(1280, 720)
	if Viewport.X < 1 or Viewport.Y < 1 then
		Viewport = Vector2.new(1280, 720)
	end
	return Viewport
end

local STYLE_MOONLIGHT = "MoonLight"
local STYLE_OBSIDIAN = "Obsidian"

local STYLE_ALIASES = {
	moonlight = STYLE_MOONLIGHT,
	["moon light"] = STYLE_MOONLIGHT,
	moon = STYLE_MOONLIGHT,
	obsidian = STYLE_OBSIDIAN,
	obsidan = STYLE_OBSIDIAN,
}

local function NormalizeStyle(Name)
	if type(Name) ~= "string" then
		return nil
	end
	return STYLE_ALIASES[string.lower(Name)]
end

local StylePalettes = {
	[STYLE_MOONLIGHT] = {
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
	},
	[STYLE_OBSIDIAN] = {
		Background = Color3.fromRGB(15, 15, 15),
		PageBackground = Color3.fromRGB(16, 16, 16),
		Outline = Color3.fromRGB(40, 40, 40),
		Inline = Color3.fromRGB(25, 25, 25),
		ElementBackground = Color3.fromRGB(30, 30, 30),
		ElementStroke = Color3.fromRGB(40, 40, 40),
		Text = Color3.fromRGB(255, 255, 255),
		TextDark = Color3.fromRGB(128, 128, 128),
		Accent = Color3.fromRGB(125, 85, 255),
		AccentDark = Color3.fromRGB(95, 60, 215),
	},
}

local Library = {
	Version = "2.1.0",
	IsMobile = IsMobile,
	IsPC = not IsMobile,
	Open = true,
	IsLocked = false,
	ToggleKeybind = Enum.KeyCode.RightShift,
	Flags = {},
	ThemeObjects = {},
	Signals = {ThemeChanged = Signal.new()},
	Style = STYLE_MOONLIGHT,
	ActiveTheme = STYLE_MOONLIGHT,
	SnowEnabled = true,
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

local function ComputeMetrics(Style)
	local Viewport = GetViewport()

	if Style == STYLE_OBSIDIAN then
		local MaxX = math.max(1, Viewport.X - 64)
		local MaxY = math.max(1, Viewport.Y - 64)
		local MinW = math.min(480, MaxX)
		local MinH = math.min(IsMobile and 240 or 360, MaxY)
		local Width = math.clamp(720, MinW, MaxX)
		local Height = math.clamp(600, MinH, MaxY)
		-- Obsidian's window is already clamped to the viewport; its 0.8 scale
		-- only applies to the loading screen, so the window scale stays 1.
		local Scale = 1

		return {
			Style = Style,
			IsObsidian = true,
			RowHeight = 18,
			ItemHeight = 20,
			ButtonHeight = 21,
			SliderHeight = 33,
			SidebarWidth = math.max(64, math.floor(Width * 0.3)),
			TopbarHeight = 48,
			FooterHeight = 20,
			FontSize = 14,
			SmallFont = 13,
			MainW = Width,
			MainH = Height,
			MainSize = UDim2.fromOffset(Width, Height),
			Scale = Scale,
			Corner = 4,
			Font = Enum.Font.Code,
			FontBold = Enum.Font.Code,
			ToggleW = 32,
			ToggleH = 18,
			ToggleKnob = 14,
		}
	end

	local Width, Height
	if IsMobile then
		Width = math.clamp(Viewport.X - 20, 300, 460)
		Height = math.clamp(Viewport.Y - 140, 380, 640)
	else
		Width, Height = 600, 440
	end

	return {
		Style = Style,
		IsObsidian = false,
		RowHeight = IsMobile and 32 or 27,
		ItemHeight = IsMobile and 28 or 23,
		ButtonHeight = IsMobile and 32 or 27,
		SliderHeight = IsMobile and 44 or 38,
		SidebarWidth = IsMobile and 112 or 148,
		TopbarHeight = IsMobile and 40 or 38,
		FooterHeight = 0,
		FontSize = IsMobile and 14 or 13,
		SmallFont = IsMobile and 12 or 11,
		MainW = Width,
		MainH = Height,
		MainSize = UDim2.fromOffset(Width, Height),
		Scale = 1,
		Corner = 12,
		Font = Enum.Font.Gotham,
		FontBold = Enum.Font.GothamBold,
		ToggleW = IsMobile and 46 or 40,
		ToggleH = IsMobile and 24 or 20,
		ToggleKnob = IsMobile and 18 or 15,
	}
end

Library.Metrics = ComputeMetrics(STYLE_MOONLIGHT)

local function New(ClassName, Properties, Children)
	local Object = Instance.new(ClassName)
	for Property, Value in pairs(Properties or {}) do
		if Value ~= nil then
			Object[Property] = Value
		end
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
	if not Lucide then
		return false
	end
	local Data = Lucide.GetAsset(Name)
	if not Data or not Data.Url then
		return false
	end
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

local function Track(Connection)
	table.insert(Library._Connections, Connection)
	return Connection
end

local function MakeDraggable(Handle, Target, LockRef)
	local Dragging = false
	local DragStart, StartPos

	local function GetScale()
		local ScaleObj = Target:FindFirstChildOfClass("UIScale")
		local Scale = ScaleObj and ScaleObj.Scale or 1
		if Scale <= 0 then
			Scale = 1
		end
		return Scale
	end

	Handle.InputBegan:Connect(function(Input)
		if LockRef and LockRef.IsLocked then
			return
		end
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			Dragging = true
			DragStart = Input.Position
			StartPos = Target.Position
			local Connection
			Connection = Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					Dragging = false
					if Connection then
						Connection:Disconnect()
					end
				end
			end)
		end
	end)

	Track(UserInputService.InputChanged:Connect(function(Input)
		if not Dragging then
			return
		end
		if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local Delta = (Input.Position - DragStart) / GetScale()
		Target.Position = UDim2.new(
			StartPos.X.Scale,
			StartPos.X.Offset + Delta.X,
			StartPos.Y.Scale,
			StartPos.Y.Offset + Delta.Y
		)
	end))
end

function Library:AddThemeObject(Object, Properties)
	if not Object then
		return Object
	end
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
	if self._RefreshBackground then
		pcall(self._RefreshBackground)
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

function Library:GetStyleList()
	return {STYLE_MOONLIGHT, STYLE_OBSIDIAN}
end

function Library:ApplyStylePalette()
	local Palette = StylePalettes[self.Style] or StylePalettes[STYLE_MOONLIGHT]
	for Key, Value in pairs(Palette) do
		self.Theme[Key] = Value
	end
	self:UpdateTheme()
end

function Library:SetStyle(Name, Silent)
	local Normalized = NormalizeStyle(Name)
	if not Normalized then
		return false
	end
	if self.Style == Normalized then
		return true
	end

	self.Style = Normalized

	local DefaultTheme = self.ActiveTheme == nil
		or self.ActiveTheme == STYLE_MOONLIGHT
		or self.ActiveTheme == STYLE_OBSIDIAN

	if DefaultTheme then
		self.ActiveTheme = Normalized
		self:ApplyStylePalette()
	end

	if not Silent and type(self.OnStyleChange) == "function" then
		task.spawn(self.OnStyleChange, Normalized)
	end
	return true
end

function Library:SetSnowEnabled(State)
	State = State and true or false
	self.SnowEnabled = State

	local Snow = self._Snow
	if not Snow or not Snow.Container or not Snow.Container.Parent then
		return
	end

	Snow.Container.Visible = State

	if State then
		if not Snow.Connection then
			Snow.Connection = Track(RunService.RenderStepped:Connect(function(Delta)
				local Container = Snow.Container
				if not Container or not Container.Parent or not Container.Visible then
					return
				end
				local Absolute = Container.AbsoluteSize
				if Absolute.X < 1 or Absolute.Y < 1 then
					return
				end
				local Scale = (Library.Metrics and Library.Metrics.Scale) or 1
				local W = Absolute.X / Scale
				local H = Absolute.Y / Scale
				local Now = os.clock()
				for _, Flake in ipairs(Snow.Flakes) do
					Flake.Y = Flake.Y + Flake.Speed * Delta
					Flake.Rotation = (Flake.Rotation or 0) + (Flake.Spin or 0) * Delta
					if Flake.Y > H + 40 then
						Flake.Y = -math.random(20, 80)
						Flake.X = math.random(0, math.max(1, math.floor(W)))
					end
					local X = Flake.X + math.sin(Now * Flake.DriftSpeed + Flake.Phase) * Flake.Drift
					Flake.Obj.Position = UDim2.fromOffset(X, Flake.Y)
					Flake.Obj.Rotation = Flake.Rotation
				end
			end))
		end
	elseif Snow.Connection then
		Snow.Connection:Disconnect()
		Snow.Connection = nil
	end
end

function Library:SetMobileButtonVisible(State)
	if self._MobileButton then
		self._MobileButton.Visible = State and true or false
	end
end

function Library:SetBlur(State)
	local Effects = {}
	for _, Child in ipairs(Lighting:GetChildren()) do
		if Child:IsA("BlurEffect") and Child.Name == "MoonLightBlur" then
			table.insert(Effects, Child)
		end
	end

	if State then
		local Blur = Effects[1]
		if not Blur then
			Blur = Instance.new("BlurEffect")
			Blur.Name = "MoonLightBlur"
			Blur.Parent = Lighting
		end
		Blur.Size = 18
		for Index = 2, #Effects do
			Effects[Index]:Destroy()
		end
	else
		for _, Effect in ipairs(Effects) do
			Effect:Destroy()
		end
	end
end

local function CreateSnowflake(Parent)
	local Base = math.random(5, 12)
	local Holder = New("Frame", {
		Parent = Parent,
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(Base * 1.8, Base * 1.8),
		ZIndex = 41,
	})
	local Alpha = math.random(20, 65) / 100
	local Thickness = math.max(1, math.floor(Base * 0.17))
	for Index = 1, 3 do
		local Angle = (Index - 1) * 60
		New("Frame", {
			Parent = Holder,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(Base, Thickness),
			Rotation = Angle,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = Alpha,
			BorderSizePixel = 0,
			ZIndex = 42,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

		if Base >= 7 then
			for Sign = 1, 2 do
				local Direction = Sign == 1 and 1 or -1
				local BranchAngle = Angle + Direction * 45
				local BranchLength = math.max(2, Base * 0.36)
				local Radians = math.rad(BranchAngle)
				local Distance = Base * 0.31
				New("Frame", {
					Parent = Holder,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, math.cos(Radians) * Distance, 0.5, math.sin(Radians) * Distance),
					Size = UDim2.fromOffset(BranchLength, math.max(1, Thickness - 1)),
					Rotation = BranchAngle,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = Alpha,
					BorderSizePixel = 0,
					ZIndex = 42,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
			end
		end
	end
	return Holder
end

function Library:Notify(Info)
	Info = Info or {}
	local Container = self._NotifyGui
	if not Container or not Container.Parent then
		return nil
	end

	local IsObsidian = self.Style == STYLE_OBSIDIAN
	local Duration = tonumber(Info.Duration) or 4
	if Duration <= 0 then
		Duration = 4
	end

	self._NotifyId = (self._NotifyId or 0) + 1
	local Id = self._NotifyId

	local Card = New("CanvasGroup", {
		Parent = Container,
		BackgroundColor3 = self.Theme.Background,
		BackgroundTransparency = IsObsidian and 0.05 or 0.25,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		GroupTransparency = 1,
		LayoutOrder = -Id,
		Position = UDim2.fromOffset(40, 0),
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 4 or 8)}),
		New("UIStroke", {Color = self.Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIPadding", {PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}),
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5)}),
	})
	self:AddThemeObject(Card, {BackgroundColor3 = "Background"})
	self:AddThemeObject(Card:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	local Body = New("Frame", {
		Parent = Card,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, {
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}),
	})

	local TitleRow = New("Frame", {
		Parent = Body,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 15),
		LayoutOrder = 1,
	})

	if Info.Icon ~= false then
		CreateIcon(TitleRow, Info.Icon or "bell", 13, self.Theme.Accent)
	end

	local TextOffset = 0
	local IconImage = TitleRow:FindFirstChildWhichIsA("ImageLabel")
	if IconImage then
		IconImage.Position = UDim2.fromOffset(0, 1)
		IconImage.AnchorPoint = Vector2.new(0, 0)
		TextOffset = 17
	end

	local TitleLabel = New("TextLabel", {
		Parent = TitleRow,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(TextOffset, 0),
		Size = UDim2.new(1, -(TextOffset + 16), 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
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
			LayoutOrder = 2,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			Text = Info.Content,
			TextColor3 = self.Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		})
		self:AddThemeObject(ContentLabel, {TextColor3 = "TextDark"})
	end

	local Closed = false
	local ProgressTween
	local function Close()
		if Closed or not Card.Parent then
			return
		end
		Closed = true
		if ProgressTween then
			pcall(function()
				ProgressTween:Cancel()
			end)
		end
		Tween(Card, 0.22, {GroupTransparency = 1, Position = UDim2.fromOffset(40, 0)})
		task.delay(0.24, function()
			if Card.Parent then
				Card:Destroy()
			end
		end)
	end

	local CloseBtn = New("TextButton", {
		Parent = TitleRow,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(15, 15),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		Text = "×",
		TextColor3 = self.Theme.TextDark,
	})
	CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, 0.12, {TextColor3 = self.Theme.Accent}) end)
	CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, 0.12, {TextColor3 = self.Theme.TextDark}) end)
	CloseBtn.MouseButton1Click:Connect(Close)

	local TrackBar = New("Frame", {
		Parent = Card,
		Name = "ProgressBar",
		BackgroundColor3 = self.Theme.Inline,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2),
		LayoutOrder = 2,
	}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

	local Progress = New("Frame", {
		Parent = TrackBar,
		BackgroundColor3 = self.Theme.Accent,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

	Tween(Card, 0.28, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
	ProgressTween = TweenService:Create(
		Progress,
		TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
		{Size = UDim2.fromScale(0, 1)}
	)
	ProgressTween:Play()

	task.delay(Duration, Close)

	return {Close = Close, Card = Card}
end

function Library:CreateWindow(Options)
	Options = Options or {}

	if self._Window and not self._Window._Destroyed then
		pcall(function()
			self._Window:Unload()
		end)
	end

	for Index = #self.ThemeObjects, 1, -1 do
		local Entry = self.ThemeObjects[Index]
		if not Entry.Object or not Entry.Object.Parent then
			table.remove(self.ThemeObjects, Index)
		end
	end

	if Options.Style then
		self:SetStyle(Options.Style, true)
	end

	local Title = Options.Title or "MoonLight"
	local SubTitle = Options.SubTitle or "v" .. self.Version
	local TitleIcon = Options.Icon or ""
	self.ToggleKeybind = Options.Keybind or Enum.KeyCode.RightShift
	self.Theme.BackgroundImage = Options.BackgroundImage or self.Theme.BackgroundImage

	local Style = self.Style
	local M = ComputeMetrics(Style)
	local IsObsidian = M.IsObsidian
	self.Metrics = M
	self.Open = true

	local Theme = self.Theme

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
		ScreenGui.Destroying:Connect(function()
			Library:SetBlur(false)
		end)
	end)

	self:SetBlur(true)

	local NotifyContainer = New("Frame", {
		Name = "Notifications",
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 8),
		Size = UDim2.fromOffset(IsMobile and 190 or 230, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right}),
	})
	self._NotifyGui = NotifyContainer

	local Watermark = New("CanvasGroup", {
		Name = "Watermark",
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
	}, {
		New("UICorner", {CornerRadius = UDim.new(1, 0)}),
		New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
		New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
	})
	self:AddThemeObject(Watermark, {BackgroundColor3 = "Background"})
	self:AddThemeObject(Watermark:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	CreateIcon(Watermark, "moon", 14, Theme.Accent)

	local WatermarkTitle = New("TextLabel", {
		Parent = Watermark,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 2,
		Font = M.FontBold,
		TextSize = 12,
		Text = Title,
		TextColor3 = Color3.fromRGB(255, 255, 255),
	})
	self:AddThemeObject(WatermarkTitle, {TextColor3 = "Text"})

	local WatermarkStats = New("TextLabel", {
		Parent = Watermark,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = 3,
		Font = M.Font,
		TextSize = 11,
		Text = "...",
		TextColor3 = Theme.TextDark,
	})
	self:AddThemeObject(WatermarkStats, {TextColor3 = "TextDark"})

	MakeDraggable(Watermark, Watermark, nil)

	do
		local Acc, Frames = 0, 0
		Track(RunService.RenderStepped:Connect(function(Delta)
			Acc = Acc + Delta
			Frames = Frames + 1
			if Acc >= 0.5 then
				local Fps = math.floor(Frames / Acc + 0.5)
				Acc, Frames = 0, 0
				local Ping = 0
				pcall(function()
					Ping = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)
				end)
				WatermarkStats.Text = Fps .. " FPS | " .. Ping .. " ms | " .. os.date("%H:%M:%S")
			end
		end))
	end

	local MainSize = M.MainSize

	local Main = New(IsObsidian and "TextButton" or "Frame", {
		Name = "Main",
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = MainSize,
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = IsObsidian and 0 or 0.55,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		AutoButtonColor = IsObsidian and false or nil,
		Text = IsObsidian and "" or nil,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, M.Corner)}),
		New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = IsObsidian and 0 or 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
	})
	self:AddThemeObject(Main, {BackgroundColor3 = "Background"})
	self:AddThemeObject(Main:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	if not IsObsidian then
		New("UIGradient", {
			Parent = Main,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.92),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(1, 0.9),
			}),
			Rotation = 90,
		})
	end

	local BackgroundImageLabel = New("ImageLabel", {
		Name = "BackgroundImage",
		Parent = Main,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ScaleType = Enum.ScaleType.Crop,
		Image = Theme.BackgroundImage,
		ImageTransparency = Theme.BackgroundImage ~= "" and 0.35 or 1,
		ZIndex = 0,
	})
	local MainCorner = Main:FindFirstChildWhichIsA("UICorner")
	if MainCorner then
		MainCorner:Clone().Parent = BackgroundImageLabel
	end
	self:AddThemeObject(BackgroundImageLabel, {Image = "BackgroundImage"})

	local MainScale = New("UIScale", {Parent = Main, Scale = M.Scale * 0.96})

	local function RefreshBackgroundImage()
		local Image = Library.Theme.BackgroundImage or ""
		BackgroundImageLabel.Image = Image
		BackgroundImageLabel.ImageTransparency = Image ~= "" and 0.35 or 1
	end
	RefreshBackgroundImage()
	Library._RefreshBackground = RefreshBackgroundImage

	local TopbarHeight = M.TopbarHeight
	local SidebarWidth = M.SidebarWidth

	local Topbar = New("Frame", {
		Parent = Main,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		ZIndex = 2,
	})
	MakeDraggable(Topbar, Main, Library)

	local TopButtonSize = IsMobile and 24 or 22
	if IsObsidian then
		TopButtonSize = 22
	end

	local function TopButton(Offset, IconName, FallbackText)
		local Button = New("TextButton", {
			Parent = Topbar,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, Offset, 0.5, 0),
			Size = UDim2.fromOffset(TopButtonSize, TopButtonSize),
			BackgroundColor3 = Theme.Inline,
			BackgroundTransparency = IsObsidian and 1 or 0.4,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		}, {New("UICorner", {CornerRadius = UDim.new(IsObsidian and 0 or 1, 0)})})

		local IconImage = CreateIcon(Button, IconName, IsObsidian and 15 or 12, Theme.TextDark)
		local Fallback
		if not IconImage then
			Fallback = New("TextLabel", {
				Parent = Button,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Font = M.FontBold,
				TextSize = 12,
				Text = FallbackText,
				TextColor3 = Theme.TextDark,
			})
		end

		local function Tint(Color, Transparency)
			if IconImage then
				Tween(IconImage, 0.15, {ImageColor3 = Color, ImageTransparency = Transparency or 0})
			elseif Fallback then
				Tween(Fallback, 0.15, {TextColor3 = Color, TextTransparency = Transparency or 0})
			end
		end

		Button.MouseEnter:Connect(function()
			Tint(Library.Theme.Accent)
		end)
		Button.MouseLeave:Connect(function()
			Tint(Library.IsLocked and Library.Theme.Accent or Library.Theme.TextDark)
		end)
		return Button, Tint
	end

	local LockBtn, LockTint = TopButton(-62, "lock-open", "L")
	local MinBtn, MinTint = TopButton(-34, "minus", "-")
	local CloseBtn, CloseTint = TopButton(-8, "x", "X")

	local function RefreshLockVisual()
		local Design = IsObsidian and 15 or 12
		local IconImage = LockBtn:FindFirstChildWhichIsA("ImageLabel")
		if IconImage then
			SetIcon(IconImage, Library.IsLocked and "lock" or "lock-open")
			IconImage.ImageColor3 = Library.IsLocked and Library.Theme.Accent or Library.Theme.TextDark
			IconImage.Size = UDim2.fromOffset(Design, Design)
		else
			local Fallback = LockBtn:FindFirstChildWhichIsA("TextLabel")
			if Fallback then
				Fallback.Text = Library.IsLocked and "L" or "U"
				Fallback.TextSize = 10
				Fallback.TextColor3 = Library.IsLocked and Library.Theme.Accent or Library.Theme.TextDark
			end
		end
	end

	LockBtn.MouseButton1Click:Connect(function()
		Library:SetLocked(not Library.IsLocked)
		RefreshLockVisual()
		if Library.IsLocked then
			Library:Notify({Title = "UI Locked", Content = "Window dragging has been disabled.", Icon = "lock", Duration = 2.5})
		end
	end)

	local Sidebar
	local PageContainer
	local Footer
	local HeaderLine
	local Divider

	if IsObsidian then
		local TitleHolder = New("Frame", {
			Parent = Topbar,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, SidebarWidth, 1, 0),
		})

		if TitleIcon ~= "" then
			local IconImage = New("ImageLabel", {
				Parent = TitleHolder,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromOffset(12, 0.5),
				Size = UDim2.fromOffset(24, 24),
				Image = TitleIcon,
				ZIndex = 2,
			})
			IconImage.Position = UDim2.new(0, 12, 0.5, 0)
		elseif CreateIcon(TitleHolder, "moon", 20, Theme.Accent) then
			local IconImage = TitleHolder:FindFirstChildWhichIsA("ImageLabel")
			IconImage.AnchorPoint = Vector2.new(0, 0.5)
			IconImage.Position = UDim2.new(0, 12, 0.5, 0)
		end

		local HasIcon = TitleHolder:FindFirstChildWhichIsA("ImageLabel") ~= nil
		local TitleLabel = New("TextLabel", {
			Parent = TitleHolder,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(HasIcon and 42 or 12, 0),
			Size = UDim2.new(1, -(HasIcon and 50 or 20), 1, 0),
			Font = M.FontBold,
			TextSize = 18,
			Text = Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})
		self:AddThemeObject(TitleLabel, {TextColor3 = "Text"})

		local SubTitleLabel = New("TextLabel", {
			Parent = Topbar,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -92, 0.5, 0),
			Size = UDim2.fromOffset(90, 16),
			BackgroundTransparency = 1,
			Font = M.Font,
			TextSize = 11,
			Text = SubTitle,
			TextColor3 = Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})
		self:AddThemeObject(SubTitleLabel, {TextColor3 = "TextDark"})

		HeaderLine = New("Frame", {
			Parent = Main,
			Position = UDim2.new(0, 0, 0, TopbarHeight),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.Outline,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		self:AddThemeObject(HeaderLine, {BackgroundColor3 = "Outline"})

		Divider = New("Frame", {
			Parent = Main,
			Position = UDim2.fromOffset(SidebarWidth, 0),
			Size = UDim2.new(0, 1, 1, -(M.FooterHeight + 1)),
			BackgroundColor3 = Theme.Outline,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		self:AddThemeObject(Divider, {BackgroundColor3 = "Outline"})

		Sidebar = New("ScrollingFrame", {
			Parent = Main,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, TopbarHeight + 1),
			Size = UDim2.new(0, SidebarWidth, 1, -(TopbarHeight + 2 + M.FooterHeight)),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ZIndex = 2,
		}, {
			New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}),
		})

		PageContainer = New("Frame", {
			Parent = Main,
			BackgroundColor3 = Theme.PageBackground,
			BackgroundTransparency = 0,
			Position = UDim2.fromOffset(SidebarWidth + 1, TopbarHeight + 1),
			Size = UDim2.new(1, -(SidebarWidth + 1), 1, -(TopbarHeight + 2 + M.FooterHeight)),
			ZIndex = 2,
		}, {
			New("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}),
		})
		self:AddThemeObject(PageContainer, {BackgroundColor3 = "PageBackground"})

		Footer = New("Frame", {
			Parent = Main,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, M.FooterHeight),
			BackgroundColor3 = Theme.PageBackground,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		self:AddThemeObject(Footer, {BackgroundColor3 = "PageBackground"})

		New("Frame", {
			Parent = Footer,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.Outline,
			BorderSizePixel = 0,
			ZIndex = 3,
		})

		New("TextLabel", {
			Parent = Footer,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = M.Font,
			TextSize = 12,
			Text = Title .. "  •  " .. SubTitle,
			TextColor3 = Theme.TextDark,
			TextTransparency = 0.4,
			ZIndex = 3,
		})
	else
		local TitleOffset = 12
		if TitleIcon ~= "" then
			local IconImage = New("ImageLabel", {
				Parent = Topbar,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Size = UDim2.fromOffset(20, 20),
				Image = TitleIcon,
				ZIndex = 2,
			})
			TitleOffset = 36
		end

		local TitleLabel = New("TextLabel", {
			Parent = Topbar,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(TitleOffset, 0),
			Size = UDim2.new(1, -(TitleOffset + 160), 1, 0),
			Font = M.FontBold,
			TextSize = IsMobile and 15 or 16,
			Text = Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 2,
		}, {
			New("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 160, 255)),
					ColorSequenceKeypoint.new(1, Theme.Accent),
				}),
			}),
		})

		local SubTitleLabel = New("TextLabel", {
			Parent = Topbar,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -92, 0.5, 0),
			Size = UDim2.fromOffset(56, 16),
			BackgroundTransparency = 1,
			Font = M.Font,
			TextSize = M.SmallFont,
			Text = SubTitle,
			TextColor3 = Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 2,
		})
		self:AddThemeObject(SubTitleLabel, {TextColor3 = "TextDark"})

		New("Frame", {
			Parent = Main,
			Position = UDim2.new(0, 0, 0, TopbarHeight),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.Outline,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		New("Frame", {
			Parent = Main,
			Position = UDim2.new(0, 0, 0, TopbarHeight + 1),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 2,
		})

		Sidebar = New("Frame", {
			Parent = Main,
			Position = UDim2.new(0, 8, 0, TopbarHeight + 10),
			Size = UDim2.new(0, SidebarWidth, 1, -(TopbarHeight + 18)),
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {
			New("UICorner", {CornerRadius = UDim.new(0, 10)}),
			New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
			New("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}),
			New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)}),
		})
		self:AddThemeObject(Sidebar, {BackgroundColor3 = "Background"})
		self:AddThemeObject(Sidebar:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

		PageContainer = New("Frame", {
			Parent = Main,
			Position = UDim2.new(0, 16 + SidebarWidth, 0, TopbarHeight + 10),
			Size = UDim2.new(1, -(SidebarWidth + 24), 1, -(TopbarHeight + 18)),
			BackgroundTransparency = 1,
			ZIndex = 2,
		})
	end

	local Minimized = false
	local MinimizeParts = {Sidebar, PageContainer, Footer, Divider, HeaderLine}

	MinBtn.MouseButton1Click:Connect(function()
		Minimized = not Minimized
		if IsObsidian then
			for _, Part in ipairs(MinimizeParts) do
				if Part then
					Part.Visible = not Minimized
				end
			end
		end
		Tween(Main, 0.25, {
			Size = Minimized and UDim2.fromOffset(M.MainW, TopbarHeight) or MainSize,
		})
	end)

	local SnowContainer = New("Frame", {
		Name = "Snow",
		Parent = Main,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 40,
	})
	self._Snow = {Container = SnowContainer, Flakes = {}, Connection = nil}

	do
		local Count = IsMobile and 34 or 52
		for _ = 1, Count do
			local FlakeObject = CreateSnowflake(SnowContainer)
			table.insert(self._Snow.Flakes, {
				Obj = FlakeObject,
				X = math.random(0, 1600),
				Y = math.random(-200, 900),
				Speed = math.random(25, 85),
				Drift = math.random(8, 36),
				DriftSpeed = math.random(4, 14) / 10,
				Phase = math.random(0, 100) / 10,
				Rotation = math.random(0, 360),
				Spin = math.random(-30, 30),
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
			Size = UDim2.fromOffset(56, 56),
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Text = "Close",
			Font = M.FontBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			AutoButtonColor = false,
			ZIndex = 95,
		}, {
			New("UICorner", {CornerRadius = UDim.new(1, 0)}),
			New("UIStroke", {Color = Theme.Accent, Thickness = 1, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		})
		self:AddThemeObject(MobileButton, {BackgroundColor3 = "Background"})
		MakeDraggable(MobileButton, MobileButton, nil)
		self._MobileButton = MobileButton
	end

	CloseBtn.MouseButton1Click:Connect(function()
		if Library.Open then
			Library:Toggle()
		end
	end)

	local Loader = New("Frame", {
		Parent = ScreenGui,
		BackgroundColor3 = IsObsidian and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(5, 5, 9),
		BackgroundTransparency = 0.05,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 100,
	})

	local LoaderHolder = New("CanvasGroup", {
		Parent = Loader,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})

	do
		local LogoIcon = CreateIcon(LoaderHolder, "moon", 36, Theme.Accent)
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
		Font = M.FontBold,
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
		Font = M.Font,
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
			BackgroundColor3 = Theme.Accent,
			BorderSizePixel = 0,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})}),
	})

	local function Spin()
		if not Orbit.Parent then
			return
		end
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
		BackgroundColor3 = Theme.Inline,
		BorderSizePixel = 0,
	}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

	local BarFill = New("Frame", {
		Parent = BarBG,
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
	}, {
		New("UICorner", {CornerRadius = UDim.new(1, 0)}),
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.Accent),
				ColorSequenceKeypoint.new(1, Theme.AccentDark),
			}),
		}),
	})

	local Window = {
		Tabs = {},
		Watermark = Watermark,
		BackgroundImage = BackgroundImageLabel,
		Main = Main,
		Style = Style,
		_Destroyed = false,
	}
	setmetatable(Window, {__index = Library})
	local OpenTabs = Window.Tabs
	local ActiveTab = nil
	local TabCount = 0

	function Window:Toggle()
		Library:Toggle()
	end

	function Window:Notify(NotifyInfo)
		return Library:Notify(NotifyInfo)
	end

	function Window:SetWatermarkVisible(State)
		Watermark.Visible = State and true or false
	end

	function Window:SetSnowEnabled(State)
		Library:SetSnowEnabled(State)
	end

	function Window:SetBackgroundImage(Image)
		Library.Theme.BackgroundImage = Image or ""
		Library:UpdateTheme()
		RefreshBackgroundImage()
	end

	function Window:Close()
		if Library.Open then
			Library:Toggle()
		end
	end

	function Window:Unload()
		if Window._Destroyed then
			return
		end
		Window._Destroyed = true
		for _, Connection in ipairs(Library._Connections) do
			pcall(function()
				Connection:Disconnect()
			end)
		end
		Library._Connections = {}
		Library:SetBlur(false)
		pcall(function()
			ScreenGui:Destroy()
		end)
		Library._Snow = nil
		Library._NotifyGui = nil
		Library._MobileButton = nil
		Library._RefreshBackground = nil
		if Library._Window == Window then
			Library._Window = nil
		end
	end

	function Library:Toggle()
		if not Library._Window or Library._Window._Destroyed then
			return
		end
		Library.Open = not Library.Open
		if MobileButton then
			MobileButton.Text = Library.Open and "Close" or "Open"
		end
		if Library.Open then
			Library:SetBlur(true)
			Main.Visible = true
			Tween(Main, 0.24, {BackgroundTransparency = IsObsidian and 0 or 0.3})
			Tween(MainScale, 0.24, {Scale = M.Scale})
		else
			Library:SetBlur(false)
			Tween(Main, 0.2, {BackgroundTransparency = IsObsidian and 0.15 or 0.6})
			local T = Tween(MainScale, 0.2, {Scale = M.Scale * 0.96})
			T.Completed:Connect(function()
				if not Library.Open then
					Main.Visible = false
				end
			end)
		end
	end

	function Window:CreateTab(Name, Icon)
		TabCount = TabCount + 1
		local Order = TabCount

		local TabButton
		local TabLabel
		local TabIcon
		local Indicator
		local TabPage
		local TabLeft
		local TabRight

		if IsObsidian then
			TabButton = New("TextButton", {
				Parent = Sidebar,
				BackgroundColor3 = Theme.Inline,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 40),
				LayoutOrder = Order,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
			}, {New("UICorner", {CornerRadius = UDim.new(0, 0)})})
			self:AddThemeObject(TabButton, {BackgroundColor3 = "Inline"})

			if Icon and type(Icon) == "string" then
				TabIcon = CreateIcon(TabButton, Icon, 16, Theme.Accent)
				if TabIcon then
					TabIcon.AnchorPoint = Vector2.new(0, 0.5)
					TabIcon.Position = UDim2.new(0, 12, 0.5, 0)
					TabIcon.ImageTransparency = 0.5
				end
			end

			local LabelOffset = TabIcon and 34 or 12
			TabLabel = New("TextLabel", {
				Parent = TabButton,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(LabelOffset, 0),
				Size = UDim2.new(1, -LabelOffset - 8, 1, 0),
				Font = M.Font,
				TextSize = 16,
				Text = Name,
				TextColor3 = Theme.Text,
				TextTransparency = 0.5,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			self:AddThemeObject(TabLabel, {TextColor3 = "Text"})

			TabPage = New("Frame", {
				Parent = PageContainer,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				ZIndex = 2,
			})

			local function MakeColumn(Anchor, Position)
				local Column = New("ScrollingFrame", {
					Parent = TabPage,
					AnchorPoint = Anchor,
					Position = Position,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(0.5, -3, 1, 0),
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 2,
					ScrollBarImageColor3 = Theme.Accent,
					ScrollBarImageTransparency = 0.5,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ZIndex = 2,
				}, {
					New("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)}),
				})
				self:AddThemeObject(Column, {ScrollBarImageColor3 = "Accent"})
				return Column
			end

			TabLeft = MakeColumn(Vector2.new(0, 0), UDim2.fromOffset(0, 0))
			TabRight = MakeColumn(Vector2.new(1, 0), UDim2.fromScale(1, 0))
		else
			TabButton = New("TextButton", {
				Parent = Sidebar,
				BackgroundColor3 = Theme.Inline,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, IsMobile and 32 or 28),
				LayoutOrder = Order,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
			}, {New("UICorner", {CornerRadius = UDim.new(0, 7)})})

			Indicator = New("Frame", {
				Parent = TabButton,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 2, 0.5, 0),
				Size = UDim2.fromOffset(3, 14),
				BackgroundColor3 = Theme.Accent,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

			local TextOffset = 12
			if Icon and type(Icon) == "string" then
				TabIcon = CreateIcon(TabButton, Icon, 14, Theme.TextDark)
				if TabIcon then
					TabIcon.AnchorPoint = Vector2.new(0, 0.5)
					TabIcon.Position = UDim2.new(0, 10, 0.5, 0)
					TextOffset = 30
				end
			end

			TabLabel = New("TextLabel", {
				Parent = TabButton,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(TextOffset, 0),
				Size = UDim2.new(1, -TextOffset - 2, 1, 0),
				Font = M.Font,
				TextSize = M.FontSize,
				Text = Name,
				TextColor3 = Theme.TextDark,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			self:AddThemeObject(TabLabel, {TextColor3 = "TextDark"})

			TabPage = New("ScrollingFrame", {
				Parent = PageContainer,
				BackgroundColor3 = Theme.PageBackground,
				BackgroundTransparency = 0.1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				Visible = false,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				ScrollBarThickness = IsMobile and 4 or 3,
				ScrollBarImageColor3 = Theme.Accent,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ZIndex = 2,
			}, {
				New("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
				New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14)}),
			})
			self:AddThemeObject(TabPage, {BackgroundColor3 = "PageBackground", ScrollBarImageColor3 = "Accent"})
		end

		local Tab = {
			Page = TabPage,
			Button = TabButton,
			Left = TabLeft,
			Right = TabRight,
			Groups = {},
		}
		setmetatable(Tab, {__index = Library})

		local function Activate()
			if ActiveTab == Tab then
				return
			end
			if ActiveTab then
				ActiveTab.Page.Visible = false
				if IsObsidian then
					Tween(ActiveTab.Button, 0.18, {BackgroundTransparency = 1})
					Tween(ActiveTab.Button:FindFirstChildWhichIsA("TextLabel"), 0.18, {TextTransparency = 0.5})
					local OldIcon = ActiveTab.Button:FindFirstChildWhichIsA("ImageLabel")
					if OldIcon then
						Tween(OldIcon, 0.18, {ImageTransparency = 0.5})
					end
				else
					Tween(ActiveTab.Button, 0.18, {BackgroundTransparency = 1})
					Tween(ActiveTab.Button:FindFirstChildWhichIsA("TextLabel"), 0.18, {TextColor3 = Theme.TextDark})
					local OldIndicator = ActiveTab.Button:FindFirstChild("Frame")
					if OldIndicator then
						Tween(OldIndicator, 0.18, {BackgroundTransparency = 1})
					end
					local OldIcon = ActiveTab.Button:FindFirstChildWhichIsA("ImageLabel")
					if OldIcon then
						Tween(OldIcon, 0.18, {ImageColor3 = Theme.TextDark})
					end
				end
			end
			ActiveTab = Tab
			TabPage.Visible = true
			if not IsObsidian and TabPage:IsA("ScrollingFrame") then
				TabPage.CanvasPosition = Vector2.new(0, 0)
			end
			if IsObsidian then
				Tween(TabButton, 0.18, {BackgroundTransparency = 0})
				Tween(TabLabel, 0.18, {TextTransparency = 0})
				if TabIcon then
					Tween(TabIcon, 0.18, {ImageTransparency = 0, ImageColor3 = Theme.Accent})
				end
			else
				Tween(TabButton, 0.18, {BackgroundTransparency = 0.3})
				Tween(TabLabel, 0.18, {TextColor3 = Theme.Accent})
				if Indicator then
					Tween(Indicator, 0.18, {BackgroundTransparency = 0})
				end
				if TabIcon then
					Tween(TabIcon, 0.18, {ImageColor3 = Theme.Accent})
				end
			end
		end

		TabButton.MouseButton1Click:Connect(Activate)

		if IsObsidian then
			TabButton.MouseEnter:Connect(function()
				if ActiveTab ~= Tab then
					Tween(TabLabel, 0.15, {TextTransparency = 0.25})
					if TabIcon then
						Tween(TabIcon, 0.15, {ImageTransparency = 0.25})
					end
				end
			end)
			TabButton.MouseLeave:Connect(function()
				if ActiveTab ~= Tab then
					Tween(TabLabel, 0.15, {TextTransparency = 0.5})
					if TabIcon then
						Tween(TabIcon, 0.15, {ImageTransparency = 0.5})
					end
				end
			end)
		else
			TabButton.MouseEnter:Connect(function()
				if ActiveTab ~= Tab then
					Tween(TabLabel, 0.15, {TextColor3 = Theme.Text})
					if TabIcon then
						Tween(TabIcon, 0.15, {ImageColor3 = Theme.Text})
					end
				end
			end)
			TabButton.MouseLeave:Connect(function()
				if ActiveTab ~= Tab then
					Tween(TabLabel, 0.15, {TextColor3 = Theme.TextDark})
					if TabIcon then
						Tween(TabIcon, 0.15, {ImageColor3 = Theme.TextDark})
					end
				end
			end)
		end

		function Tab:CreateGroup(GroupName, GroupOptions)
			local Side = 1
			if type(GroupOptions) == "table" then
				Side = tonumber(GroupOptions.Side) or 1
			elseif type(GroupOptions) == "number" then
				Side = GroupOptions
			end
			if Side ~= 2 then
				Side = 1
			end

			local GroupOrder = 0
			local function NextOrder()
				GroupOrder = GroupOrder + 1
				return GroupOrder
			end
			Tab._GroupCount = (Tab._GroupCount or 0) + 1
			local GroupLayoutOrder = Tab._GroupCount

			local GroupFrame
			local GroupTitle
			local GroupArrow
			local Container

			if IsObsidian then
				local ParentColumn = Side == 2 and Tab.Right or Tab.Left

				GroupFrame = New("Frame", {
					Parent = ParentColumn,
					BackgroundColor3 = Theme.Background,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = GroupLayoutOrder,
					ClipsDescendants = false,
					ZIndex = 3,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 4)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)}),
				})
				self:AddThemeObject(GroupFrame, {BackgroundColor3 = "Background"})
				self:AddThemeObject(GroupFrame:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

				local Header = New("Frame", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 32),
					LayoutOrder = 1,
					ZIndex = 4,
				})

				GroupTitle = New("TextLabel", {
					Parent = Header,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(10, 0),
					Size = UDim2.new(1, -40, 1, 0),
					Font = M.Font,
					TextSize = 15,
					Text = tostring(GroupName),
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 4,
				})
				self:AddThemeObject(GroupTitle, {TextColor3 = "Text"})

				GroupArrow = New("TextButton", {
					Parent = Header,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -8, 0.5, 0),
					Size = UDim2.fromOffset(20, 20),
					BackgroundTransparency = 1,
					Font = M.Font,
					TextSize = 12,
					Text = "v",
					TextColor3 = Theme.TextDark,
					TextTransparency = 0.3,
					ZIndex = 4,
				})
				self:AddThemeObject(GroupArrow, {TextColor3 = "TextDark"})
				local ArrowIcon = CreateIcon(GroupArrow, "chevron-down", 14, Theme.TextDark)
				if ArrowIcon then
					GroupArrow.Text = ""
					ArrowIcon.AnchorPoint = Vector2.new(0.5, 0.5)
					ArrowIcon.Position = UDim2.fromScale(0.5, 0.5)
				end

				New("Frame", {
					Parent = GroupFrame,
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = Theme.Outline,
					BorderSizePixel = 0,
					LayoutOrder = 2,
					ZIndex = 4,
				})

				Container = New("Frame", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 3,
					ZIndex = 4,
				}, {
					New("UIPadding", {PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}),
				})
			else
				GroupFrame = New("Frame", {
					Parent = TabPage,
					BackgroundColor3 = Theme.Background,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = GroupLayoutOrder,
					ZIndex = 3,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 10)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
					New("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, IsMobile and 8 or 6)}),
				})
				self:AddThemeObject(GroupFrame, {BackgroundColor3 = "Background"})
				self:AddThemeObject(GroupFrame:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

				GroupTitle = New("TextLabel", {
					Parent = GroupFrame,
					BackgroundColor3 = Theme.PageBackground,
					BorderSizePixel = 0,
					Position = UDim2.fromOffset(8, -9),
					Size = UDim2.fromOffset(0, 18),
					AutomaticSize = Enum.AutomaticSize.X,
					Font = M.FontBold,
					TextSize = IsMobile and 13 or 12,
					Text = " " .. tostring(GroupName) .. " ",
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 4,
				})
				self:AddThemeObject(GroupTitle, {TextColor3 = "Text", BackgroundColor3 = "PageBackground"})

				Container = GroupFrame
			end

			local Group = {Frame = GroupFrame, Container = Container, Title = GroupTitle}
			setmetatable(Group, {__index = Library})

			local function CreateRow(Height)
				if IsObsidian then
					return New("Frame", {
						Parent = Container,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, Height or M.RowHeight),
						LayoutOrder = NextOrder(),
						ZIndex = 4,
					})
				end
				local Root = New("Frame", {
					Parent = Container,
					BackgroundColor3 = Theme.ElementBackground,
					BackgroundTransparency = 0.25,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, Height or M.RowHeight),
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
					Position = UDim2.fromOffset(IsObsidian and 0 or 8, 0),
					Size = UDim2.new(1, Width or -64, 1, 0),
					Font = M.Font,
					TextSize = IsObsidian and 14 or M.FontSize,
					Text = Text,
					TextColor3 = Theme.Text,
					TextTransparency = IsObsidian and 0.4 or 0,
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

				local Root = CreateRow(IsObsidian and 18 or M.RowHeight)
				CreateLabel(Root, Text, IsObsidian and -40 or -64)

				local HolderW = IsObsidian and M.ToggleW or M.ToggleW
				local HolderH = IsObsidian and M.ToggleH or M.ToggleH
				local KnobSize = IsObsidian and M.ToggleKnob or M.ToggleKnob
				local Inset = IsObsidian and 2 or 3

				local Holder = New("TextButton", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, IsObsidian and 0 or -6, 0.5, 0),
					Size = UDim2.fromOffset(HolderW, HolderH),
					BackgroundColor3 = Value and Theme.Accent or Theme.Inline,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
				local HolderStroke = New("UIStroke", {
					Parent = Holder,
					Color = Value and Theme.Accent or Theme.ElementStroke,
					Thickness = 1,
					Transparency = IsObsidian and 0 or 0.3,
				})
				local Knob = New("Frame", {
					Parent = Holder,
					AnchorPoint = Vector2.new(0, 0.5),
					Position = Value and UDim2.new(1, -(KnobSize + Inset), 0.5, 0) or UDim2.new(0, Inset, 0.5, 0),
					Size = UDim2.fromOffset(KnobSize, KnobSize),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					ZIndex = 6,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

				local ToggleObj = {Type = "Toggle", Value = Value}

				local function Render()
					if Value then
						Tween(Holder, 0.18, {BackgroundColor3 = Library.Theme.Accent})
						Tween(HolderStroke, 0.18, {Color = Library.Theme.Accent})
						Tween(Knob, 0.18, {Position = UDim2.new(1, -(KnobSize + Inset), 0.5, 0)})
					else
						Tween(Holder, 0.18, {BackgroundColor3 = Library.Theme.Inline})
						Tween(HolderStroke, 0.18, {Color = Library.Theme.ElementStroke})
						Tween(Knob, 0.18, {Position = UDim2.new(0, Inset, 0.5, 0)})
					end
				end

				function ToggleObj:SetValue(NewValue, Silent)
					Value = NewValue and true or false
					self.Value = Value
					Render()
					if not Silent then
						task.spawn(Callback, Value)
					end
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
					Parent = Container,
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, IsObsidian and M.ButtonHeight or M.RowHeight),
					LayoutOrder = NextOrder(),
					Text = "",
					AutoButtonColor = false,
					ZIndex = 4,
				}, {New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 4 or 6)})})
				self:AddThemeObject(Root, {BackgroundColor3 = "Inline"})

				if IsObsidian then
					New("UIStroke", {Parent = Root, Color = Theme.Outline, Thickness = 1, Transparency = 0})
				end

				local Label = New("TextLabel", {
					Parent = Root,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Font = IsObsidian and M.Font or M.FontBold,
					TextSize = IsObsidian and 14 or M.FontSize,
					Text = Text,
					TextColor3 = Theme.Text,
					TextTransparency = IsObsidian and 0.4 or 0,
					ZIndex = 5,
				})
				self:AddThemeObject(Label, {TextColor3 = "Text"})

				local ScaleObj = New("UIScale", {Parent = Root, Scale = 1})

				Root.MouseEnter:Connect(function()
					if IsObsidian then
						Tween(Root, 0.15, {BackgroundColor3 = Library.Theme.ElementBackground})
						Tween(Label, 0.15, {TextColor3 = Library.Theme.Text, TextTransparency = 0})
					else
						Tween(Root, 0.15, {BackgroundColor3 = Library.Theme.Accent})
						Tween(Label, 0.15, {TextColor3 = Color3.fromRGB(255, 255, 255)})
					end
				end)
				Root.MouseLeave:Connect(function()
					if IsObsidian then
						Tween(Root, 0.15, {BackgroundColor3 = Library.Theme.Inline})
						Tween(Label, 0.15, {TextColor3 = Library.Theme.Text, TextTransparency = 0.4})
					else
						Tween(Root, 0.15, {BackgroundColor3 = Library.Theme.Inline})
						Tween(Label, 0.15, {TextColor3 = Library.Theme.Text})
					end
				end)

				local LastClick = 0
				Root.MouseButton1Click:Connect(function()
					Tween(ScaleObj, 0.07, {Scale = 0.97})
					task.delay(0.08, function()
						if Root.Parent then
							Tween(ScaleObj, 0.12, {Scale = 1})
						end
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
				function ButtonObj:GetValue()
					return true
				end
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
				local SliderObj = {Type = "Slider", Value = Value}

				local function Format()
					return string.format("%." .. Decimals .. "f", Value) .. Suffix
				end

				local function Quantize(Input)
					local Precision = 10 ^ Decimals
					return math.clamp(math.floor(Input * Precision + 0.5) / Precision, Min, Max)
				end

				local function SetFromValue(NewValue, Silent, Animate)
					Value = Quantize(NewValue)
					local Alpha = (Max - Min) ~= 0 and (Value - Min) / (Max - Min) or 0
					if Animate then
						SliderObj._RenderAlpha(Alpha, true)
					else
						SliderObj._RenderAlpha(Alpha, false)
					end
					if not Silent then
						task.spawn(Callback, Value)
					end
				end

				function SliderObj:SetValue(NewValue, Silent)
					SetFromValue(tonumber(NewValue) or Min, Silent, not Silent)
				end
				function SliderObj:GetValue()
					return Value
				end

				if IsObsidian then
					local Root = CreateRow(M.SliderHeight)
					local Label = New("TextLabel", {
						Parent = Root,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 14),
						Font = M.Font,
						TextSize = 14,
						Text = Text,
						TextColor3 = Theme.Text,
						TextTransparency = 0.4,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 5,
					})
					self:AddThemeObject(Label, {TextColor3 = "Text"})

					local Bar = New("TextButton", {
						Parent = Root,
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale(0, 1),
						Size = UDim2.new(1, 0, 0, 15),
						BackgroundColor3 = Theme.Inline,
						BorderSizePixel = 0,
						Text = "",
						AutoButtonColor = false,
						ZIndex = 5,
					}, {
						New("UICorner", {CornerRadius = UDim.new(0, 3)}),
						New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.2}),
					})
					self:AddThemeObject(Bar, {BackgroundColor3 = "Inline"})

					local Fill = New("Frame", {
						Parent = Bar,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundColor3 = Theme.Accent,
						BorderSizePixel = 0,
						ZIndex = 6,
					}, {New("UICorner", {CornerRadius = UDim.new(0, 3)})})

					local ValueLabel = New("TextLabel", {
						Parent = Bar,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Font = M.Font,
						TextSize = 14,
						Text = Format(),
						TextColor3 = Theme.Text,
						ZIndex = 7,
					})
					self:AddThemeObject(ValueLabel, {TextColor3 = "Text"})

					function SliderObj._RenderAlpha(Alpha, Animate)
						Alpha = math.clamp(Alpha, 0, 1)
						local Target = UDim2.new(Alpha, 0, 1, 0)
						if Animate then
							Tween(Fill, 0.1, {Size = Target})
						else
							Fill.Size = Target
						end
						ValueLabel.Text = Format()
					end

					local Dragging = false
					local function ApplyInput(Input)
						local SizeX = Bar.AbsoluteSize.X
						if SizeX < 1 then
							return
						end
						local Alpha = (Input.Position.X - Bar.AbsolutePosition.X) / SizeX
						SetFromValue(Min + (Max - Min) * math.clamp(Alpha, 0, 1), false, true)
					end

					Bar.InputBegan:Connect(function(Input)
						if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
							Dragging = true
							ApplyInput(Input)
							local Connection
							Connection = Input.Changed:Connect(function()
								if Input.UserInputState == Enum.UserInputState.End then
									Dragging = false
									if Connection then
										Connection:Disconnect()
									end
								end
							end)
						end
					end)
					Track(UserInputService.InputChanged:Connect(function(Input)
						if not Dragging then
							return
						end
						if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
							ApplyInput(Input)
						end
					end))

					SliderObj._RenderAlpha((Max - Min) ~= 0 and (Default - Min) / (Max - Min) or 0, false)
				else
					local Height = M.SliderHeight
					local TrackH = IsMobile and 6 or 4
					local KnobSize = IsMobile and 14 or 12

					local Root = CreateRow(Height)
					New("UIPadding", {Parent = Root, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})

					local Label = New("TextLabel", {
						Parent = Root,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -60, 0, 16),
						Font = M.Font,
						TextSize = M.FontSize,
						Text = Text,
						TextColor3 = Theme.Text,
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
						BackgroundColor3 = Theme.Inline,
						BorderSizePixel = 0,
						Font = M.Font,
						TextSize = M.SmallFont,
						Text = "",
						TextColor3 = Theme.Text,
						ClearTextOnFocus = false,
						PlaceholderText = "",
						ZIndex = 5,
					}, {New("UICorner", {CornerRadius = UDim.new(0, 4)})})
					self:AddThemeObject(ValueBox, {BackgroundColor3 = "Inline", TextColor3 = "Text"})

					local TrackFrame = New("Frame", {
						Parent = Root,
						Position = UDim2.new(0, 0, 1, -(TrackH + 6)),
						Size = UDim2.new(1, 0, 0, TrackH),
						BackgroundColor3 = Theme.Inline,
						BorderSizePixel = 0,
						ZIndex = 5,
					}, {
						New("UICorner", {CornerRadius = UDim.new(1, 0)}),
						New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
					})
					self:AddThemeObject(TrackFrame, {BackgroundColor3 = "Inline"})

					local Fill = New("Frame", {
						Parent = TrackFrame,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundColor3 = Theme.Accent,
						BorderSizePixel = 0,
						ZIndex = 6,
					}, {
						New("UICorner", {CornerRadius = UDim.new(1, 0)}),
						New("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Theme.Accent),
								ColorSequenceKeypoint.new(1, Theme.AccentDark),
							}),
						}),
					})

					local Knob = New("Frame", {
						Parent = TrackFrame,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0, 0, 0.5, 0),
						Size = UDim2.fromOffset(KnobSize, KnobSize),
						BackgroundColor3 = Theme.Accent,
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

					function SliderObj._RenderAlpha(Alpha, Animate)
						Alpha = math.clamp(Alpha, 0, 1)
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

					local Dragging = false
					local function ApplyInput(Input)
						local SizeX = TrackFrame.AbsoluteSize.X
						if SizeX < 1 then
							return
						end
						local Alpha = (Input.Position.X - TrackFrame.AbsolutePosition.X) / SizeX
						SetFromValue(Min + (Max - Min) * math.clamp(Alpha, 0, 1), false, true)
					end

					Hitbox.InputBegan:Connect(function(Input)
						if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
							Dragging = true
							ApplyInput(Input)
							local Connection
							Connection = Input.Changed:Connect(function()
								if Input.UserInputState == Enum.UserInputState.End then
									Dragging = false
									if Connection then
										Connection:Disconnect()
									end
								end
							end)
						end
					end)
					Track(UserInputService.InputChanged:Connect(function(Input)
						if not Dragging then
							return
						end
						if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
							ApplyInput(Input)
						end
					end))

					ValueBox.FocusLost:Connect(function()
						local Parsed = tonumber(ValueBox.Text:match("[%d%.%-]+"))
						if Parsed then
							SliderObj:SetValue(Parsed)
						else
							ValueBox.Text = Format()
						end
					end)

					SliderObj._RenderAlpha((Max - Min) ~= 0 and (Default - Min) / (Max - Min) or 0, false)
				end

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

				local DropdownRowHeight = IsObsidian and 21 or M.RowHeight

				local Root = New("Frame", {
					Parent = Container,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, DropdownRowHeight),
					LayoutOrder = NextOrder(),
					ClipsDescendants = true,
					ZIndex = 4,
				})

				local Row = CreateRow(DropdownRowHeight)
				Row.Parent = Root
				Row.ZIndex = 5

				local BoxW = IsObsidian and 110 or (IsMobile and 128 or 168)
				CreateLabel(Row, Text, -(BoxW + 22))

				local Box = New("TextButton", {
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, IsObsidian and 0 or -6, 0.5, 0),
					Size = UDim2.fromOffset(BoxW, IsObsidian and 19 or M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 6)}),
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(Box, {BackgroundColor3 = "Inline"})

				local SelectedLabel = New("TextLabel", {
					Parent = Box,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(IsObsidian and 5 or 8, 0),
					Size = UDim2.new(1, -26, 1, 0),
					Font = M.Font,
					TextSize = IsObsidian and 13 or M.SmallFont + 1,
					Text = "",
					TextColor3 = Theme.Text,
					TextTransparency = IsObsidian and 0.4 or 0,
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
					Font = M.FontBold,
					TextSize = 12,
					Text = "›",
					TextColor3 = Theme.TextDark,
					ZIndex = 6,
				})
				Arrow.Rotation = 90
				self:AddThemeObject(Arrow, {TextColor3 = "TextDark"})

				local ItemHeight = IsObsidian and 20 or M.ItemHeight
				local PopupHeight = 10
				local Popup = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 0, DropdownRowHeight + 5),
					Size = UDim2.new(1, 0, 0, PopupHeight),
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0.05,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 8)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4}),
					New("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}),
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
					ScrollBarImageColor3 = Theme.Accent,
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
					return (Value ~= nil and Value ~= "" and tostring(Value)) or "Select..."
				end

				local function RenderChecks()
					for _, Ref in ipairs(ItemRefs) do
						local Selected = Multi and (Value[Ref.Option] and true or false) or (Value == Ref.Option)
						Tween(Ref.Check, 0.12, {TextTransparency = Selected and 0 or 1})
						Tween(Ref.ItemLabel, 0.12, {TextColor3 = Selected and Library.Theme.Accent or Library.Theme.Text})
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
						Tween(Root, 0.2, {Size = UDim2.new(1, 0, 0, DropdownRowHeight + 5 + PopupHeight)})
					else
						Tween(Root, 0.2, {Size = UDim2.new(1, 0, 0, DropdownRowHeight)}).Completed:Connect(function()
							if not Open then
								Popup.Visible = false
							end
						end)
					end
				end

				local function ComputeHeight()
					local Count = #Values
					if Multi then
						Count = Count + 1
					end
					PopupHeight = math.clamp(Count, 1, MaxVisible) * (ItemHeight + 2) + 8
				end

				local function BuildItems()
					for _, Child in ipairs(ItemHolder:GetChildren()) do
						if Child:IsA("GuiObject") then
							Child:Destroy()
						end
					end
					ItemRefs = {}
					local Index = 0
					for _, Option in ipairs(Values) do
						Index = Index + 1
						local Item = New("TextButton", {
							Parent = ItemHolder,
							BackgroundColor3 = Theme.ElementBackground,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Size = UDim2.new(1, 0, 0, ItemHeight),
							LayoutOrder = Index,
							Text = "",
							AutoButtonColor = false,
							ZIndex = 12,
						}, {New("UICorner", {CornerRadius = UDim.new(0, 3)})})

						local Check = New("TextLabel", {
							Parent = Item,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(6, 0),
							Size = UDim2.fromOffset(14, ItemHeight),
							Font = M.FontBold,
							TextSize = 11,
							Text = "●",
							TextColor3 = Theme.Accent,
							TextTransparency = 1,
							ZIndex = 13,
						})
						local ItemLabel = New("TextLabel", {
							Parent = Item,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(22, 0),
							Size = UDim2.new(1, -26, 1, 0),
							Font = M.Font,
							TextSize = IsObsidian and 13 or (IsMobile and 13 or 12),
							Text = tostring(Option),
							TextColor3 = Theme.Text,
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
							BackgroundColor3 = Theme.ElementBackground,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Size = UDim2.new(1, 0, 0, ItemHeight),
							LayoutOrder = Index,
							Text = "",
							AutoButtonColor = false,
							ZIndex = 12,
						}, {New("UICorner", {CornerRadius = UDim.new(0, 3)})})
						local ClearLabel = New("TextLabel", {
							Parent = Clear,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(22, 0),
							Size = UDim2.new(1, -26, 1, 0),
							Font = M.Font,
							TextSize = 13,
							Text = "Clear Selections",
							TextColor3 = Theme.TextDark,
							TextXAlignment = Enum.TextXAlignment.Left,
							ZIndex = 13,
						})
						Clear.MouseEnter:Connect(function()
							Tween(Clear, 0.12, {BackgroundTransparency = 0.4})
							Tween(ClearLabel, 0.12, {TextColor3 = Library.Theme.Text})
						end)
						Clear.MouseLeave:Connect(function()
							Tween(Clear, 0.12, {BackgroundTransparency = 1})
							Tween(ClearLabel, 0.12, {TextColor3 = Library.Theme.TextDark})
						end)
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
						Root.Size = UDim2.new(1, 0, 0, DropdownRowHeight + 5 + PopupHeight)
					end
				end

				function DropdownObj:SetValue(NewValue, Silent)
					if Multi then
						Value = {}
						if type(NewValue) == "table" then
							for _, Item in ipairs(NewValue) do
								Value[Item] = true
							end
						end
					else
						Value = NewValue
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

				local SVSize = IsObsidian and 100 or (IsMobile and 132 or 112)
				local InputH = IsObsidian and 20 or (IsMobile and 30 or 26)
				local PickerHeight = 8 + SVSize + 8 + InputH + 8
				local BaseRowHeight = IsObsidian and 21 or M.RowHeight

				local Root = New("Frame", {
					Parent = Container,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, BaseRowHeight),
					LayoutOrder = NextOrder(),
					ClipsDescendants = true,
					ZIndex = 4,
				})

				local Row = CreateRow(BaseRowHeight)
				Row.Parent = Root
				Row.ZIndex = 5
				CreateLabel(Row, Text, -(IsObsidian and 60 or 60))

				local Swatch = New("TextButton", {
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, IsObsidian and 0 or -6, 0.5, 0),
					Size = UDim2.fromOffset(IsObsidian and 40 or (IsMobile and 48 or 44), IsObsidian and 17 or M.RowHeight - 8),
					BackgroundColor3 = Value,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 6)}),
					New("UIStroke", {Color = Color3.fromRGB(240, 240, 255), Thickness = 1, Transparency = 0.5}),
				})

				local Picker = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 0, BaseRowHeight + 6),
					Size = UDim2.new(1, 0, 0, PickerHeight),
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0.05,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 8)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4}),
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
				}, {New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 6)})})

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
							ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
							ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
							ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
							ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
							ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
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
						BackgroundColor3 = Theme.Inline,
						BorderSizePixel = 0,
						Font = M.Font,
						TextSize = M.SmallFont,
						Text = "",
						TextColor3 = Theme.Text,
						PlaceholderText = Placeholder,
						PlaceholderColor3 = Theme.TextDark,
						ClearTextOnFocus = false,
						ZIndex = 12,
					}, {New("UICorner", {CornerRadius = UDim.new(0, 3)})})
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
						Tween(Root, 0.22, {Size = UDim2.new(1, 0, 0, BaseRowHeight + 6 + PickerHeight)})
					else
						Tween(Root, 0.22, {Size = UDim2.new(1, 0, 0, BaseRowHeight)}).Completed:Connect(function()
							if not Open then
								Picker.Visible = false
							end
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
					if not Silent then
						task.spawn(Callback, Value)
					end
				end

				function PickerObj:SetValue(NewValue, Silent)
					if type(NewValue) == "table" then
						NewValue = Color3.fromRGB(NewValue.R or 255, NewValue.G or 255, NewValue.B or 255)
					end
					if typeof(NewValue) ~= "Color3" then
						return
					end
					Hue, Sat, Val = Color3.toHSV(NewValue)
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
						local Connection
						Connection = Input.Changed:Connect(function()
							if Input.UserInputState == Enum.UserInputState.End then
								SVDragging = false
								if Connection then
									Connection:Disconnect()
								end
							end
						end)
					end
				end)

				HueHit.InputBegan:Connect(function(Input)
					if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
						HueDragging = true
						Hue = math.clamp((Input.Position.Y - HueStrip.AbsolutePosition.Y) / HueStrip.AbsoluteSize.Y, 0, 1)
						Update()
						local Connection
						Connection = Input.Changed:Connect(function()
							if Input.UserInputState == Enum.UserInputState.End then
								HueDragging = false
								if Connection then
									Connection:Disconnect()
								end
							end
						end)
					end
				end)

				Track(UserInputService.InputChanged:Connect(function(Input)
					if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then
						return
					end
					if SVDragging then
						Sat = math.clamp((Input.Position.X - SV.AbsolutePosition.X) / SV.AbsoluteSize.X, 0, 1)
						Val = 1 - math.clamp((Input.Position.Y - SV.AbsolutePosition.Y) / SV.AbsoluteSize.Y, 0, 1)
						Update()
					elseif HueDragging then
						Hue = math.clamp((Input.Position.Y - HueStrip.AbsolutePosition.Y) / HueStrip.AbsoluteSize.Y, 0, 1)
						Update()
					end
				end))

				for Key, Box in pairs(Boxes) do
					Box.FocusLost:Connect(function()
						if Syncing then
							return
						end
						local Num = math.clamp(tonumber(Box.Text) or 0, 0, 255)
						local R = math.floor(Value.R * 255 + 0.5)
						local G = math.floor(Value.G * 255 + 0.5)
						local B = math.floor(Value.B * 255 + 0.5)
						if Key == "R" then
							R = Num
						elseif Key == "G" then
							G = Num
						else
							B = Num
						end
						PickerObj:SetValue(Color3.fromRGB(R, G, B))
					end)
				end

				HexBox.FocusLost:Connect(function()
					if Syncing then
						return
					end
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

				local BindWidth = IsObsidian and 66 or (IsMobile and 84 or 76)
				local ModeWidth = IsObsidian and 48 or (IsMobile and 60 or 52)
				local Root = CreateRow(IsObsidian and 21 or M.RowHeight)
				CreateLabel(Root, Text, -(BindWidth + ModeWidth + 18))

				local BindBtn = New("TextButton", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -(ModeWidth + 8), 0.5, 0),
					Size = UDim2.fromOffset(BindWidth, IsObsidian and 17 or M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BorderSizePixel = 0,
					Font = M.Font,
					TextSize = IsObsidian and 13 or M.SmallFont + 1,
					Text = Value.Name ~= "Unknown" and Value.Name or "None",
					TextColor3 = Theme.TextDark,
					TextTransparency = IsObsidian and 0.4 or 0,
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 5)}),
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(BindBtn, {BackgroundColor3 = "Inline", TextColor3 = "TextDark"})

				local ModeBtn = New("TextButton", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, IsObsidian and 0 or -6, 0.5, 0),
					Size = UDim2.fromOffset(ModeWidth, IsObsidian and 17 or M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BorderSizePixel = 0,
					Font = M.Font,
					TextSize = IsObsidian and 13 or M.SmallFont + 1,
					Text = Mode,
					TextColor3 = Theme.TextDark,
					TextTransparency = IsObsidian and 0.4 or 0,
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 5)}),
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(ModeBtn, {BackgroundColor3 = "Inline", TextColor3 = "TextDark"})

				local BindStroke = BindBtn:FindFirstChildWhichIsA("UIStroke")

				local function Render()
					Tween(BindBtn, 0.15, {TextColor3 = Active and Library.Theme.Accent or Library.Theme.TextDark})
					Tween(BindStroke, 0.15, {Color = Active and Library.Theme.Accent or Library.Theme.ElementStroke})
				end

				BindBtn.MouseButton1Click:Connect(function()
					if Binding then
						return
					end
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

				Track(UserInputService.InputBegan:Connect(function(Input, GameProcessed)
					if Binding or GameProcessed then
						return
					end
					if Input.UserInputType ~= Enum.UserInputType.Keyboard then
						return
					end
					if Input.KeyCode ~= Value then
						return
					end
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
				end))

				Track(UserInputService.InputEnded:Connect(function(Input)
					if Mode ~= "Hold" then
						return
					end
					if Input.UserInputType ~= Enum.UserInputType.Keyboard then
						return
					end
					if Input.KeyCode ~= Value then
						return
					end
					if Active then
						Active = false
						Render()
						task.spawn(Callback, false)
					end
				end))

				local KeybindObj = {Type = "Keybind", Value = Value.Name}

				function KeybindObj:SetValue(NewValue, Silent)
					if typeof(NewValue) == "EnumItem" then
						Value = NewValue
					elseif type(NewValue) == "string" and Enum.KeyCode[NewValue] then
						Value = Enum.KeyCode[NewValue]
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

				local BoxWidth = IsObsidian and 120 or (IsMobile and 140 or 160)
				local Root = CreateRow(IsObsidian and 21 or M.RowHeight)
				CreateLabel(Root, Text, -(BoxWidth + 12))

				local Box = New("TextBox", {
					Parent = Root,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, IsObsidian and 0 or -6, 0.5, 0),
					Size = UDim2.fromOffset(BoxWidth, IsObsidian and 17 or M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BorderSizePixel = 0,
					Font = M.Font,
					TextSize = IsObsidian and 13 or M.SmallFont + 1,
					Text = Default,
					TextColor3 = Theme.Text,
					TextTransparency = IsObsidian and 0.2 or 0,
					PlaceholderText = Placeholder,
					PlaceholderColor3 = Theme.TextDark,
					ClearTextOnFocus = false,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 5)}),
					New("UIPadding", {PaddingLeft = UDim.new(0, 6)}),
				})
				self:AddThemeObject(Box, {BackgroundColor3 = "Inline", TextColor3 = "Text"})

				Box.FocusLost:Connect(function(EnterPressed)
					task.spawn(Callback, Box.Text, EnterPressed)
				end)

				local TextboxObj = {Type = "Textbox", Value = Default}
				function TextboxObj:SetValue(NewValue)
					Box.Text = tostring(NewValue or "")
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
					Parent = Container,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, IsObsidian and 15 or 18),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = NextOrder(),
					Font = M.Font,
					TextSize = IsObsidian and 14 or M.FontSize,
					Text = tostring(Text),
					TextColor3 = Theme.Text,
					TextTransparency = IsObsidian and 0.4 or 0,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextWrapped = true,
					ZIndex = 4,
				})
				self:AddThemeObject(Label, {TextColor3 = "Text"})
				local LabelObj = {Type = "Label"}
				function LabelObj:SetValue(NewValue)
					Label.Text = tostring(NewValue)
				end
				function LabelObj:GetValue()
					return Label.Text
				end
				return LabelObj
			end

			function Group:AddDivider()
				local Root = New("Frame", {
					Parent = Container,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, IsObsidian and 3 or 6),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				})
				New("Frame", {
					Parent = Root,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = Theme.Outline,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					ZIndex = 5,
				})
				local DividerObj = {Type = "Divider"}
				function DividerObj:SetValue() end
				function DividerObj:GetValue()
					return true
				end
				return DividerObj
			end

			function Group:SetVisible(State)
				GroupFrame.Visible = State and true or false
			end

			if GroupArrow then
				local Collapsed = false
				local CollapseIcon = GroupArrow:FindFirstChildWhichIsA("ImageLabel")
				function Group:SetCollapsed(State)
					Collapsed = State and true or false
					Container.Visible = not Collapsed
					if CollapseIcon then
						SetIcon(CollapseIcon, Collapsed and "chevron-right" or "chevron-down")
					else
						GroupArrow.Text = Collapsed and ">" or "v"
					end
				end
				function Group:GetCollapsed()
					return Collapsed
				end
				GroupArrow.MouseButton1Click:Connect(function()
					Group:SetCollapsed(not Collapsed)
				end)
			else
				function Group:SetCollapsed() end
				function Group:GetCollapsed()
					return false
				end
			end

			table.insert(Tab.Groups, Group)
			return Group
		end

		function Tab:AddLeftGroup(Name)
			return Tab:CreateGroup(Name, {Side = 1})
		end

		function Tab:AddRightGroup(Name)
			return Tab:CreateGroup(Name, {Side = 2})
		end

		function Tab:AddLeftGroupbox(Name)
			return Tab:CreateGroup(Name, {Side = 1})
		end

		function Tab:AddRightGroupbox(Name)
			return Tab:CreateGroup(Name, {Side = 2})
		end

		function Tab:AddGroupbox(Info)
			Info = Info or {}
			return Tab:CreateGroup(Info.Name or "Group", {Side = Info.Side or 1})
		end

		if not ActiveTab then
			Activate()
		end

		table.insert(OpenTabs, Tab)
		return Tab
	end

	function Window:AddTab(Name, Icon)
		return Window:CreateTab(Name, Icon)
	end

	self._Window = Window
	Library._Window = Window

	Track(UserInputService.InputBegan:Connect(function(Input, GameProcessed)
		if GameProcessed then
			return
		end
		if Library._Window ~= Window or Window._Destroyed then
			return
		end
		if Input.KeyCode == Library.ToggleKeybind then
			Library:Toggle()
		end
	end))

	if MobileButton then
		MobileButton.MouseButton1Click:Connect(function()
			Library:Toggle()
		end)
	end

	local ThemeConnection = Library.Signals.ThemeChanged:Connect(function()
		RefreshBackgroundImage()
	end)
	Track(ThemeConnection)

	local Finished = false
	local function FinishLoad()
		if Finished then
			return
		end
		Finished = true
		if Loader.Parent then
			Loader:Destroy()
		end
		if not Main.Parent then
			return
		end
		Main.Visible = true
		Tween(Main, 0.3, {BackgroundTransparency = IsObsidian and 0 or 0.3})
		Tween(MainScale, 0.3, {Scale = M.Scale})
		Library:SetSnowEnabled(Library.SnowEnabled)
	end

	task.delay(0.15, function()
		if Window._Destroyed or not BarFill.Parent then
			return
		end
		local Progress = TweenService:Create(BarFill, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Size = UDim2.new(1, 0, 1, 0)})
		Progress:Play()
		Progress.Completed:Connect(function()
			task.delay(0.15, function()
				if Window._Destroyed then
					return
				end
				if Loader.Parent then
					local Fade = Tween(LoaderHolder, 0.28, {GroupTransparency = 1})
					Tween(Loader, 0.3, {BackgroundTransparency = 1})
					Fade.Completed:Connect(function()
						FinishLoad()
					end)
				end
			end)
		end)
	end)

	task.delay(3, FinishLoad)

	return Window
end

return Library
