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

local MoonlightStyle = "MoonLight"
local ObsidianStyle = "Obsidian"

local StyleAliases = {
	moonlight = MoonlightStyle,
	["moon light"] = MoonlightStyle,
	moon = MoonlightStyle,
	obsidian = ObsidianStyle,
	obsidan = ObsidianStyle,
}

local function NormalizeStyle(Name)
	if type(Name) ~= "string" then
		return nil
	end
	return StyleAliases[string.lower(Name)]
end

local Library = {
	Version = "2.2.0",
	IsMobile = IsMobile,
	IsPC = not IsMobile,
	Open = true,
	IsLocked = false,
	ToggleKeybind = Enum.KeyCode.RightShift,
	KeybindEnabled = true,
	Flags = {},
	ThemeObjects = {},
	Signals = {ThemeChanged = Signal.new()},
	Style = MoonlightStyle,
	SnowEnabled = true,
	Theme = {
		Background = Color3.fromRGB(255, 255, 255),
		PageBackground = Color3.fromRGB(245, 245, 250),
		Outline = Color3.fromRGB(205, 205, 218),
		Inline = Color3.fromRGB(255, 255, 255),
		ElementBackground = Color3.fromRGB(240, 240, 248),
		ElementStroke = Color3.fromRGB(215, 215, 228),
		Text = Color3.fromRGB(28, 28, 40),
		TextDark = Color3.fromRGB(110, 110, 130),
		Accent = Color3.fromRGB(139, 92, 246),
		AccentDark = Color3.fromRGB(109, 62, 216),
		BackgroundImage = "",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0.55,
	},
}

Library._Connections = {}

local function ComputeMetrics(Style)
	local Viewport = GetViewport()

	if Style == ObsidianStyle then
		local Width, Height
		if IsMobile then
			Width = math.clamp(Viewport.X * 0.94, 320, 720)
			Height = math.clamp(Viewport.Y * 0.78, 300, 640)
			Width = math.min(Width, math.max(200, Viewport.X - 16))
			Height = math.min(Height, math.max(200, Viewport.Y - 24))
		else
			Width = math.clamp(720, 480, math.max(1, Viewport.X - 64))
			Height = math.clamp(600, 360, math.max(1, Viewport.Y - 64))
		end
		local Scale = 1

		return {
			Style = Style,
			IsObsidian = true,
			RowHeight = 18,
			ItemHeight = 20,
			ButtonHeight = 21,
			SliderHeight = 40,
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
		Width = math.clamp(Viewport.X * 0.94, 340, 720)
		Height = math.clamp(Viewport.Y * 0.78, 360, 640)
		Width = math.min(Width, math.max(200, Viewport.X - 16))
		Height = math.min(Height, math.max(200, Viewport.Y - 24))
	else
		Width, Height = 600, 400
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

Library.Metrics = ComputeMetrics(MoonlightStyle)

local ColorAliases = {
	AccentColor = "Accent",
	MainColor = "Inline",
	BackgroundColor = "Background",
	PageColor = "PageBackground",
	OutlineColor = "Outline",
	FontColor = "Text",
	TextColor = "Text",
	DarkColor = "Background",
	WhiteColor = "Text",
	ElementColor = "ElementBackground",
	StrokeColor = "ElementStroke",
}

local function ResolveColor(Value, Fallback)
	if typeof(Value) == "Color3" then
		return Value
	end
	if type(Value) == "string" then
		local Key = ColorAliases[Value] or Value
		local Color = Library.Theme[Key]
		if typeof(Color) == "Color3" then
			return Color
		end
	end
	return Fallback or Library.Theme.Text
end

local function IsHttpUrl(Value)
	return type(Value) == "string" and string.match(Value, "^https?://") ~= nil
end

local function EnsureFolder(Path)
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return
	end
	local Current = ""
	for Segment in string.gmatch(Path, "[^/]+") do
		Current = Current .. Segment
		if not isfolder(Current) then
			makefolder(Current)
		end
		Current = Current .. "/"
	end
end

local function SanitizeAssetName(Value)
	local Cleaned = string.gsub(tostring(Value or "asset"), "[?#].*$", "")
	Cleaned = string.gsub(Cleaned, "[^%w_%-%.]", "_")
	Cleaned = string.gsub(Cleaned, "_+", "_")
	Cleaned = string.gsub(Cleaned, "^_+", "")
	Cleaned = string.gsub(Cleaned, "_+$", "")
	return Cleaned ~= "" and Cleaned or "asset"
end

local function GetAssetFileName(Url, Info, Extension)
	local Name = Info.FileName or Info.Name
	if not Name or Name == "" then
		local CleanUrl = string.gsub(Url, "[?#].*$", "")
		Name = string.match(CleanUrl, "[^/]+$") or "asset"
	end
	Name = SanitizeAssetName(Name)
	if Extension and not string.match(Name, "%.[%w]+$") then
		Name = Name .. "." .. string.gsub(Extension, "^%.", "")
	end
	return Name
end

local function DownloadAssetFile(Url, Folder, Extension, Info)
	Info = type(Info) == "table" and Info or {}
	if not IsHttpUrl(Url) then
		return Url
	end
	if type(getcustomasset) ~= "function" or type(writefile) ~= "function" or type(isfile) ~= "function" then
		return Url
	end
	local FileName = GetAssetFileName(Url, Info, Extension)
	local Path = Folder .. "/" .. FileName
	EnsureFolder(Folder)
	if Info.ForceRedownload == true or not isfile(Path) then
		local Ok = pcall(function()
			writefile(Path, game:HttpGet(Url))
		end)
		if not Ok then
			return Url
		end
	end
	local Ok, Asset = pcall(getcustomasset, Path)
	if Ok and Asset then
		return Asset
	end
	return Url
end

function Library:DownloadSprite(Url, Info)
	Info = type(Info) == "table" and Info or {}
	return DownloadAssetFile(Url, Info.Folder or "MoonLight/sprites", Info.Extension or "png", Info)
end

function Library:DownloadVideo(Url, Info)
	Info = type(Info) == "table" and Info or {}
	return DownloadAssetFile(Url, Info.Folder or "MoonLight/videos", Info.Extension or "webm", Info)
end

function Library:DownloadImage(Url, Info)
	Info = type(Info) == "table" and Info or {}
	return DownloadAssetFile(Url, Info.Folder or "MoonLight/images", Info.Extension or "png", Info)
end

local function ResolveImage(Url, Info)
	if type(Url) == "number" then
		return "rbxassetid://" .. tostring(Url)
	end
	if not Url or Url == "" then
		return ""
	end
	if IsHttpUrl(Url) then
		return Library:DownloadSprite(Url, Info)
	end
	return Url
end

local function GetUrlExtension(Url)
	local Clean = string.gsub(tostring(Url or ""), "[?#].*$", "")
	return string.match(string.lower(Clean), "%.(%w+)$")
end

local function IsVideoUrl(Url)
	local Ext = GetUrlExtension(Url)
	return Ext == "webm" or Ext == "mp4" or Ext == "mov" or Ext == "ogv"
end

local function ResolveBackgroundImage(Url)
	if type(Url) == "number" then
		return "rbxassetid://" .. tostring(Url)
	end
	if not Url or Url == "" then
		return ""
	end
	if IsHttpUrl(Url) and not IsVideoUrl(Url) then
		local Ext = GetUrlExtension(Url) or "png"
		return Library:DownloadImage(Url, {Folder = "MoonLight/backgrounds", Extension = Ext})
	end
	return Url
end

local function ResolveBackgroundVideo(Url)
	if not Url or Url == "" then
		return ""
	end
	if IsHttpUrl(Url) and IsVideoUrl(Url) then
		local Ext = GetUrlExtension(Url) or "webm"
		return Library:DownloadVideo(Url, {Folder = "MoonLight/backgrounds", Extension = Ext})
	end
	return Url
end

local function BuildSpriteFrames(Info)
	local Frames = {}
	if type(Info.Frames) == "table" then
		for _, Frame in ipairs(Info.Frames) do
			table.insert(Frames, {
				Offset = Frame.Offset or Frame.ImageRectOffset or Vector2.new(0, 0),
				Size = Frame.Size or Frame.ImageRectSize or Info.FrameSize or Vector2.new(0, 0),
			})
		end
	end
	if #Frames == 0 and Info.FrameSize and Info.FrameCount then
		local Columns = Info.Columns or Info.FrameCount
		for Index = 0, Info.FrameCount - 1 do
			table.insert(Frames, {
				Offset = Vector2.new((Index % Columns) * Info.FrameSize.X, math.floor(Index / Columns) * Info.FrameSize.Y),
				Size = Info.FrameSize,
			})
		end
	end
	return Frames
end

function Library:AnimateSprite(ImageObject, Info)
	local Frames = BuildSpriteFrames(Info)
	if #Frames == 0 then
		return nil
	end
	local Fps = math.max(1, tonumber(Info.Fps or Info.FPS) or 24)
	local Loop = Info.Loop ~= false
	local Token = tostring({})
	ImageObject:SetAttribute("MoonLightSpriteId", Token)
	task.spawn(function()
		local Index = 1
		while ImageObject.Parent and ImageObject:GetAttribute("MoonLightSpriteId") == Token do
			local Frame = Frames[Index]
			ImageObject.ImageRectOffset = Frame.Offset
			ImageObject.ImageRectSize = Frame.Size
			task.wait(1 / Fps)
			Index = Index + 1
			if Index > #Frames then
				if not Loop then
					break
				end
				Index = 1
			end
		end
	end)
	return Token
end

function Library:StopSprite(ImageObject)
	if ImageObject then
		ImageObject:SetAttribute("MoonLightSpriteId", nil)
	end
end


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
	if ClassName == "TextLabel" or ClassName == "TextButton" then
		local HasText = Object.Text ~= nil and Object.Text ~= ""
		local Stroke = Object.TextStrokeTransparency
		if HasText and (Stroke == nil or Stroke >= 0.999) then
			Object.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
			Object.TextStrokeTransparency = 0.35
		end
	end
	return Object
end

local function Tween(Object, Time, Properties, Style, Direction)
	local T = TweenService:Create(Object, TweenInfo.new(Time, Style or Enum.EasingStyle.Quint, Direction or Enum.EasingDirection.Out), Properties)
	T:Play()
	return T
end

local function ResolveGradient(Info)
	Info = Info or {}
	local Color = Info.Color or Info.ColorSequence or Info.GradientColorSequence
	if typeof(Color) ~= "ColorSequence" then
		Color = ColorSequence.new(Library.Theme.Accent, Library.Theme.AccentDark)
	end
	return Color, Info.Rotation or 35, Info.Transparency
end

local function AddGradientTo(Target, GradientInfo)
	if not Target or typeof(GradientInfo) ~= "table" then
		return nil
	end
	local Color, Rotation, Transparency = ResolveGradient(GradientInfo)
	return New("UIGradient", {
		Parent = Target,
		Color = Color,
		Rotation = Rotation,
		Transparency = Transparency,
	})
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

local function SafeCallChanged(Picker)
	if not Picker or type(Picker.ChangedCallback) ~= "function" then
		return
	end
	local Value = Picker.Value
	task.spawn(function()
		pcall(function()
			Picker.ChangedCallback(Value)
		end)
	end)
end

local function RefreshKeybindPicker(Picker)
	if not Picker then
		return
	end
	if type(Picker.SetValue) == "function" then
		Picker:SetValue(Picker.Value)
	elseif type(Picker.Update) == "function" then
		Picker:Update()
	end
end

local function FireKeybind(Picker)
	if not Picker then
		return
	end
	if type(Picker.DoClick) == "function" then
		Picker:DoClick()
	end
	local Menu = Library.KeybindMenu
	if Menu and type(Menu.Refresh) == "function" then
		Menu:Refresh()
	end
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
	for Index = #(self._Toggles or {}), 1, -1 do
		local Toggle = self._Toggles[Index]
		if Toggle and Toggle.Render then
			pcall(function()
				Toggle.Render()
			end)
		else
			table.remove(self._Toggles, Index)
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
	return {MoonlightStyle, ObsidianStyle}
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

	if not Silent and type(self.OnStyleChange) == "function" then
		task.spawn(self.OnStyleChange, Normalized)
	end
	return true
end

function Library:CreateKeybindPanel(Parent)
	if self.KeybindFrame and self.KeybindFrame.Parent then
		return self.KeybindMenu
	end

	Parent = Parent or self.ScreenGui
	if not Parent then
		return nil
	end

	local Theme = self.Theme
	local M = self.Metrics or ComputeMetrics(self.Style)
	local IsMobile = self.IsMobile
	local Width = IsMobile and 210 or 240

	local Frame = New("Frame", {
		Name = "KeybindFrame",
		Parent = Parent,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(Width / 2 + 16), 0.5, 0),
		Size = UDim2.fromOffset(Width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
		ClipsDescendants = false,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, math.max(6, M.Corner))}),
		New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIGradient", {
			Color = Theme.GradientColorSequence,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.35),
				NumberSequenceKeypoint.new(0.5, 0.6),
				NumberSequenceKeypoint.new(1, 0.4),
			}),
			Rotation = 90,
		}),
	})
	self:AddThemeObject(Frame, {BackgroundColor3 = "Background", BackgroundTransparency = "GlassTransparency"})
	self:AddThemeObject(Frame:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	local Divider = New("Frame", {
		Name = "Divider",
		Parent = Frame,
		Position = UDim2.fromOffset(0, 34),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Outline,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 61,
	})
	self:AddThemeObject(Divider, {BackgroundColor3 = "Outline"})

	local TitleLabel = New("TextLabel", {
		Name = "Title",
		Parent = Frame,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 34),
		Text = "Keybinds",
		TextSize = IsMobile and 14 or 15,
		Font = M.FontBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = Theme.Text,
		ZIndex = 61,
	}, {
		New("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 40)}),
	})
	self:AddThemeObject(TitleLabel, {TextColor3 = "Text"})

	local CollapseButton = New("TextButton", {
		Name = "Collapse",
		Parent = Frame,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0, 17),
		Size = UDim2.fromOffset(24, 24),
		BackgroundTransparency = 1,
		Text = "▾",
		TextSize = 16,
		Font = M.FontBold,
		TextColor3 = Theme.TextDark,
		ZIndex = 62,
	})
	self:AddThemeObject(CollapseButton, {TextColor3 = "TextDark"})

	local Container = New("ScrollingFrame", {
		Name = "KeybindContainer",
		Parent = Frame,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 35),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.Outline,
		BorderSizePixel = 0,
		ZIndex = 61,
	}, {
		New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6)}),
		New("UIPadding", {
			PaddingTop = UDim.new(0, 7),
			PaddingBottom = UDim.new(0, 7),
			PaddingLeft = UDim.new(0, 7),
			PaddingRight = UDim.new(0, 7),
		}),
	})
	self:AddThemeObject(Container, {ScrollBarImageColor3 = "Outline"})

	MakeDraggable(TitleLabel, Frame, self)

	local KeybindMenu = {
		Collapsed = false,
		Frame = Frame,
		Container = Container,
		Divider = Divider,
		Toggles = {},
	}

	function KeybindMenu:SetVisible(State)
		State = State == true
		Frame.Visible = State
		return State
	end

	function KeybindMenu:IsVisible()
		return Frame.Visible == true
	end

	function KeybindMenu:Toggle()
		return self:SetVisible(not Frame.Visible)
	end

	function KeybindMenu:SetCollapsed(Collapsed)
		Collapsed = Collapsed == true
		KeybindMenu.Collapsed = Collapsed
		Container.Visible = not Collapsed
		Divider.Visible = not Collapsed
		if Collapsed then
			Frame.AutomaticSize = Enum.AutomaticSize.None
			Frame.Size = UDim2.fromOffset(Width, 34)
			CollapseButton.Text = "▸"
		else
			Frame.AutomaticSize = Enum.AutomaticSize.Y
			Frame.Size = UDim2.fromOffset(Width, 0)
			CollapseButton.Text = "▾"
		end
	end

	function KeybindMenu:ToggleCollapsed()
		self:SetCollapsed(not self.Collapsed)
	end

	function KeybindMenu:Refresh()
		for _, Toggle in ipairs(self.Toggles) do
			if Toggle and Toggle.Update then
				Toggle:Update()
			end
		end
	end

	function KeybindMenu:Clear()
		for _, Toggle in ipairs(self.Toggles) do
			if Toggle and Toggle.Holder and Toggle.Holder.Parent then
				Toggle.Holder:Destroy()
			end
		end
		self.Toggles = {}
	end

	function KeybindMenu:Destroy()
		if Frame and Frame.Parent then
			Frame:Destroy()
		end
		self.Toggles = {}
		if Library.KeybindFrame == Frame then
			Library.KeybindFrame = nil
			Library.KeybindContainer = nil
			Library.KeybindMenu = nil
		end
	end

	CollapseButton.MouseButton1Click:Connect(function()
		KeybindMenu:ToggleCollapsed()
	end)

	self.KeybindFrame = Frame
	self.KeybindContainer = Container
	self.KeybindMenu = KeybindMenu
	return KeybindMenu
end

function Library:ToggleKeybindPanel(State)
	local Menu = self.KeybindMenu
	if not Menu or not Menu.Frame or not Menu.Frame.Parent then
		if State == false then
			return false
		end
		self:CreateKeybindPanel(self.ScreenGui)
		Menu = self.KeybindMenu
	end
	if not Menu then
		return false
	end
	if State == nil then
		return Menu:Toggle()
	end
	return Menu:SetVisible(State)
end

function Library:SetKeybindEnabled(State)
	State = State ~= false
	self.KeybindEnabled = State
	self:ToggleKeybindPanel(State and true or false)
	return State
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


local KeySystemDefaults = {
	Title = "MoonLight",
	SubTitle = "Glass Access",
	KeyLabel = "License Key",
	Placeholder = "Enter your key...",
	ActivateText = "Activate",
	CopyText = "Copy Key",
	GetKeyText = "Get Key",
	GetKeyUrl = "",
	ApiUrl = "",
	Keys = {},
	KeyFile = "MoonLight/key.txt",
	SaveKey = true,
	AutoCheck = true,
}

local KeySystem = {}
KeySystem.__index = KeySystem

local function Trim(Text)
	return (string.gsub(tostring(Text or ""), "^%s*(.-)%s*$", "%1"))
end

local function UrlEncode(Text)
	return tostring(Text):gsub("([^%w%-%._~])", function(Character)
		return string.format("%%%02X", string.byte(Character))
	end)
end

local function ReadStoredKey(Path)
	local Ok, Result = pcall(function()
		if type(isfile) == "function" and type(readfile) == "function" and isfile(Path) then
			return readfile(Path)
		end
	end)
	if Ok and type(Result) == "string" then
		return Result
	end
	return nil
end

local function WriteStoredKey(Path, Value)
	pcall(function()
		if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder("MoonLight") then
			makefolder("MoonLight")
		end
		if type(writefile) == "function" then
			writefile(Path, Value)
		end
	end)
end

local function KeyResponseValid(Body)
	local Lower = string.lower(tostring(Body or ""))
	if string.find(Lower, "invalid", 1, true) or string.find(Lower, "expired", 1, true) then
		return false
	end
	if Lower == "true" or Lower == "valid" or Lower == "success" or Lower == "ok" then
		return true
	end
	if string.find(Lower, '"valid"%s*:%s*true') or string.find(Lower, '"success"%s*:%s*true') or string.find(Lower, '"status"%s*:%s*"ok"') then
		return true
	end
	return false
end

local function RemoveKeyBlur()
	for _, Child in ipairs(Lighting:GetChildren()) do
		if Child:IsA("BlurEffect") and Child.Name == "MoonLightKeyBlur" then
			Child:Destroy()
		end
	end
end

local function AddKeyBlur()
	RemoveKeyBlur()
	local Blur = Instance.new("BlurEffect")
	Blur.Name = "MoonLightKeyBlur"
	Blur.Size = 22
	Blur.Parent = Lighting
end

function KeySystem.new(LibraryRef, Options)
	local self = setmetatable({}, KeySystem)
	self.Library = LibraryRef
	self.Options = Options or {}
	for Key, Value in pairs(KeySystemDefaults) do
		if self.Options[Key] == nil then
			self.Options[Key] = Value
		end
	end
	self.Theme = LibraryRef.Theme
	self.Busy = false
	self.Granted = false
	self:Build()
	self:Show()
	if self.Options.AutoCheck then
		self:AutoCheck()
	end
	return self
end

function KeySystem:Build()
	local Theme = self.Theme
	local Options = self.Options
	local Viewport = GetViewport()
	local Mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local PanelWidth = Mobile and math.clamp(Viewport.X - 40, 300, 430) or 430
	local PanelHeight = math.min(336, math.max(300, Viewport.Y - 32))

	local ScreenGui = New("ScreenGui", {
		Name = "MoonLightKeySystem",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 1000,
	})
	pcall(function()
		ScreenGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ScreenGui.Parent then
		ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
	self.ScreenGui = ScreenGui

	local Overlay = New("Frame", {
		Parent = ScreenGui,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 1,
	})
	self.Overlay = Overlay

	local Panel = New("CanvasGroup", {
		Parent = ScreenGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(PanelWidth, PanelHeight),
		BackgroundColor3 = Theme.Background,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		ZIndex = 2,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 16)}),
		New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
		New("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.78),
				NumberSequenceKeypoint.new(0.5, 0.94),
				NumberSequenceKeypoint.new(1, 0.82),
			}),
			Rotation = 90,
		}),
		New("UIPadding", {
			PaddingTop = UDim.new(0, 22),
			PaddingBottom = UDim.new(0, 18),
			PaddingLeft = UDim.new(0, 22),
			PaddingRight = UDim.new(0, 22),
		}),
	})
	self.Panel = Panel

	local PanelScale = New("UIScale", {Parent = Panel, Scale = 0.94})
	self.PanelScale = PanelScale

	New("TextLabel", {
		Parent = Panel,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 28),
		Font = Enum.Font.GothamBold,
		TextSize = 22,
		Text = Options.Title,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, {
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 180, 255)),
				ColorSequenceKeypoint.new(1, Theme.Accent),
			}),
			Rotation = 15,
		}),
	})

	New("TextLabel", {
		Parent = Panel,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 0, 18),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		Text = Options.SubTitle,
		TextColor3 = Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	})

	New("Frame", {
		Parent = Panel,
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = Theme.Outline,
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 3,
	})

	New("TextLabel", {
		Parent = Panel,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 68),
		Size = UDim2.new(1, 0, 0, 14),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		Text = Options.KeyLabel,
		TextColor3 = Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	})

	local InputFrame = New("Frame", {
		Parent = Panel,
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = Theme.Inline,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 8)}),
		New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
		New("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
	})

	local Input = New("TextBox", {
		Parent = InputFrame,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.Gotham,
		TextSize = 14,
		Text = "",
		PlaceholderText = Options.Placeholder,
		PlaceholderColor3 = Theme.TextDark,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 4,
	})
	self.Input = Input

	local Status = New("TextLabel", {
		Parent = Panel,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 134),
		Size = UDim2.new(1, 0, 0, 18),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		Text = "",
		TextColor3 = Theme.TextDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	})
	self.Status = Status

	local Activate = New("TextButton", {
		Parent = Panel,
		Position = UDim2.fromOffset(0, 162),
		Size = UDim2.new(0.58, -4, 0, 38),
		BackgroundColor3 = Theme.Accent,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		Text = Options.ActivateText,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		AutoButtonColor = false,
		ZIndex = 3,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 8)}),
		New("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Theme.Accent),
				ColorSequenceKeypoint.new(1, Theme.AccentDark),
			}),
			Rotation = 10,
		}),
	})
	self.ActivateButton = Activate

	local Copy = New("TextButton", {
		Parent = Panel,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 162),
		Size = UDim2.new(0.4, -4, 0, 38),
		BackgroundColor3 = Theme.Inline,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		Text = Options.CopyText,
		TextColor3 = Theme.Text,
		AutoButtonColor = false,
		ZIndex = 3,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, 8)}),
		New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
	})
	self.CopyButton = Copy

	local GetKey = New("TextButton", {
		Parent = Panel,
		Position = UDim2.fromOffset(0, 210),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		Text = Options.GetKeyUrl ~= "" and Options.GetKeyText or "",
		TextColor3 = Theme.Accent,
		TextTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		Visible = Options.GetKeyUrl ~= "",
		ZIndex = 3,
	})
	self.GetKeyButton = GetKey

	New("TextLabel", {
		Parent = Panel,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		Text = "MoonLight  •  Glass UI",
		TextColor3 = Theme.TextDark,
		TextTransparency = 0.45,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 3,
	})

	Activate.MouseEnter:Connect(function()
		Tween(Activate, 0.15, {BackgroundColor3 = Theme.AccentDark})
	end)
	Activate.MouseLeave:Connect(function()
		Tween(Activate, 0.15, {BackgroundColor3 = Theme.Accent})
	end)
	Activate.MouseButton1Click:Connect(function()
		self:Activate()
	end)

	Copy.MouseButton1Click:Connect(function()
		self:CopyKey()
	end)

	GetKey.MouseButton1Click:Connect(function()
		self:CopyGetKey()
	end)

	Input.FocusLost:Connect(function(EnterPressed)
		if EnterPressed then
			self:Activate()
		end
	end)
end

function KeySystem:SetStatus(Text, Color)
	if not self.Status or not self.Status.Parent then
		return
	end
	self.Status.Text = Text or ""
	self.Status.TextColor3 = Color or self.Theme.TextDark
end

function KeySystem:Shake()
	local Panel = self.Panel
	if not Panel or not Panel.Parent then
		return
	end
	Tween(Panel, 0.05, {Position = UDim2.new(0.5, 8, 0.5, 0)})
	task.delay(0.06, function()
		if Panel.Parent then
			Tween(Panel, 0.05, {Position = UDim2.new(0.5, -8, 0.5, 0)})
		end
	end)
	task.delay(0.12, function()
		if Panel.Parent then
			Tween(Panel, 0.05, {Position = UDim2.fromScale(0.5, 0.5)})
		end
	end)
end

function KeySystem:Grant(Key)
	if self.Granted then
		return
	end
	self.Granted = true
	self.Busy = false
	self:SetStatus("Access granted", Color3.fromRGB(90, 220, 145))
	if self.ActivateButton then
		self.ActivateButton.Text = "Access granted"
	end
	if self.Options.SaveKey ~= false and type(Key) == "string" and Key ~= "" then
		WriteStoredKey(self.Options.KeyFile, Key)
	end
	task.delay(0.4, function()
		self:Close(function()
			if type(self.Options.OnSuccess) == "function" then
				task.spawn(self.Options.OnSuccess, Key)
			end
		end)
	end)
end

function KeySystem:Fail(Message, Key)
	self.Busy = false
	if self.ActivateButton then
		self.ActivateButton.Text = self.Options.ActivateText
	end
	self:SetStatus(Message or "Invalid key", Color3.fromRGB(255, 90, 90))
	self:Shake()
	if type(self.Options.OnFail) == "function" then
		task.spawn(self.Options.OnFail, Key, Message)
	end
end

function KeySystem:ResolveUrl(Key)
	local ApiUrl = tostring(self.Options.ApiUrl or "")
	local Encoded = UrlEncode(Key)
	if string.find(ApiUrl, "{key}", 1, true) then
		return (string.gsub(ApiUrl, "{key}", function()
			return Encoded
		end))
	end
	local Separator = string.find(ApiUrl, "?", 1, true) and "&" or "?"
	return ApiUrl .. Separator .. "key=" .. Encoded
end

function KeySystem:Validate(Key, Callback)
	local Options = self.Options
	if type(Options.Validate) == "function" then
		local Ok, Valid, Message = pcall(Options.Validate, Key)
		if not Ok then
			Callback(false, "Validation error")
			return
		end
		if type(Valid) == "table" then
			Callback(Valid.Valid == true or Valid.valid == true, Valid.Message or Valid.message or (Valid.Valid and "Access granted" or "Invalid key"))
		else
			Callback(Valid == true, Message or (Valid and "Access granted" or "Invalid key"))
		end
		return
	end

	if type(Options.ApiUrl) == "string" and Options.ApiUrl ~= "" then
		local Ok, Body = pcall(function()
			return game:HttpGet(self:ResolveUrl(Key))
		end)
		if not Ok then
			Callback(false, "Network error")
			return
		end
		local Valid = KeyResponseValid(Body)
		local Message
		if type(Options.ParseResponse) == "function" then
			local ParseOk, ParsedValid, ParsedMessage = pcall(Options.ParseResponse, Body)
			if ParseOk then
				Valid = ParsedValid == true
				Message = ParsedMessage
			end
		end
		Callback(Valid, Message or (Valid and "Access granted" or "Invalid key"))
		return
	end

	local Valid = false
	local Keys = Options.Keys or {}
	if type(Keys) == "table" then
		for Index, Value in pairs(Keys) do
			if type(Index) == "number" then
				if Value == Key then
					Valid = true
				end
			elseif Index == Key and Value ~= false then
				Valid = true
			end
		end
	end
	Callback(Valid, Valid and "Access granted" or "Invalid key")
end

function KeySystem:Activate()
	if self.Busy or self.Granted then
		return
	end
	local Key = Trim(self.Input and self.Input.Text or "")
	if Key == "" then
		self:SetStatus("Enter a key first", Color3.fromRGB(255, 170, 90))
		self:Shake()
		return
	end
	self.Busy = true
	self:SetStatus("Checking key...", self.Theme.TextDark)
	if self.ActivateButton then
		self.ActivateButton.Text = "Checking..."
	end
	task.spawn(function()
		self:Validate(Key, function(Valid, Message)
			if not self.ScreenGui then
				return
			end
			if Valid then
				self:Grant(Key)
			else
				self:Fail(Message or "Invalid key", Key)
			end
		end)
	end)
end

function KeySystem:CopyKey()
	local Key = self.Input and self.Input.Text or ""
	if Key == "" then
		self:SetStatus("Nothing to copy", Color3.fromRGB(255, 170, 90))
		return
	end
	local Ok = pcall(function()
		if type(setclipboard) == "function" then
			setclipboard(Key)
		end
	end)
	if Ok then
		self:SetStatus("Key copied", self.Theme.Accent)
	else
		self:SetStatus("Clipboard unavailable", Color3.fromRGB(255, 90, 90))
	end
end

function KeySystem:CopyGetKey()
	local Url = self.Options.GetKeyUrl or ""
	if Url == "" then
		return
	end
	local Ok = pcall(function()
		if type(setclipboard) == "function" then
			setclipboard(Url)
		end
	end)
	if Ok then
		self:SetStatus("Get-key link copied", self.Theme.Accent)
	else
		self:SetStatus("Clipboard unavailable", Color3.fromRGB(255, 90, 90))
	end
end

function KeySystem:AutoCheck()
	if self.Options.SaveKey == false then
		return
	end
	local Saved = ReadStoredKey(self.Options.KeyFile)
	if not Saved then
		return
	end
	Saved = Trim(Saved)
	if Saved == "" then
		return
	end
	if self.Input then
		self.Input.Text = Saved
	end
	self:SetStatus("Checking saved key...", self.Theme.TextDark)
	self:Activate()
end

function KeySystem:Show()
	if not self.ScreenGui then
		return
	end
	AddKeyBlur()
	self.ScreenGui.Enabled = true
	if self.Panel then
		self.Panel.GroupTransparency = 1
		Tween(self.Panel, 0.28, {GroupTransparency = 0})
	end
	if self.PanelScale then
		self.PanelScale.Scale = 0.94
		Tween(self.PanelScale, 0.28, {Scale = 1})
	end
end

function KeySystem:Close(Callback)
	if not self.ScreenGui then
		if Callback then
			Callback()
		end
		return
	end
	if self.Panel then
		Tween(self.Panel, 0.24, {GroupTransparency = 1})
	end
	if self.PanelScale then
		Tween(self.PanelScale, 0.24, {Scale = 0.94})
	end
	if self.Overlay then
		Tween(self.Overlay, 0.24, {BackgroundTransparency = 1})
	end
	local ScreenGui = self.ScreenGui
	task.delay(0.26, function()
		RemoveKeyBlur()
		if ScreenGui and ScreenGui.Parent then
			ScreenGui:Destroy()
		end
		if self.ScreenGui == ScreenGui then
			self.ScreenGui = nil
		end
		if self.Library and self.Library._KeySystem == self then
			self.Library._KeySystem = nil
		end
		if Callback then
			Callback()
		end
	end)
end

function KeySystem:Destroy()
	RemoveKeyBlur()
	if self.ScreenGui then
		pcall(function()
			self.ScreenGui:Destroy()
		end)
		self.ScreenGui = nil
	end
	if self.Library and self.Library._KeySystem == self then
		self.Library._KeySystem = nil
	end
	self.Panel = nil
	self.Overlay = nil
	self.Input = nil
	self.Status = nil
	self.ActivateButton = nil
end

function Library:CreateKeySystem(Options)
	if self._KeySystem then
		pcall(function()
			self._KeySystem:Destroy()
		end)
	end
	self._KeySystem = KeySystem.new(self, Options)
	return self._KeySystem
end

function Library:KeySystem(Options)
	return self:CreateKeySystem(Options)
end

function Library:EnsureFloatingLayer()
	if self.FloatingSpritesGui and self.FloatingSpritesGui.Parent then
		return self.FloatingSpritesGui
	end
	local Layer = New("ScreenGui", {
		Name = "MoonLightFloatingSprites",
		DisplayOrder = 1001,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
	})
	pcall(function()
		Layer.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not Layer.Parent then
		Layer.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end
	self.FloatingSpritesGui = Layer
	self._FloatingSprites = self._FloatingSprites or {}
	return Layer
end

function Library:AddFloatingSprite(Info)
	Info = Info or {}
	local Layer = Info.Parent or self:EnsureFloatingLayer()
	local ImageObject = New("ImageLabel", {
		Parent = Layer,
		AnchorPoint = Info.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		Image = ResolveImage(Info.Image or Info.Url or "", {
			FileName = Info.FileName or Info.Name,
			Folder = Info.Folder,
			ForceRedownload = Info.ForceRedownload,
		}),
		ImageColor3 = Info.Color or Color3.fromRGB(255, 255, 255),
		ImageTransparency = Info.Transparency or 0,
		Position = Info.Position or UDim2.new(0.5, 0, 0, 96),
		ScaleType = Info.ScaleType or Enum.ScaleType.Fit,
		Size = Info.Size or UDim2.fromOffset(96, 96),
		Visible = Info.Visible ~= false,
		ZIndex = tonumber(Info.ZIndex) or 50000,
	})
	local Sprite = {
		Image = Info.Image or Info.Url or "",
		ImageObject = ImageObject,
		Visible = Info.Visible ~= false,
		Playing = Info.Playing ~= false,
		Type = "FloatingSprite",
	}
	function Sprite:Play()
		self.Playing = true
		Library:AnimateSprite(ImageObject, {
			Frames = Info.Frames,
			FrameSize = Info.FrameSize,
			FrameCount = Info.FrameCount,
			Columns = Info.Columns,
			Fps = Info.Fps or Info.FPS,
			Loop = Info.Loop,
		})
	end
	function Sprite:Stop()
		self.Playing = false
		Library:StopSprite(ImageObject)
	end
	function Sprite:SetImage(NewImage)
		self.Image = NewImage
		ImageObject.Image = ResolveImage(NewImage, {FileName = Info.FileName, Folder = Info.Folder})
		if self.Playing then
			self:Play()
		end
	end
	function Sprite:SetVisible(Visible)
		self.Visible = Visible ~= false
		ImageObject.Visible = self.Visible
	end
	function Sprite:SetPosition(Position)
		ImageObject.Position = Position
	end
	function Sprite:SetSize(Size)
		ImageObject.Size = Size
	end
	function Sprite:SetZIndex(ZIndex)
		ImageObject.ZIndex = tonumber(ZIndex) or ImageObject.ZIndex
	end
	function Sprite:SetParent(Parent)
		ImageObject.Parent = Parent
	end
	function Sprite:BringToFront()
		if Library.FloatingSpritesGui then
			Library.FloatingSpritesGui.DisplayOrder = math.max(Library.FloatingSpritesGui.DisplayOrder, 1001)
		end
		ImageObject.ZIndex = math.max(ImageObject.ZIndex, 50000)
	end
	function Sprite:Destroy()
		self:Stop()
		ImageObject:Destroy()
	end
	self._FloatingSprites = self._FloatingSprites or {}
	table.insert(self._FloatingSprites, Sprite)
	if Sprite.Playing then
		Sprite:Play()
	end
	Sprite:BringToFront()
	return Sprite
end

function Library:ClearFloatingSprites()
	for _, Sprite in ipairs(self._FloatingSprites or {}) do
		pcall(function()
			Sprite:Destroy()
		end)
	end
	self._FloatingSprites = {}
end

function Library:Notify(Info)
	Info = Info or {}
	local Container = self._NotifyGui
	if not Container or not Container.Parent then
		return nil
	end

	local IsObsidian = self.Style == ObsidianStyle
	local Variant = Info.Type or Info.Variant or "Info"
	local VariantColors = {
		Info = self.Theme.Accent,
		Success = Color3.fromRGB(90, 220, 145),
		Warning = Color3.fromRGB(255, 180, 80),
		Error = Color3.fromRGB(255, 90, 90),
		Loading = self.Theme.Accent,
	}
	local Accent = ResolveColor(Info.AccentColor, VariantColors[Variant] or self.Theme.Accent)
	local Duration = tonumber(Info.Duration) or 4
	if Duration < 0 then
		Duration = 0
	end

	self._NotifyId = (self._NotifyId or 0) + 1
	local Id = self._NotifyId

	local Card = New("CanvasGroup", {
		Parent = Container,
		BackgroundColor3 = self.Theme.Background,
		BackgroundTransparency = 0.5,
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

	local AccentBar = New("Frame", {
		Parent = Card,
		BackgroundColor3 = Accent,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2),
		LayoutOrder = 0,
	}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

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
		CreateIcon(TitleRow, Info.Icon or (Variant == "Success" and "check-circle" or Variant == "Error" and "x-circle" or Variant == "Warning" and "alert-triangle" or "bell"), 13, Accent)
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
		Text = Info.Title or Variant,
		TextColor3 = self.Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	self:AddThemeObject(TitleLabel, {TextColor3 = "Text"})

	local ContentText = Info.Content or Info.Description or ""
	if ContentText ~= "" then
		local ContentLabel = New("TextLabel", {
			Parent = Body,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 2,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			Text = ContentText,
			TextColor3 = self.Theme.TextDark,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		})
		self:AddThemeObject(ContentLabel, {TextColor3 = "TextDark"})
	end

	local Actions = Info.Actions
	if type(Actions) == "table" and #Actions > 0 then
		local ActionRow = New("Frame", {
			Parent = Body,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 24),
			LayoutOrder = 3,
		}, {New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})})
		for Index, Action in ipairs(Actions) do
			if type(Action) == "table" then
				local ActionButton = New("TextButton", {
					Parent = ActionRow,
					BackgroundColor3 = Action.AccentColor or Accent,
					BackgroundTransparency = 0.75,
					BorderSizePixel = 0,
					Size = UDim2.fromOffset(math.clamp(tonumber(Action.Width) or 78, 48, 160), 22),
					Font = Enum.Font.GothamBold,
					TextSize = 11,
					Text = tostring(Action.Text or Action.Title or "Action"),
					TextColor3 = Action.TextColor or Accent,
					AutoButtonColor = false,
					LayoutOrder = Index,
					ZIndex = 4,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 5)}),
					New("UIStroke", {Color = Action.AccentColor or Accent, Thickness = 1, Transparency = 0.45}),
				})
				ActionButton.MouseButton1Click:Connect(function()
					if type(Action.Callback) == "function" then
						task.spawn(Action.Callback)
					end
				end)
			end
		end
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

	if Info.CloseButton ~= false then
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
		CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, 0.12, {TextColor3 = Accent}) end)
		CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, 0.12, {TextColor3 = self.Theme.TextDark}) end)
		CloseBtn.MouseButton1Click:Connect(Close)
	end

	if Info.Dismissible == true then
		Card.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				Close()
			end
		end)
	end

	local ProgressInfo = Info.Progress
	local ShowProgress = ProgressInfo ~= false
	if ShowProgress then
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
			BackgroundColor3 = Accent,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
		if type(ProgressInfo) == "number" then
			Progress.Size = UDim2.fromScale(math.clamp(ProgressInfo, 0, 1), 1)
		elseif type(ProgressInfo) == "table" and tonumber(ProgressInfo.Value) then
			Progress.Size = UDim2.fromScale(math.clamp(tonumber(ProgressInfo.Value), 0, 1), 1)
		elseif Duration > 0 then
			ProgressTween = TweenService:Create(
				Progress,
				TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
				{Size = UDim2.fromScale(0, 1)}
			)
			ProgressTween:Play()
		end
	end

	Tween(Card, 0.28, {GroupTransparency = 0, Position = UDim2.fromOffset(0, 0)})
	if Duration > 0 then
		task.delay(Duration, Close)
	end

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
	self.KeybindEnabled = Options.KeybindEnabled ~= false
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
	self.ScreenGui = ScreenGui

	pcall(function()
		ScreenGui.Destroying:Connect(function()
			Library:SetBlur(false)
		end)
	end)

	self:SetBlur(false)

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
		BackgroundTransparency = 0.5,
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
				WatermarkStats.Text = Fps .. " FPS | " .. Ping .. " ms"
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
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Visible = false,
		ClipsDescendants = true,
		AutoButtonColor = IsObsidian and false or nil,
		Text = IsObsidian and "" or nil,
	}, {
		New("UICorner", {CornerRadius = UDim.new(0, M.Corner)}),
		New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
	})
	self:AddThemeObject(Main, {BackgroundColor3 = "Background", BackgroundTransparency = "GlassTransparency"})
	self:AddThemeObject(Main:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

	local MainGradient = New("UIGradient", {
		Parent = Main,
		Color = Theme.GradientColorSequence,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.2, 0.5),
			NumberSequenceKeypoint.new(0.45, 0.6),
			NumberSequenceKeypoint.new(0.72, 0.45),
			NumberSequenceKeypoint.new(1, 0.3),
		}),
		Rotation = 55,
	})
	self:AddThemeObject(MainGradient, {Color = "GradientColorSequence", Rotation = "GradientRotation"})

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
	local BackgroundVideoFrame = New("VideoFrame", {
		Name = "BackgroundVideo",
		Parent = Main,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Video = "",
		Visible = false,
		ZIndex = 0,
	})
	local MainCorner = Main:FindFirstChildWhichIsA("UICorner")
	if MainCorner then
		MainCorner:Clone().Parent = BackgroundImageLabel
		MainCorner:Clone().Parent = BackgroundVideoFrame
	end
	self:AddThemeObject(BackgroundImageLabel, {Image = "BackgroundImage"})

	local MainScale = New("UIScale", {Parent = Main, Scale = M.Scale * 0.96})

	local function RefreshBackgroundImage()
		local Image = Library.Theme.BackgroundImage or ""
		local ResolvedVideo = ResolveBackgroundVideo(Image)
		if ResolvedVideo ~= "" and ResolvedVideo ~= false then
			BackgroundImageLabel.Image = ""
			BackgroundImageLabel.ImageTransparency = 1
			BackgroundVideoFrame.Video = ResolvedVideo
			BackgroundVideoFrame.Visible = true
			pcall(function()
				BackgroundVideoFrame:Play()
			end)
			return
		end
		BackgroundVideoFrame.Visible = false
		pcall(function()
			BackgroundVideoFrame:Pause()
		end)
		local Resolved = ResolveBackgroundImage(Image)
		BackgroundImageLabel.Image = Resolved
		BackgroundImageLabel.ImageTransparency = Resolved ~= "" and 0.35 or 1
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
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
		})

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
			BackgroundTransparency = 0.55,
			Position = UDim2.fromOffset(SidebarWidth + 1, TopbarHeight + 1),
			Size = UDim2.new(1, -(SidebarWidth + 1), 1, -(TopbarHeight + 2 + M.FooterHeight)),
			ZIndex = 2,
		}, {
			New("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}),
		})
		self:AddThemeObject(PageContainer, {BackgroundColor3 = "PageBackground", BackgroundTransparency = "GlassTransparency"})

		Footer = New("Frame", {
			Parent = Main,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, M.FooterHeight),
			BackgroundColor3 = Theme.PageBackground,
			BackgroundTransparency = 0.6,
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		self:AddThemeObject(Footer, {BackgroundColor3 = "PageBackground", BackgroundTransparency = "GlassTransparency"})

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
		self:AddThemeObject(Sidebar, {BackgroundColor3 = "Background", BackgroundTransparency = "GlassTransparency"})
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

	local function CreateDynamicIslandToggle()
		local IslandGui = New("ScreenGui", {
			Name = "MoonLightDynamicIsland",
			DisplayOrder = 1003,
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
		})
		pcall(function()
			IslandGui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
		end)
		if not IslandGui.Parent then
			IslandGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
		end

		local Button = New("TextButton", {
			Parent = IslandGui,
			Name = "DynamicIsland",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.fromOffset(132, 34),
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			ClipsDescendants = true,
			ZIndex = 1,
		}, {
			New("UICorner", {CornerRadius = UDim.new(1, 0)}),
			New("UIStroke", {Color = Theme.Outline, Thickness = 1.3, Transparency = 0.25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
			New("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.55),
					NumberSequenceKeypoint.new(0.5, 0.82),
					NumberSequenceKeypoint.new(1, 0.55),
				}),
				Rotation = 20,
			}),
		})

		local Dot = New("Frame", {
			Parent = Button,
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 12, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = Theme.Accent,
			BackgroundTransparency = 0.15,
			BorderSizePixel = 0,
			ZIndex = 2,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
		New("Frame", {
			Parent = Dot,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

		local TitleLabel = New("TextLabel", {
			Parent = Button,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(38, 0),
			Size = UDim2.new(1, -86, 1, 0),
			Font = M.FontBold,
			TextSize = 11,
			Text = "MoonLight",
			TextColor3 = Theme.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 2,
		})

		local StateLabel = New("TextLabel", {
			Parent = Button,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromOffset(40, 16),
			BackgroundTransparency = 1,
			Font = M.FontBold,
			TextSize = 9,
			Text = "OPEN",
			TextColor3 = Theme.Accent,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 2,
		})

		local Island = {Gui = IslandGui, Button = Button, TitleLabel = TitleLabel, StateLabel = StateLabel}
		local IdleToken = 0
		local Expanded = true
		local function Expand()
			Expanded = true
			IdleToken = IdleToken + 1
			Button.Visible = true
			Tween(Button, 0.24, {Size = UDim2.fromOffset(132, 34)})
			TitleLabel.Visible = true
			Tween(TitleLabel, 0.2, {TextTransparency = 0})
			StateLabel.Visible = true
			Tween(StateLabel, 0.2, {TextTransparency = 0})
		end
		local function ScheduleIdle()
			IdleToken = IdleToken + 1
			local Token = IdleToken
			task.delay(2.5, function()
				if Token == IdleToken and Button.Parent and Expanded then
					Expanded = false
					Tween(Button, 0.3, {Size = UDim2.fromOffset(78, 28)})
					Tween(TitleLabel, 0.2, {TextTransparency = 1})
					Tween(StateLabel, 0.2, {TextTransparency = 1})
				end
			end)
		end
		function Island:SetOpen(Open)
			Open = Open == true
			StateLabel.Text = Open and "CLOSE" or "OPEN"
			StateLabel.TextColor3 = Open and Theme.AccentDark or Theme.Accent
			Expand()
			ScheduleIdle()
		end
		function Island:SetVisible(Visible)
			Visible = Visible ~= false
			IslandGui.Enabled = Visible
			Button.Visible = Visible
		end
		function Island:SetText(Text)
			TitleLabel.Text = tostring(Text or "MoonLight")
		end
		function Island:SetAsset(Asset)
			if type(Asset) == "string" and Asset ~= "" then
				if IsHttpUrl(Asset) then
					Asset = Library:DownloadSprite(Asset, {FileName = "island_icon"})
				end
				local Icon = CreateIcon(Button, "moon", 14, Theme.Accent, 4)
				if Icon then
					Icon.AnchorPoint = Vector2.new(0, 0.5)
					Icon.Position = UDim2.new(0, 12, 0.5, 0)
					Icon.Image = Asset
					Dot.Visible = false
					TitleLabel.Position = UDim2.fromOffset(34, 0)
				end
			end
		end
		function Island:Expand()
			Expand()
		end
		function Island:ScheduleIdle()
			ScheduleIdle()
		end
		function Island:Destroy()
			if IslandGui.Parent then
				IslandGui:Destroy()
			end
		end

		Button.MouseEnter:Connect(function()
			Expand()
		end)
		Button.MouseButton1Click:Connect(function()
			Expand()
			ScheduleIdle()
		end)
		Island:SetOpen(Library.Open)
		return Island
	end

	local MobileButton
	local DynamicIsland
	if IsMobile then
		DynamicIsland = CreateDynamicIslandToggle()
		MobileButton = DynamicIsland.Button
		self._MobileButton = MobileButton
		self._DynamicIsland = DynamicIsland
	end

	CloseBtn.MouseButton1Click:Connect(function()
		if Library.Open then
			Library:Toggle()
		end
	end)

	local Loader = New("Frame", {
		Parent = ScreenGui,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.5,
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
		TextColor3 = Color3.fromRGB(110, 110, 130),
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

	function Window:SetDynamicIslandVisible(Visible)
		if Library._DynamicIsland then
			Library._DynamicIsland:SetVisible(Visible ~= false)
		end
	end

	function Window:SetDynamicIslandText(Text, Subtitle)
		if Library._DynamicIsland then
			Library._DynamicIsland:SetText(Text or Subtitle)
		end
	end

	function Window:SetDynamicIslandAsset(Asset)
		if Library._DynamicIsland then
			Library._DynamicIsland:SetAsset(Asset)
		end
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
		if Library._DynamicIsland then
			pcall(function()
				Library._DynamicIsland:Destroy()
			end)
			Library._DynamicIsland = nil
		end
		if Library.KeybindMenu then
			pcall(function()
				Library.KeybindMenu:Destroy()
			end)
		end
		if Library.KeybindFrame and Library.KeybindFrame.Parent then
			pcall(function()
				Library.KeybindFrame:Destroy()
			end)
		end
		Library.KeybindFrame = nil
		Library.KeybindContainer = nil
		Library.KeybindMenu = nil
		Library._KeybindPickers = nil
		Library._KeybindToggles = nil
		if Library._Window == Window then
			Library._Window = nil
		end
	end

	function Library:Toggle()
		if not Library._Window or Library._Window._Destroyed then
			return
		end
		Library.Open = not Library.Open
		if Library._DynamicIsland then
			Library._DynamicIsland:SetOpen(Library.Open)
		elseif MobileButton then
			MobileButton.Text = Library.Open and "Close" or "Open"
		end
		if Library.Open then
			Library:SetBlur(true)
			Main.Visible = true
			Tween(Main, 0.24, {BackgroundTransparency = Library.Theme.GlassTransparency})
			Tween(MainScale, 0.24, {Scale = M.Scale})
		else
			Library:SetBlur(false)
			Tween(Main, 0.2, {BackgroundTransparency = Library.Theme.GlassTransparency})
			local T = Tween(MainScale, 0.2, {Scale = M.Scale * 0.96})
			T.Completed:Connect(function()
				if not Library.Open then
					Main.Visible = false
				end
			end)
		end
	end

	function Window:CreateTab(Name, Icon, TabOptions)
		TabOptions = TabOptions or {}
		local Hidden = TabOptions.Hidden == true
		TabCount = TabCount + 1
		local Order = TabCount

		local TabButton
		local TabLabel
		local TabIcon
		local Indicator
		local TabPage
		local TabLeft
		local TabRight
		local ColumnSetSide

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
			if Hidden then
				TabButton.Parent = nil
			end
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

			local SegmentBar = New("Frame", {
				Name = "ColumnSegment",
				Parent = TabPage,
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundTransparency = 1,
				ZIndex = 3,
			})
			local SegHolder = New("Frame", {
				Parent = SegmentBar,
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(180, 26),
				BackgroundColor3 = Theme.Inline,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, {New("UICorner", {CornerRadius = UDim.new(0, 6)})})
			self:AddThemeObject(SegHolder, {BackgroundColor3 = "Inline"})
			local SegIndicator = New("Frame", {
				Name = "Indicator",
				Parent = SegHolder,
				Size = UDim2.new(0.5, -3, 1, -4),
				Position = UDim2.new(0, 2, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				ZIndex = 4,
			}, {New("UICorner", {CornerRadius = UDim.new(0, 5)})})
			self:AddThemeObject(SegIndicator, {BackgroundColor3 = "Accent"})

			local function MakeSegLabel(Text, Pos)
				local B = New("TextButton", {
					Parent = SegHolder,
					Size = UDim2.new(0.5, -3, 1, -4),
					Position = Pos,
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Font = M.Font,
					TextSize = 13,
					Text = Text,
					TextColor3 = Theme.Text,
					ZIndex = 6,
				})
				self:AddThemeObject(B, {TextColor3 = "Text"})
				return B
			end
			local SegLeft = MakeSegLabel("Left", UDim2.new(0, 2, 0.5, 0))
			local SegRight = MakeSegLabel("Right", UDim2.new(0.5, 1, 0.5, 0))

			for _, Col in ipairs({TabLeft, TabRight}) do
				Col.Position = UDim2.new(Col == TabRight and 1 or 0, 0, 0, 34)
				Col.Size = UDim2.new(0.5, -3, 1, -34)
			end

			local ActiveSide = 0
			local function SetSide(Side)
				if ActiveSide == Side then
					Side = 0
				end
				ActiveSide = Side
				if Side == 1 then
					SegIndicator.Position = UDim2.new(0, 2, 0.5, 0)
					TabLeft.Size = UDim2.new(1, 0, 1, -34)
					TabLeft.Position = UDim2.new(0, 0, 0, 34)
					TabRight.Visible = false
					SegLeft.TextColor3 = Theme.Background
					SegRight.TextColor3 = Theme.Text
				elseif Side == 2 then
					SegIndicator.Position = UDim2.new(0.5, 1, 0.5, 0)
					TabRight.Size = UDim2.new(1, 0, 1, -34)
					TabRight.Position = UDim2.new(0, 0, 0, 34)
					TabLeft.Visible = false
					SegRight.TextColor3 = Theme.Background
					SegLeft.TextColor3 = Theme.Text
				else
					SegIndicator.Position = UDim2.new(0, 2, 0.5, 0)
					TabLeft.Visible = true
					TabRight.Visible = true
					TabLeft.Size = UDim2.new(0.5, -3, 1, -34)
					TabRight.Size = UDim2.new(0.5, -3, 1, -34)
					SegLeft.TextColor3 = Theme.Text
					SegRight.TextColor3 = Theme.Text
				end
			end
			SegLeft.MouseButton1Click:Connect(function() SetSide(1) end)
			SegRight.MouseButton1Click:Connect(function() SetSide(2) end)
			ColumnSetSide = SetSide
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
			if Hidden then
				TabButton.Parent = nil
			end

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
					Size = UDim2.new(0.48, 0, 1, 0),
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = IsMobile and 4 or 3,
					ScrollBarImageColor3 = Theme.Accent,
					ScrollBarImageTransparency = 0.5,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ZIndex = 2,
				}, {
					New("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 15)}),
				})
				self:AddThemeObject(Column, {ScrollBarImageColor3 = "Accent"})
				return Column
			end

			TabLeft = MakeColumn(Vector2.new(0, 0), UDim2.fromOffset(0, 0))
			TabRight = MakeColumn(Vector2.new(1, 0), UDim2.fromScale(1, 0))
		end

		local Tab = {
			Page = TabPage,
			Button = TabButton,
			Left = TabLeft,
			Right = TabRight,
			Groups = {},
			Cards = {},
			Name = Name,
			Description = TabOptions.Description,
			Hidden = Hidden,
		}
		setmetatable(Tab, {__index = Library})
		if IsObsidian and ColumnSetSide then
			Tab.SetSide = ColumnSetSide
		end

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
				Tween(TabButton, 0.18, {BackgroundTransparency = 0.35})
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
					BackgroundTransparency = 0.6,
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
				local GroupStroke = GroupFrame:FindFirstChildWhichIsA("UIStroke")
				if GroupStroke then
					GroupStroke.Transparency = 0.4
				end
				self:AddThemeObject(GroupStroke, {Color = "Outline"})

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
				local ParentColumn = Side == 2 and Tab.Right or Tab.Left
				GroupFrame = New("Frame", {
					Parent = ParentColumn,
					BackgroundColor3 = Theme.Background,
					BackgroundTransparency = 0.6,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = GroupLayoutOrder,
					ZIndex = 3,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 8)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}),
					New("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, IsMobile and 8 or 6)}),
				})
				self:AddThemeObject(GroupFrame, {BackgroundColor3 = "Background", BackgroundTransparency = "GlassTransparency"})
				local GroupStroke = GroupFrame:FindFirstChildWhichIsA("UIStroke")
				if GroupStroke then
					GroupStroke.Transparency = 0.4
				end
				self:AddThemeObject(GroupStroke, {Color = "Outline"})

				GroupTitle = New("TextLabel", {
					Parent = GroupFrame,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 22),
					Font = M.FontBold,
					TextSize = IsMobile and 15 or 14,
					Text = tostring(GroupName),
					TextColor3 = Theme.TextDark,
					TextTransparency = 0.2,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 4,
				})
				self:AddThemeObject(GroupTitle, {TextColor3 = "TextDark"})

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
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, Height or M.RowHeight),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				})
				self:AddThemeObject(Root, {BackgroundColor3 = "ElementBackground"})
				local Divider = New("Frame", {
					Parent = Root,
					BackgroundColor3 = Theme.Outline,
					BackgroundTransparency = 0.85,
					BorderSizePixel = 0,
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, 0),
					Size = UDim2.new(1, -16, 0, 1),
					ZIndex = 4,
				})
				self:AddThemeObject(Divider, {BackgroundColor3 = "Outline"})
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
					BackgroundColor3 = Value and Theme.Accent or Theme.Outline,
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
					BackgroundColor3 = Value and Color3.fromRGB(255, 255, 255) or Theme.Text,
					BorderSizePixel = 0,
					ZIndex = 6,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})

				local ToggleObj = {Type = "Toggle", Value = Value}

				local function Render()
					if Value then
						Tween(Holder, 0.18, {BackgroundColor3 = Library.Theme.Accent})
						Tween(HolderStroke, 0.18, {Color = Library.Theme.Accent})
						Tween(Knob, 0.18, {Position = UDim2.new(1, -(KnobSize + Inset), 0.5, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
					else
						Tween(Holder, 0.18, {BackgroundColor3 = Library.Theme.Outline})
						Tween(HolderStroke, 0.18, {Color = Library.Theme.ElementStroke})
						Tween(Knob, 0.18, {Position = UDim2.new(0, Inset, 0.5, 0), BackgroundColor3 = Library.Theme.Text})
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
				ToggleObj.Render = Render

				Library._Toggles = Library._Toggles or {}
				table.insert(Library._Toggles, ToggleObj)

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
					BackgroundTransparency = 0.55,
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
					})
					self:AddThemeObject(Fill, {BackgroundColor3 = "Accent"})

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
					self:AddThemeObject(Knob, {BackgroundColor3 = "Accent"})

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

				self:RegisterFlag(Flag, SliderObj)
				return SliderObj
			end

			function Group:AddDropdown(Info)
				Info = Info or {}
				if Info.CardDropdown == true then
					return Group:AddCardDropdown(Info)
				end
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
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 8)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4}),
					New("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}),
				})
				self:AddThemeObject(Popup, {BackgroundColor3 = "Inline", BackgroundTransparency = "GlassTransparency"})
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

			function Group:AddCardDropdown(Info)
				Info = Info or {}
				local Text = Info.Text or "Select card"
				local Cards = Info.Cards or {}
				local Values = Info.Values or {}
				if #Values == 0 then
					for _, Card in ipairs(Cards) do
						local CardValue = Card.Value or Card.Name or Card.Title
						if CardValue ~= nil then
							table.insert(Values, CardValue)
						end
					end
				end
				local Value = Info.Default
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end
				local MaxVisible = Info.MaxVisible or 4
				local CardHeight = tonumber(Info.CardHeight) or 70
				local BarHeight = tonumber(Info.CardBarHeight) or 28
				local CardMap = {}
				for _, Card in ipairs(Cards) do
					local CardValue = Card.Value or Card.Name or Card.Title
					if CardValue ~= nil then
						CardMap[CardValue] = Card
					end
				end

				local Root = New("Frame", {
					Parent = Container,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, M.RowHeight),
					LayoutOrder = NextOrder(),
					ClipsDescendants = true,
					ZIndex = 4,
				})

				local Row = CreateRow(IsObsidian and 21 or M.RowHeight)
				Row.Parent = Root
				Row.ZIndex = 5
				CreateLabel(Row, Text, -(IsObsidian and 156 or 190))

				local Box = New("TextButton", {
					Parent = Row,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, IsObsidian and 0 or -6, 0.5, 0),
					Size = UDim2.fromOffset(IsObsidian and 150 or 184, IsObsidian and 19 or M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					ZIndex = 5,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 6)}),
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				local SelectedLabel = New("TextLabel", {
					Parent = Box,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(8, 0),
					Size = UDim2.new(1, -28, 1, 0),
					Font = M.Font,
					TextSize = IsObsidian and 12 or M.SmallFont,
					Text = "",
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 6,
				})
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

				local PopupHeight = CardHeight + 8
				local Popup = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 0, M.RowHeight + 5),
					Size = UDim2.new(1, 0, 0, PopupHeight),
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 8)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4}),
					New("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}),
				})
				self:AddThemeObject(Popup, {BackgroundColor3 = "Inline", BackgroundTransparency = "GlassTransparency"})
				local Scroll = New("ScrollingFrame", {
					Parent = Popup,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 1),
					CanvasSize = UDim2.new(0, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 2,
					ScrollBarImageColor3 = Theme.Accent,
					ScrollingDirection = Enum.ScrollingDirection.Y,
					ZIndex = 11,
				})
				local ItemHolder = New("Frame", {
					Parent = Scroll,
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 12,
				}, {New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4)})})

				local Open = false
				local ItemRefs = {}
				local function GetCard(CardValue)
					return CardMap[CardValue] or {Title = tostring(CardValue)}
				end
				local function GetDisplayText()
					local Card = Value ~= nil and GetCard(Value) or nil
					if Card then
						return tostring(Card.Title or Card.Value or Value)
					end
					return "Select..."
				end
				local function RenderChecks()
					for _, Ref in ipairs(ItemRefs) do
						local Selected = Value == Ref.Value
						Tween(Ref.Check, 0.12, {TextTransparency = Selected and 0 or 1})
						Tween(Ref.Stroke, 0.12, {Color = Selected and Library.Theme.Accent or ResolveColor(Ref.Card.StrokeColor, Library.Theme.Outline), Transparency = Selected and 0 or (Ref.Card.StrokeTransparency or 0.35)})
					end
					SelectedLabel.Text = GetDisplayText()
				end
				local DropdownObj = {Type = "CardDropdown", Value = Value}
				local function SetOpen(State)
					Open = State
					Tween(Arrow, 0.18, {Rotation = Open and 270 or 90})
					if Open then
						Popup.Visible = true
						Tween(Root, 0.2, {Size = UDim2.new(1, 0, 0, M.RowHeight + 5 + PopupHeight)})
					else
						Tween(Root, 0.2, {Size = UDim2.new(1, 0, 0, M.RowHeight)}).Completed:Connect(function()
							if not Open then
								Popup.Visible = false
							end
						end)
					end
				end
				local function ComputeHeight()
					PopupHeight = math.clamp(#Values, 1, MaxVisible) * (CardHeight + 4) + 8
				end
				local function BuildItems()
					for _, Child in ipairs(ItemHolder:GetChildren()) do
						if Child:IsA("GuiObject") then
							Child:Destroy()
						end
					end
					ItemRefs = {}
					for Index, CardValue in ipairs(Values) do
						local Card = GetCard(CardValue)
						local Item = New("TextButton", {
							Parent = ItemHolder,
							BackgroundColor3 = ResolveColor(Card.PreviewColor or Card.Color, Library.Theme.Inline),
							BackgroundTransparency = 0.08,
							BorderSizePixel = 0,
							ClipsDescendants = true,
							Size = UDim2.new(1, 0, 0, CardHeight),
							LayoutOrder = Index,
							Text = "",
							AutoButtonColor = false,
							ZIndex = 12,
						}, {
							New("UICorner", {CornerRadius = UDim.new(0, 5)}),
							New("UIStroke", {
								Color = ResolveColor(Card.StrokeColor, Library.Theme.Outline),
								Thickness = Card.StrokeThickness or 1,
								Transparency = Card.StrokeTransparency or 0.35,
							}),
						})
						if typeof(Card.Gradient) == "table" then
							AddGradientTo(Item, Card.Gradient)
						elseif typeof(Card.GradientColorSequence) == "ColorSequence" then
							AddGradientTo(Item, {
								Color = Card.GradientColorSequence,
								Rotation = Card.GradientRotation,
								Transparency = Card.GradientTransparency,
							})
						end
						if Card.Thumbnail and tostring(Card.Thumbnail) ~= "" then
							New("ImageLabel", {
								Parent = Item,
								BackgroundTransparency = 1,
								Image = ResolveImage(Card.Thumbnail, {FileName = Card.FileName}),
								ImageTransparency = Card.ThumbnailTransparency or 0.15,
								ScaleType = Enum.ScaleType.Crop,
								Size = UDim2.new(1, 0, 0, math.max(0, CardHeight - BarHeight + 6)),
								ZIndex = 13,
							})
						end
						local Bar = New("Frame", {
							Parent = Item,
							AnchorPoint = Vector2.new(0, 1),
							BackgroundColor3 = ResolveColor(Card.BottomBarColor, Library.Theme.Background),
							BackgroundTransparency = Card.BottomBarTransparency or 0.25,
							BorderSizePixel = 0,
							Position = UDim2.fromScale(0, 1),
							Size = UDim2.new(1, 0, 0, BarHeight),
							ZIndex = 14,
						})
						local Icon = CreateIcon(Bar, Card.Icon or "layout-grid", 14, Library.Theme.Accent, 15)
						local TextOffset = Icon and 26 or 8
						New("TextLabel", {
							Parent = Bar,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(TextOffset, 4),
							Size = UDim2.new(1, -TextOffset - 26, 0, 13),
							Font = M.FontBold,
							TextSize = 12,
							Text = tostring(Card.Title or CardValue),
							TextColor3 = Library.Theme.Text,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							ZIndex = 15,
						})
						New("TextLabel", {
							Parent = Bar,
							BackgroundTransparency = 1,
							Position = UDim2.fromOffset(TextOffset, 17),
							Size = UDim2.new(1, -TextOffset - 26, 0, 10),
							Font = M.Font,
							TextSize = 10,
							Text = tostring(Card.Description or Card.Desc or ""),
							TextColor3 = Library.Theme.TextDark,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							ZIndex = 15,
						})
						local Check = New("TextLabel", {
							Parent = Item,
							AnchorPoint = Vector2.new(1, 0),
							BackgroundTransparency = 1,
							Position = UDim2.new(1, -6, 0, 5),
							Size = UDim2.fromOffset(14, 14),
							Font = M.FontBold,
							TextSize = 11,
							Text = "●",
							TextColor3 = Library.Theme.Accent,
							TextTransparency = 1,
							ZIndex = 16,
						})
						Item.MouseEnter:Connect(function()
							Tween(Item, 0.12, {BackgroundTransparency = 0})
						end)
						Item.MouseLeave:Connect(function()
							Tween(Item, 0.12, {BackgroundTransparency = 0.08})
						end)
						Item.MouseButton1Click:Connect(function()
							Value = CardValue
							RenderChecks()
							DropdownObj.Value = Value
							SetOpen(false)
							task.spawn(Callback, Value, Card)
						end)
						local Stroke = Item:FindFirstChildWhichIsA("UIStroke")
						table.insert(ItemRefs, {Value = CardValue, Item = Item, Check = Check, Stroke = Stroke, Card = Card})
					end
					ComputeHeight()
					Popup.Size = UDim2.new(1, 0, 0, PopupHeight)
					if Open then
						Root.Size = UDim2.new(1, 0, 0, M.RowHeight + 5 + PopupHeight)
					end
					RenderChecks()
				end
				function DropdownObj:SetValue(NewValue, Silent)
					Value = NewValue
					self.Value = NewValue
					RenderChecks()
					if not Silent then
						task.spawn(Callback, NewValue, CardMap[NewValue])
					end
				end
				function DropdownObj:GetValue()
					return Value
				end
				function DropdownObj:AddCards(NewCards)
					for _, Card in ipairs(NewCards or {}) do
						local CardValue = Card.Value or Card.Name or Card.Title
						if CardValue ~= nil then
							CardMap[CardValue] = Card
							if not table.find(Values, CardValue) then
								table.insert(Values, CardValue)
							end
						end
					end
					BuildItems()
				end
				function DropdownObj:Refresh(NewValues)
					if type(NewValues) == "table" then
						Values = NewValues
					end
					BuildItems()
				end
				Box.MouseButton1Click:Connect(function()
					SetOpen(not Open)
				end)
				BuildItems()
				RenderChecks()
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
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.4}),
				})

				local Picker = New("Frame", {
					Parent = Root,
					Position = UDim2.new(0, 0, 0, BaseRowHeight + 6),
					Size = UDim2.new(1, 0, 0, PickerHeight),
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					Visible = false,
					ZIndex = 10,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 3 or 8)}),
					New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4}),
					New("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}),
					New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8)}),
				})
				self:AddThemeObject(Picker, {BackgroundColor3 = "Inline", BackgroundTransparency = "GlassTransparency"})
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
				if Info.Live == true then
					Box:GetPropertyChangedSignal("Text"):Connect(function()
						task.spawn(Callback, Box.Text, false)
					end)
				end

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

			function Group:AddKeyPicker(Info)
				Info = Info or {}
				local Text = Info.Text or "Keybind"
				local Flag = Info.Flag or Text
				local Callback = Info.Callback or function() end
				local Modes = Info.Modes
				if type(Modes) ~= "table" or #Modes == 0 then
					Modes = { "Always", "Toggle", "Hold" }
				end
				local Mode = Info.Mode or "Toggle"
				if not table.find(Modes, Mode) then
					Mode = Modes[1]
				end
				local Default = Info.Default
				local NoUI = Info.NoUI == true
				local SyncToggleState = Info.SyncToggleState ~= false and Info.SyncWithToggle ~= nil
				local ParentToggle = Info.SyncWithToggle

				local Value = "None"
				if typeof(Default) == "EnumItem" and Default.Name ~= "Unknown" then
					Value = Default.Name
				elseif type(Default) == "string" and Default ~= "" then
					Value = Default
				end

				local Keybind = {
					Type = "KeyPicker",
					Text = Text,
					Value = Value,
					Mode = Mode,
					Modes = Modes,
					Toggled = false,
					NoUI = NoUI,
					MenuVisible = true,
					Holding = false,
					ChangedCallback = Info.Changed,
					OnClick = Info.OnClick,
				}
				local Connections = {}

				local function SafeCall(Func, ...)
					if type(Func) ~= "function" then
						return
					end
					local Args = {...}
					task.spawn(function()
						pcall(function()
							Func(unpack(Args))
						end)
					end)
				end

				local Holder = CreateRow(M.RowHeight)
				local RowLabel = CreateLabel(Holder, Text, IsMobile and -150 or -140)

				local ModeButtonWidth = IsMobile and 56 or 50
				local PickerButton = New("TextButton", {
					Parent = Holder,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -(ModeButtonWidth + 10), 0.5, 0),
					Size = UDim2.fromOffset(IsMobile and 76 or 70, M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0.35,
					BorderSizePixel = 0,
					Font = M.Font,
					TextSize = IsObsidian and 13 or M.SmallFont + 1,
					Text = Value,
					TextColor3 = Theme.Text,
					AutoButtonColor = false,
					ZIndex = 6,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 5)}),
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.5}),
				})
				self:AddThemeObject(PickerButton, {BackgroundColor3 = "Inline", TextColor3 = "Text"})
				self:AddThemeObject(PickerButton:FindFirstChildWhichIsA("UIStroke"), {Color = "ElementStroke"})

				local ModeButton = New("TextButton", {
					Parent = Holder,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(ModeButtonWidth, M.RowHeight - 8),
					BackgroundColor3 = Theme.Inline,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					Font = M.Font,
					TextSize = IsObsidian and 12 or M.SmallFont,
					Text = Mode,
					TextColor3 = Theme.TextDark,
					AutoButtonColor = false,
					ZIndex = 6,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, 5)}),
					New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.6}),
				})
				self:AddThemeObject(ModeButton, {BackgroundColor3 = "Inline", TextColor3 = "TextDark"})
				self:AddThemeObject(ModeButton:FindFirstChildWhichIsA("UIStroke"), {Color = "ElementStroke"})

				local BindObj = {
					Type = "KeyPicker",
					Text = Text,
					Mode = Mode,
					Modes = Modes,
					DoClick = function()
						if Keybind.Mode == "Toggle" then
							Keybind.Toggled = not Keybind.Toggled
						elseif Keybind.Mode == "Press" then
							Keybind.Toggled = true
						end
						SafeCall(Callback, Keybind.Toggled)
						SafeCall(Keybind.OnClick, Keybind.Toggled)
						if SyncToggleState and ParentToggle and ParentToggle.SetValue then
							ParentToggle:SetValue(Keybind.Toggled)
						end
						if Keybind.Mode == "Press" then
							Keybind.Toggled = false
						end
						Keybind:Update()
					end,
					SetValue = function(self, NewValue)
						if typeof(NewValue) == "EnumItem" then
							Keybind.Value = NewValue.Name
						elseif type(NewValue) == "string" and NewValue ~= "" then
							Keybind.Value = NewValue
						end
						PickerButton.Text = Keybind.Value
						Keybind:Update()
						SafeCall(Keybind.ChangedCallback, Keybind.Value)
					end,
					GetState = function(self)
						if Keybind.Mode == "Always" then
							return true
						elseif Keybind.Mode == "Hold" then
							return Keybind.Holding
						end
						return Keybind.Toggled
					end,
					SetText = function(self, NewText)
						Keybind.Text = tostring(NewText or Keybind.Text)
						RowLabel.Text = Keybind.Text
						Keybind:Update()
					end,
					SetMode = function(self, NewMode)
						if not table.find(Modes, NewMode) then
							return
						end
						Keybind.Mode = NewMode
						self.Mode = NewMode
						ModeButton.Text = NewMode
						if NewMode == "Toggle" or NewMode == "Press" then
							Keybind.Toggled = false
						elseif NewMode == "Hold" then
							Keybind.Holding = false
						end
						Keybind:Update()
						SafeCall(Keybind.ChangedCallback, Keybind.Value)
					end,
					Update = function(self)
						if KeybindsToggle and KeybindsToggle.Loaded then
							KeybindsToggle:SetText(("[%s] %s (%s)"):format(Keybind.Value, Keybind.Text, Keybind.Mode))
							KeybindsToggle:Display(Keybind:GetState())
						end
					end,
					Destroy = function(self)
						for _, Conn in ipairs(Connections) do
							pcall(function()
								Conn:Disconnect()
							end)
						end
						Connections = {}
						if KeybindsToggle and KeybindsToggle.Holder and KeybindsToggle.Holder.Parent then
							KeybindsToggle.Holder:Destroy()
						end
						Library._KeybindPickers = Library._KeybindPickers or {}
						local Index = table.find(Library._KeybindPickers, Keybind)
						if Index then
							table.remove(Library._KeybindPickers, Index)
						end
					end,
				}
				Keybind.Connections = Connections

				Keybind.DoClick = BindObj.DoClick
				Keybind.SetValue = BindObj.SetValue
				Keybind.GetState = BindObj.GetState
				Keybind.Update = BindObj.Update
				Keybind.SetText = BindObj.SetText
				Keybind.SetMode = BindObj.SetMode
				Keybind.Destroy = BindObj.Destroy
				Keybind.Bind = BindObj
				BindObj.Keybind = Keybind

				local Picking = false
				local function SetPicking(State)
					Picking = State == true
					Keybind.Picking = Picking
					PickerButton.Text = Picking and "..." or Keybind.Value
					for _, Other in ipairs(Library._KeybindPickers or {}) do
						if Other ~= Keybind then
							Other.Picking = false
						end
					end
				end

				PickerButton.MouseButton1Click:Connect(function()
					if Library.IsLocked then
						return
					end
					if IsMobile and Keybind.Mode == "Toggle" then
						Keybind:DoClick()
						return
					end
					SetPicking(not Keybind.Picking)
				end)

				ModeButton.MouseButton1Click:Connect(function()
					if Library.IsLocked then
						return
					end
					local Total = #Modes
					if Total <= 1 then
						return
					end
					local CurrentIndex = table.find(Modes, Keybind.Mode) or 1
					local NextMode = Modes[(CurrentIndex % Total) + 1]
					Keybind:SetMode(NextMode)
				end)

				Library._KeybindPickers = Library._KeybindPickers or {}
				table.insert(Library._KeybindPickers, Keybind)

				local KeybindsToggle = {}
				do
					local Menu = Library.KeybindMenu
					if not Menu or not Menu.Container or not Menu.Container.Parent then
						Library:CreateKeybindPanel(Library.ScreenGui)
						Menu = Library.KeybindMenu
					end

					if Menu and Menu.Container then
						local Row = New("TextButton", {
							Name = "KeybindsToggle",
							Parent = Menu.Container,
							BackgroundColor3 = Theme.Inline,
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 0, IsMobile and 30 or 26),
							Text = "",
							AutoButtonColor = false,
							ZIndex = 62,
						}, {
							New("UICorner", {CornerRadius = UDim.new(0, 6)}),
							New("UIStroke", {Color = Theme.ElementStroke, Thickness = 1, Transparency = 0.65}),
						})
						Library:AddThemeObject(Row, {BackgroundColor3 = "Inline"})
						Library:AddThemeObject(Row:FindFirstChildWhichIsA("UIStroke"), {Color = "ElementStroke"})

						local RowLayout = New("Frame", {
							Parent = Row,
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							ZIndex = 63,
						}, {
							New("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
							New("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
						})

						local Checkbox = New("Frame", {
							Name = "Checkbox",
							Parent = RowLayout,
							BackgroundColor3 = Theme.Inline,
							BackgroundTransparency = 0.3,
							Size = UDim2.fromOffset(IsMobile and 18 or 15, IsMobile and 18 or 15),
							LayoutOrder = 1,
							ZIndex = 63,
						}, {
							New("UICorner", {CornerRadius = UDim.new(0, 4)}),
							New("UIStroke", {Color = Theme.Outline, Thickness = 1, Transparency = 0.4}),
						})
						Library:AddThemeObject(Checkbox, {BackgroundColor3 = "Inline"})
						Library:AddThemeObject(Checkbox:FindFirstChildWhichIsA("UIStroke"), {Color = "Outline"})

						local CheckIcon = New("ImageLabel", {
							Parent = Checkbox,
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							ImageColor3 = Theme.Accent,
							Image = "rbxassetid://6031090981",
							Visible = false,
							ZIndex = 64,
						})
						Library:AddThemeObject(CheckIcon, {ImageColor3 = "Accent"})

						local RowLabelLabel = New("TextLabel", {
							Parent = RowLayout,
							BackgroundTransparency = 1,
							Size = UDim2.new(1, 0, 1, 0),
							Font = M.Font,
							TextSize = IsObsidian and 13 or M.SmallFont + 1,
							Text = "",
							TextColor3 = Theme.TextDark,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextTruncate = Enum.TextTruncate.AtEnd,
							LayoutOrder = 2,
							ZIndex = 63,
						})
						Library:AddThemeObject(RowLabelLabel, {TextColor3 = "TextDark"})

						function KeybindsToggle:Display(State)
							if Keybind.Mode == "Press" then
								RowLabelLabel.TextTransparency = 0.3
								CheckIcon.Visible = false
								return
							end
							if Keybind.Mode == "Always" then
								CheckIcon.Visible = true
								RowLabelLabel.TextTransparency = 0
								return
							end
							CheckIcon.Visible = State and true or false
							RowLabelLabel.TextColor3 = State and Theme.Accent or Theme.TextDark
							RowLabelLabel.TextTransparency = State and 0 or 0.2
						end

						function KeybindsToggle:SetText(NewText)
							RowLabelLabel.Text = NewText
						end

						function KeybindsToggle:SetVisibility(Visibility)
							Row.Visible = Visibility and true or false
						end

						KeybindsToggle.Holder = Row
						KeybindsToggle.Checkbox = Checkbox
						KeybindsToggle.CheckIcon = CheckIcon
						KeybindsToggle.Loaded = true

						table.insert(Connections, Row.MouseButton1Click:Connect(function()
							if Keybind.Mode == "Press" then
								Keybind.DoClick()
								return
							end
							if Keybind.Mode ~= "Toggle" then
								return
							end
							Keybind.DoClick()
							Keybind:Update()
						end))

						Library._KeybindToggles = Library._KeybindToggles or {}
						table.insert(Library._KeybindToggles, KeybindsToggle)

						if not NoUI then
							KeybindsToggle:SetText(("[%s] %s"):format(Keybind.Value, Keybind.Text))
							KeybindsToggle:Display(Keybind:GetState())
						else
							Row.Visible = false
						end
					end
				end

				self:RegisterFlag(Flag, BindObj)
				return BindObj
			end

			Group.AddKeybind = Group.AddKeyPicker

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

			local function CreateElementHolder(Height)
				return New("Frame", {
					Parent = Container,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, Height),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				})
			end

			local function StyleElementBox(Box, Transparency)
				New("UICorner", {Parent = Box, CornerRadius = UDim.new(0, IsObsidian and 4 or 6)})
				New("UIStroke", {
					Parent = Box,
					Color = Library.Theme.Outline,
					Thickness = 1,
					Transparency = Transparency or 0.4,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			end

			function Group:AddSprite(Info)
				Info = Info or {}
				local Height = tonumber(Info.Height) or 96
				local Holder = CreateElementHolder(Height)
				local Box = New("Frame", {
					Parent = Holder,
					BackgroundColor3 = Library.Theme.Inline,
					BackgroundTransparency = Info.BackgroundTransparency or 0.15,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 4,
				})
				StyleElementBox(Box, 0.3)
				local ImageObject = New("ImageLabel", {
					Parent = Box,
					BackgroundTransparency = 1,
					ImageColor3 = Info.Color or Color3.fromRGB(255, 255, 255),
					ImageTransparency = Info.Transparency or 0,
					ScaleType = Info.ScaleType or Enum.ScaleType.Fit,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 5,
				})
				local Sprite = {
					Image = Info.Image or Info.Url or "",
					Frames = Info.Frames,
					FrameSize = Info.FrameSize,
					FrameCount = Info.FrameCount,
					Columns = Info.Columns,
					Fps = Info.Fps or Info.FPS,
					Loop = Info.Loop,
					Playing = Info.Playing ~= false,
					Height = Height,
					Visible = Info.Visible ~= false,
					Type = "Sprite",
				}
				local function ApplyImage(NewImage)
					ImageObject.Image = ResolveImage(NewImage, {
						FileName = Info.FileName or Info.Name,
						Folder = Info.Folder,
						ForceRedownload = Info.ForceRedownload,
					})
				end
				function Sprite:Play()
					self.Playing = true
					Library:AnimateSprite(ImageObject, {
						Frames = self.Frames,
						FrameSize = self.FrameSize,
						FrameCount = self.FrameCount,
						Columns = self.Columns,
						Fps = self.Fps,
						Loop = self.Loop,
					})
				end
				function Sprite:Stop()
					self.Playing = false
					Library:StopSprite(ImageObject)
				end
				function Sprite:SetImage(NewImage)
					self.Image = NewImage
					ApplyImage(NewImage)
					if self.Playing then
						self:Play()
					end
				end
				function Sprite:SetHeight(NewHeight)
					self.Height = math.max(24, tonumber(NewHeight) or self.Height)
					Holder.Size = UDim2.new(1, 0, 0, self.Height)
				end
				function Sprite:SetVisible(Visible)
					self.Visible = Visible ~= false
					Holder.Visible = self.Visible
				end
				function Sprite:SetColor(Color)
					ImageObject.ImageColor3 = Color
				end
				function Sprite:SetTransparency(Transparency)
					ImageObject.ImageTransparency = math.clamp(tonumber(Transparency) or 0, 0, 1)
				end
				Sprite.Holder = Holder
				Sprite.ImageLabel = ImageObject
				ApplyImage(Sprite.Image)
				if Sprite.Playing then
					Sprite:Play()
				end
				return Sprite
			end

			function Group:AddVideo(Info)
				Info = Info or {}
				local Height = tonumber(Info.Height) or 180
				local Holder = CreateElementHolder(Height)
				local Box = New("Frame", {
					Parent = Holder,
					BackgroundColor3 = Library.Theme.Inline,
					BackgroundTransparency = Info.BackgroundTransparency or 0.15,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 4,
				})
				StyleElementBox(Box, 0.3)
				local Resolved = Info.Video or ""
				if IsHttpUrl(Resolved) then
					Resolved = Library:DownloadVideo(Resolved, {
						FileName = Info.FileName,
						Folder = Info.Folder,
						ForceRedownload = Info.ForceRedownload,
					})
				end
				local VideoFrameObject = New("VideoFrame", {
					Parent = Box,
					BackgroundTransparency = 1,
					Looped = Info.Looped == true,
					Playing = Info.Playing == true,
					Size = UDim2.fromScale(1, 1),
					Video = Resolved,
					Volume = math.clamp(tonumber(Info.Volume) or 0, 0, 10),
					ZIndex = 5,
				})
				local Video = {Video = Resolved, SourceUrl = Info.Video, Height = Height, Visible = true, Type = "Video"}
				function Video:SetVideo(NewVideo)
					if IsHttpUrl(NewVideo) then
						NewVideo = Library:DownloadVideo(NewVideo, {FileName = Info.FileName, Folder = Info.Folder})
					end
					self.Video = NewVideo
					self.SourceUrl = NewVideo
					VideoFrameObject.Video = NewVideo
				end
				function Video:Play()
					VideoFrameObject.Playing = true
				end
				function Video:Pause()
					VideoFrameObject.Playing = false
				end
				function Video:SetVisible(Visible)
					self.Visible = Visible ~= false
					Holder.Visible = self.Visible
				end
				function Video:SetHeight(NewHeight)
					self.Height = math.max(40, tonumber(NewHeight) or self.Height)
					Holder.Size = UDim2.new(1, 0, 0, self.Height)
				end
				Video.Holder = Holder
				Video.VideoFrame = VideoFrameObject
				return Video
			end

			function Group:AddCanvas(Info)
				Info = Info or {}
				local Height = math.max(32, tonumber(Info.Height) or 160)
				local Holder = New("Frame", {
					Parent = Container,
					BackgroundColor3 = ResolveColor(Info.BackgroundColor3 or Info.Color, Library.Theme.Inline),
					BackgroundTransparency = Info.BackgroundTransparency or 0.12,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 0, Height),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, Info.CornerRadius or (IsObsidian and 4 or 8))}),
					New("UIStroke", {
						Color = ResolveColor(Info.StrokeColor, Library.Theme.Outline),
						Thickness = Info.StrokeThickness or 1,
						Transparency = Info.StrokeTransparency or 0.2,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
				})
				if typeof(Info.Gradient) == "table" then
					AddGradientTo(Holder, Info.Gradient)
				end
				local Layer = New("Frame", {
					Parent = Holder,
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 5,
				})
				local Canvas = {Holder = Holder, Layer = Layer, Drawings = {}, Height = Height, Visible = true, Type = "Canvas"}
				local function AddCorner(Drawing, Radius)
					Radius = tonumber(Radius) or 0
					if Radius > 0 then
						New("UICorner", {Parent = Drawing, CornerRadius = UDim.new(0, Radius)})
					end
				end
				local function TrackDrawing(Drawing)
					table.insert(Canvas.Drawings, Drawing)
					return Drawing
				end
				function Canvas:AddFrame(DrawingInfo)
					DrawingInfo = DrawingInfo or {}
					local Drawing = New("Frame", {
						Parent = Layer,
						AnchorPoint = DrawingInfo.AnchorPoint or Vector2.new(0, 0),
						BackgroundColor3 = ResolveColor(DrawingInfo.BackgroundColor3 or DrawingInfo.Color, Library.Theme.Accent),
						BackgroundTransparency = math.clamp(tonumber(DrawingInfo.BackgroundTransparency or DrawingInfo.Transparency) or 0.2, 0, 1),
						BorderSizePixel = 0,
						Position = DrawingInfo.Position or UDim2.fromScale(0, 0),
						Rotation = tonumber(DrawingInfo.Rotation) or 0,
						Size = DrawingInfo.Size or UDim2.fromOffset(20, 20),
						Visible = DrawingInfo.Visible ~= false,
						ZIndex = tonumber(DrawingInfo.ZIndex) or 5,
					})
					AddCorner(Drawing, DrawingInfo.CornerRadius or DrawingInfo.Radius)
					if DrawingInfo.Stroke or DrawingInfo.StrokeColor then
						New("UIStroke", {
							Parent = Drawing,
							Color = ResolveColor(DrawingInfo.StrokeColor, Library.Theme.Outline),
							Thickness = DrawingInfo.StrokeThickness or 1,
							Transparency = DrawingInfo.StrokeTransparency or 0.35,
						})
					end
					if typeof(DrawingInfo.Gradient) == "table" then
						AddGradientTo(Drawing, DrawingInfo.Gradient)
					end
					return TrackDrawing(Drawing)
				end
				function Canvas:AddLine(DrawingInfo)
					DrawingInfo = DrawingInfo or {}
					DrawingInfo.Size = DrawingInfo.Size or UDim2.new(1, 0, 0, DrawingInfo.Thickness or 1)
					DrawingInfo.BackgroundColor3 = DrawingInfo.BackgroundColor3 or DrawingInfo.Color or "OutlineColor"
					DrawingInfo.BackgroundTransparency = DrawingInfo.BackgroundTransparency or DrawingInfo.Transparency or 0
					return Canvas:AddFrame(DrawingInfo)
				end
				function Canvas:AddText(DrawingInfo)
					DrawingInfo = DrawingInfo or {}
					local Drawing = New("TextLabel", {
						Parent = Layer,
						AnchorPoint = DrawingInfo.AnchorPoint or Vector2.new(0, 0),
						BackgroundTransparency = DrawingInfo.BackgroundTransparency or 1,
						Position = DrawingInfo.Position or UDim2.fromScale(0, 0),
						Rotation = tonumber(DrawingInfo.Rotation) or 0,
						Size = DrawingInfo.Size or UDim2.fromOffset(120, 18),
						Text = tostring(DrawingInfo.Text or ""),
						TextColor3 = ResolveColor(DrawingInfo.TextColor3 or DrawingInfo.Color, Library.Theme.Text),
						TextSize = DrawingInfo.TextSize or 14,
						TextTransparency = DrawingInfo.TextTransparency or 0,
						TextTruncate = DrawingInfo.TextTruncate or Enum.TextTruncate.AtEnd,
						TextWrapped = DrawingInfo.TextWrapped == true,
						TextXAlignment = DrawingInfo.TextXAlignment or Enum.TextXAlignment.Left,
						TextYAlignment = DrawingInfo.TextYAlignment or Enum.TextYAlignment.Center,
						Visible = DrawingInfo.Visible ~= false,
						ZIndex = tonumber(DrawingInfo.ZIndex) or 6,
					})
					return TrackDrawing(Drawing)
				end
				function Canvas:AddImage(DrawingInfo)
					DrawingInfo = type(DrawingInfo) == "table" and DrawingInfo or {Image = DrawingInfo}
					local Drawing = New("ImageLabel", {
						Parent = Layer,
						AnchorPoint = DrawingInfo.AnchorPoint or Vector2.new(0, 0),
						BackgroundColor3 = ResolveColor(DrawingInfo.BackgroundColor3, Library.Theme.Background),
						BackgroundTransparency = DrawingInfo.BackgroundTransparency or 1,
						BorderSizePixel = 0,
						Image = ResolveImage(DrawingInfo.Image or DrawingInfo.Texture or DrawingInfo.Url, {
							FileName = DrawingInfo.FileName,
						}),
						ImageColor3 = ResolveColor(DrawingInfo.ImageColor3 or DrawingInfo.Color, Color3.fromRGB(255, 255, 255)),
						ImageRectOffset = DrawingInfo.ImageRectOffset or DrawingInfo.RectOffset or Vector2.new(0, 0),
						ImageRectSize = DrawingInfo.ImageRectSize or DrawingInfo.RectSize or Vector2.new(0, 0),
						ImageTransparency = DrawingInfo.ImageTransparency or DrawingInfo.Transparency or 0,
						Position = DrawingInfo.Position or UDim2.fromScale(0, 0),
						Rotation = tonumber(DrawingInfo.Rotation) or 0,
						ScaleType = DrawingInfo.ScaleType or Enum.ScaleType.Crop,
						Size = DrawingInfo.Size or UDim2.fromOffset(44, 44),
						Visible = DrawingInfo.Visible ~= false,
						ZIndex = tonumber(DrawingInfo.ZIndex) or 5,
					})
					AddCorner(Drawing, DrawingInfo.CornerRadius or DrawingInfo.Radius)
					if typeof(DrawingInfo.Gradient) == "table" then
						AddGradientTo(Drawing, DrawingInfo.Gradient)
					end
					return TrackDrawing(Drawing)
				end
				function Canvas:AddGradient(Target, GradientInfo)
					local Gradient
					if typeof(Target) == "Instance" then
						Gradient = AddGradientTo(Target, GradientInfo or {})
					else
						Gradient = AddGradientTo(Layer, Target or GradientInfo or {})
					end
					if Gradient then
						table.insert(Canvas.Drawings, Gradient)
					end
					return Gradient
				end
				function Canvas:Clear()
					for _, Drawing in ipairs(self.Drawings) do
						if typeof(Drawing) == "Instance" and Drawing.Parent then
							Drawing:Destroy()
						end
					end
					self.Drawings = {}
				end
				function Canvas:SetHeight(NewHeight)
					self.Height = math.max(32, tonumber(NewHeight) or self.Height)
					Holder.Size = UDim2.new(1, 0, 0, self.Height)
				end
				function Canvas:SetVisible(Visible)
					self.Visible = Visible ~= false
					Holder.Visible = self.Visible
				end
				function Canvas:SetBackgroundTransparency(Transparency)
					Holder.BackgroundTransparency = math.clamp(tonumber(Transparency) or Holder.BackgroundTransparency, 0, 1)
				end
				for _, DrawingInfo in ipairs(Info.Drawings or {}) do
					if type(DrawingInfo) ~= "table" then
						continue
					end
					local DrawingType = string.lower(tostring(DrawingInfo.Type or DrawingInfo.Kind or (DrawingInfo.Image and "Image" or "Frame")))
					if DrawingType == "text" or DrawingType == "label" then
						Canvas:AddText(DrawingInfo)
					elseif DrawingType == "image" or DrawingType == "texture" then
						Canvas:AddImage(DrawingInfo)
					elseif DrawingType == "line" then
						Canvas:AddLine(DrawingInfo)
					elseif DrawingType == "gradient" then
						Canvas:AddGradient(DrawingInfo)
					else
						Canvas:AddFrame(DrawingInfo)
					end
				end
				return Canvas
			end

			function Group:AddGraph(Info)
				Info = Info or {}
				local LineThickness = Info.LineThickness or 3
				local PointSize = Info.PointSize or 5
				local GlowThickness = Info.GlowThickness or LineThickness + 5
				local UseGlow = Info.Glow == true
				local UseArea = Info.Area == true
				local UseSmoothing = Info.Smooth == true
				local Canvas = self:AddCanvas({
					Height = Info.Height or 150,
					BackgroundTransparency = Info.BackgroundTransparency or 0.08,
					CornerRadius = Info.CornerRadius,
					StrokeColor = Info.StrokeColor,
					StrokeTransparency = Info.StrokeTransparency,
					Gradient = Info.Gradient,
				})
				local Graph = {Canvas = Canvas, Values = {}, Type = "Graph"}
				if type(Info.Values) == "table" then
					for _, Value in ipairs(Info.Values) do
						table.insert(Graph.Values, Value)
					end
				end
				local function DrawGraph()
					local Values = Graph.Values
					Canvas:Clear()
					Canvas:AddText({
						Text = Info.Title or "Graph",
						Position = UDim2.fromOffset(10, 7),
						Size = UDim2.new(1, -20, 0, 18),
						TextSize = Info.TitleSize or 14,
						TextTransparency = 0.05,
						ZIndex = 8,
					})
					local Size = Canvas.Layer.AbsoluteSize
					if Size.X <= 1 or Size.Y <= 1 then
						return
					end
					local Padding = Info.Padding or 14
					local TopPadding = Padding + 18
					local Width = math.max(1, Size.X - Padding * 2)
					local Height = math.max(1, Size.Y - TopPadding - Padding)
					local GridLines = math.max(2, Info.GridLines or 4)
					local VerticalGridLines = math.max(0, Info.VerticalGridLines or math.min(6, math.max(0, #Values - 1)))
					for Index = 0, GridLines do
						local Alpha = Index / GridLines
						Canvas:AddLine({
							BackgroundColor3 = Info.GridColor or "OutlineColor",
							BackgroundTransparency = Index == GridLines and (Info.BaselineTransparency or 0.34) or (Info.GridTransparency or 0.76),
							Position = UDim2.fromOffset(Padding, TopPadding + Height * Alpha),
							Size = UDim2.fromOffset(Width, 1),
							ZIndex = 6,
						})
					end
					if VerticalGridLines > 0 then
						for Index = 0, VerticalGridLines do
							local Alpha = Index / VerticalGridLines
							Canvas:AddLine({
								BackgroundColor3 = Info.GridColor or "OutlineColor",
								BackgroundTransparency = Info.VerticalGridTransparency or 0.88,
								Position = UDim2.fromOffset(Padding + Width * Alpha, TopPadding),
								Size = UDim2.fromOffset(1, Height),
								ZIndex = 6,
							})
						end
					end
					if #Values == 0 then
						Canvas:AddText({
							Text = Info.EmptyText or "No graph data",
							Position = UDim2.fromOffset(10, TopPadding + 12),
							Size = UDim2.new(1, -20, 0, 20),
							TextTransparency = 0.45,
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = 7,
						})
						return
					end
					local MinValue = tonumber(Info.Min)
					local MaxValue = tonumber(Info.Max)
					for _, Value in ipairs(Values) do
						Value = tonumber(Value) or 0
						MinValue = MinValue and math.min(MinValue, Value) or Value
						MaxValue = MaxValue and math.max(MaxValue, Value) or Value
					end
					if MinValue == MaxValue then
						MinValue = MinValue - 1
						MaxValue = MaxValue + 1
					end
					local PlotValues = {}
					for Index, Value in ipairs(Values) do
						PlotValues[Index] = tonumber(Value) or 0
					end
					if UseSmoothing and #PlotValues >= 3 then
						for Index, Value in ipairs(Values) do
							local Previous = tonumber(Values[Index - 1]) or tonumber(Value) or 0
							local Current = tonumber(Value) or 0
							local Next = tonumber(Values[Index + 1]) or Current
							PlotValues[Index] = (Previous + Current * 2 + Next) / 4
						end
					end
					local Points = {}
					for Index, Value in ipairs(PlotValues) do
						local Normalized = math.clamp(((tonumber(Value) or 0) - MinValue) / (MaxValue - MinValue), 0, 1)
						local X = Padding + ((Index - 1) / math.max(1, #Values - 1)) * Width
						local Y = TopPadding + (1 - Normalized) * Height
						Points[Index] = {X = X, Y = Y}
					end
					if UseArea then
						local BarWidth = math.max(3, Width / math.max(1, #Points) * 0.56)
						for _, Point in ipairs(Points) do
							Canvas:AddFrame({
								AnchorPoint = Vector2.new(0.5, 1),
								BackgroundColor3 = Info.AreaColor or Info.LineColor or "AccentColor",
								BackgroundTransparency = Info.AreaTransparency or 0.88,
								CornerRadius = math.max(2, BarWidth / 2),
								Position = UDim2.fromOffset(Point.X, TopPadding + Height),
								Size = UDim2.fromOffset(BarWidth, math.max(1, TopPadding + Height - Point.Y)),
								ZIndex = 7,
							})
						end
					end
					for Index = 1, #Points - 1 do
						local From = Points[Index]
						local To = Points[Index + 1]
						local DeltaX = To.X - From.X
						local DeltaY = To.Y - From.Y
						local Length = math.sqrt(DeltaX * DeltaX + DeltaY * DeltaY)
						local Angle = math.deg(math.atan2(DeltaY, DeltaX))
						if UseGlow then
							Canvas:AddLine({
								AnchorPoint = Vector2.new(0, 0.5),
								BackgroundColor3 = Info.GlowColor or Info.LineColor or "AccentColor",
								BackgroundTransparency = Info.GlowTransparency or 0.76,
								CornerRadius = GlowThickness,
								Position = UDim2.fromOffset(From.X, From.Y),
								Rotation = Angle,
								Size = UDim2.fromOffset(Length, GlowThickness),
								ZIndex = 7,
							})
						end
						Canvas:AddLine({
							AnchorPoint = Vector2.new(0, 0.5),
							BackgroundColor3 = Info.LineColor or "AccentColor",
							BackgroundTransparency = Info.LineTransparency or 0,
							CornerRadius = LineThickness,
							Position = UDim2.fromOffset(From.X, From.Y),
							Rotation = Angle,
							Size = UDim2.fromOffset(Length, LineThickness),
							ZIndex = 8,
						})
					end
					for _, Point in ipairs(Points) do
						if UseGlow then
							Canvas:AddFrame({
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Info.GlowColor or Info.PointColor or "AccentColor",
								BackgroundTransparency = Info.PointGlowTransparency or 0.72,
								CornerRadius = 18,
								Position = UDim2.fromOffset(Point.X, Point.Y),
								Size = UDim2.fromOffset(PointSize + 9, PointSize + 9),
								ZIndex = 8,
							})
						end
						Canvas:AddFrame({
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Info.PointColor or "AccentColor",
							BackgroundTransparency = Info.PointTransparency or 0,
							CornerRadius = 12,
							Position = UDim2.fromOffset(Point.X, Point.Y),
							Size = UDim2.fromOffset(PointSize, PointSize),
							ZIndex = 9,
						})
					end
				end
				function Graph:SetValues(Values)
					self.Values = {}
					if type(Values) == "table" then
						for _, Value in ipairs(Values) do
							table.insert(self.Values, Value)
						end
					end
					DrawGraph()
				end
				function Graph:SetVisible(Visible)
					Canvas:SetVisible(Visible)
				end
				function Graph:SetHeight(NewHeight)
					Canvas:SetHeight(NewHeight)
					DrawGraph()
				end
				Track(Canvas.Layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(DrawGraph))
				task.defer(DrawGraph)
				return Graph
			end

			function Group:AddPlayerCard(Info)
				Info = Info or {}
				local Canvas = self:AddCanvas({
					Height = Info.Height or 112,
					BackgroundTransparency = Info.BackgroundTransparency or 0.1,
					CornerRadius = Info.CornerRadius,
					StrokeColor = Info.StrokeColor or "AccentColor",
					StrokeTransparency = Info.StrokeTransparency or 0.35,
				})
				local Card = {Canvas = Canvas, Player = Info.Player or LocalPlayer, Type = "PlayerCard"}
				local function ReadField(Player, Key, Default)
					if typeof(Player) == "Instance" then
						return Player[Key] or Default
					elseif type(Player) == "table" then
						return Player[Key] or Player[string.lower(Key)] or Default
					end
					return Default
				end
				local function Thumbnail(Player)
					if typeof(Player) == "Instance" and Player:IsA("Player") then
						local Ok, Result = pcall(function()
							return Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
						end)
						if Ok and Result then
							return Result
						end
						return ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(Player.UserId)
					end
					local UserId = type(Player) == "table" and tonumber(Player.UserId or Player.userId) or nil
					if UserId then
						return ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(UserId)
					end
					return Info.Thumbnail or ""
				end
				local function Refresh()
					local Player = Card.Player
					local Name = tostring(ReadField(Player, "Name", "Player"))
					local DisplayName = tostring(ReadField(Player, "DisplayName", Name))
					local UserId = tonumber(ReadField(Player, "UserId", 0)) or 0
					local AccountAge = tonumber(ReadField(Player, "AccountAge", 0)) or 0
					local Team = ReadField(Player, "Team", nil)
					local TeamName = Team and tostring(Team.Name or Team) or "No team"
					local HealthText = Info.HealthText
					if not HealthText and typeof(Player) == "Instance" and Player.Character then
						local Humanoid = Player.Character:FindFirstChildOfClass("Humanoid")
						if Humanoid then
							HealthText = ("%d/%d HP"):format(Humanoid.Health, Humanoid.MaxHealth)
						end
					end
					Canvas:Clear()
					Canvas:AddFrame({
						BackgroundColor3 = "AccentColor",
						BackgroundTransparency = 0.9,
						Position = UDim2.fromOffset(-24, -34),
						Size = UDim2.fromOffset(130, 130),
						CornerRadius = 90,
						Gradient = {Rotation = 20, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.78), NumberSequenceKeypoint.new(1, 1)})},
					})
					Canvas:AddImage({
						Image = Thumbnail(Player),
						Position = UDim2.fromOffset(12, 16),
						Size = UDim2.fromOffset(64, 64),
						CornerRadius = 12,
						BackgroundTransparency = 0,
						ImageTransparency = 0,
						ZIndex = 7,
					})
					Canvas:AddText({
						Text = DisplayName,
						Position = UDim2.fromOffset(88, 14),
						Size = UDim2.new(1, -100, 0, 20),
						TextSize = 16,
						ZIndex = 8,
					})
					Canvas:AddText({
						Text = "@" .. Name .. "  |  " .. tostring(UserId),
						Position = UDim2.fromOffset(88, 36),
						Size = UDim2.new(1, -100, 0, 16),
						TextSize = 13,
						TextTransparency = 0.38,
						ZIndex = 8,
					})
					Canvas:AddText({
						Text = ("%s   %d days%s"):format(TeamName, AccountAge, HealthText and ("   " .. HealthText) or ""),
						Position = UDim2.fromOffset(88, 58),
						Size = UDim2.new(1, -100, 0, 18),
						TextSize = 13,
						TextTransparency = 0.2,
						ZIndex = 8,
					})
					Canvas:AddLine({
						BackgroundColor3 = "AccentColor",
						BackgroundTransparency = 0.35,
						Position = UDim2.new(0, 88, 1, -24),
						Size = UDim2.new(1, -108, 0, 1),
						ZIndex = 8,
					})
					Canvas:AddText({
						Text = tostring(Info.Footer or "Player detail card"),
						Position = UDim2.new(0, 88, 1, -22),
						Size = UDim2.new(1, -100, 0, 16),
						TextSize = 12,
						TextTransparency = 0.5,
						ZIndex = 8,
					})
				end
				function Card:SetPlayer(Player)
					self.Player = Player
					Refresh()
				end
				function Card:Refresh()
					Refresh()
				end
				function Card:SetVisible(Visible)
					Canvas:SetVisible(Visible)
				end
				task.defer(Refresh)
				return Card
			end

			function Group:AddTopUserBox(Info)
				Info = Info or {}
				local Users = Info.Users
				if type(Users) ~= "table" then
					Users = {}
					local Ok, Result = pcall(function()
						return Players:GetPlayers()
					end)
					if Ok and type(Result) == "table" then
						Users = Result
					else
						Users = {LocalPlayer}
					end
				end
				local RowHeight = Info.RowHeight or 34
				local MaxUsers = Info.MaxUsers or math.min(5, #Users)
				local Canvas = self:AddCanvas({
					Height = Info.Height or (44 + RowHeight * math.max(1, MaxUsers)),
					BackgroundTransparency = Info.BackgroundTransparency or 0.1,
					CornerRadius = Info.CornerRadius,
					StrokeColor = Info.StrokeColor or "AccentColor",
					StrokeTransparency = Info.StrokeTransparency or 0.4,
				})
				local Box = {Canvas = Canvas, Users = Users, Type = "TopUserBox"}
				local function ReadUser(User, Key, Default)
					if typeof(User) == "Instance" then
						return User[Key] or Default
					elseif type(User) == "table" then
						return User[Key] or User[string.lower(Key)] or Default
					end
					return Default
				end
				local function UserThumbnail(User)
					local Thumbnail = ReadUser(User, "Thumbnail", nil)
					if Thumbnail then
						return Thumbnail
					end
					local UserId = tonumber(ReadUser(User, "UserId", 0)) or 0
					if UserId > 0 then
						return ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(UserId)
					end
					return ""
				end
				local function Refresh()
					local Sorted = {}
					for _, User in ipairs(Box.Users) do
						table.insert(Sorted, User)
					end
					table.sort(Sorted, function(A, B)
						return (tonumber(ReadUser(A, "Score", 0)) or 0) > (tonumber(ReadUser(B, "Score", 0)) or 0)
					end)
					Canvas:Clear()
					Canvas:AddText({
						Text = Info.Title or "Top Users",
						Position = UDim2.fromOffset(10, 8),
						Size = UDim2.new(1, -20, 0, 18),
						TextSize = 15,
						ZIndex = 8,
					})
					Canvas:AddText({
						Text = Info.Subtitle or "Ranked preview list",
						Position = UDim2.fromOffset(10, 26),
						Size = UDim2.new(1, -20, 0, 15),
						TextSize = 12,
						TextTransparency = 0.5,
						ZIndex = 8,
					})
					for Index = 1, math.min(MaxUsers, #Sorted) do
						local User = Sorted[Index]
						local Y = 44 + (Index - 1) * RowHeight
						local Name = tostring(ReadUser(User, "DisplayName", ReadUser(User, "Name", "Player")))
						local Score = tonumber(ReadUser(User, "Score", Info.ScoreFallback or 0)) or 0
						Canvas:AddFrame({
							BackgroundColor3 = Index == 1 and "AccentColor" or "MainColor",
							BackgroundTransparency = Index == 1 and 0.82 or 0.28,
							Position = UDim2.fromOffset(8, Y),
							Size = UDim2.new(1, -16, 0, RowHeight - 5),
							CornerRadius = 8,
							ZIndex = 6,
						})
						Canvas:AddText({
							Text = tostring(Index),
							Position = UDim2.fromOffset(14, Y),
							Size = UDim2.fromOffset(20, RowHeight - 5),
							TextSize = 13,
							TextTransparency = 0.25,
							TextXAlignment = Enum.TextXAlignment.Center,
							ZIndex = 8,
						})
						Canvas:AddImage({
							Image = UserThumbnail(User),
							Position = UDim2.fromOffset(38, Y + 4),
							Size = UDim2.fromOffset(RowHeight - 13, RowHeight - 13),
							CornerRadius = 6,
							ZIndex = 7,
						})
						Canvas:AddText({
							Text = Name,
							Position = UDim2.fromOffset(38 + RowHeight - 7, Y),
							Size = UDim2.new(1, -145, 0, RowHeight - 5),
							TextSize = 13,
							TextTransparency = 0.08,
							ZIndex = 8,
						})
						Canvas:AddText({
							Text = tostring(Score),
							Position = UDim2.new(1, -76, 0, Y),
							Size = UDim2.fromOffset(64, RowHeight - 5),
							TextSize = 13,
							TextColor3 = Index == 1 and "AccentColor" or "FontColor",
							TextXAlignment = Enum.TextXAlignment.Right,
							ZIndex = 8,
						})
					end
				end
				function Box:SetUsers(NewUsers)
					self.Users = type(NewUsers) == "table" and NewUsers or {}
					Refresh()
				end
				function Box:Refresh()
					Refresh()
				end
				function Box:SetVisible(Visible)
					Canvas:SetVisible(Visible)
				end
				task.defer(Refresh)
				return Box
			end

			function Group:AddGlassPanel(Info)
				Info = Info or {}
				local Height = tonumber(Info.Height) or 112
				local Panel = New("Frame", {
					Parent = Container,
					BackgroundColor3 = Library.Theme.Inline,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Size = UDim2.new(1, 0, 0, Height),
					LayoutOrder = NextOrder(),
					ZIndex = 4,
				}, {
					New("UICorner", {CornerRadius = UDim.new(0, IsObsidian and 4 or 10)}),
					New("UIStroke", {
						Color = ResolveColor(Info.StrokeColor, Library.Theme.Outline),
						Thickness = 1,
						Transparency = 0.35,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
				})
				AddGradientTo(Panel, {
					Rotation = 25,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0.55),
						NumberSequenceKeypoint.new(1, 0.92),
					}),
				})
				CreateIcon(Panel, Info.Icon or "sparkles", 24, Library.Theme.Accent, 6)
				local TitleLabel = New("TextLabel", {
					Parent = Panel,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(46, 12),
					Size = UDim2.new(1, -100, 0, 22),
					Font = M.FontBold,
					TextSize = 16,
					Text = tostring(Info.Title or "Panel"),
					TextColor3 = Library.Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 6,
				})
				local DescLabel = New("TextLabel", {
					Parent = Panel,
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(46, 36),
					Size = UDim2.new(1, -56, 0, Height - 44),
					Font = M.Font,
					TextSize = 12,
					Text = tostring(Info.Description or ""),
					TextColor3 = Library.Theme.TextDark,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ZIndex = 6,
				})
				local Badge = New("TextLabel", {
					Parent = Panel,
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = Library.Theme.Accent,
					BackgroundTransparency = 0.82,
					Position = UDim2.new(1, -10, 0, 10),
					Size = UDim2.fromOffset(52, 18),
					Font = M.FontBold,
					TextSize = 10,
					Text = tostring(Info.Badge or ""),
					TextColor3 = Library.Theme.Accent,
					Visible = Info.Badge ~= nil,
					ZIndex = 7,
				}, {New("UICorner", {CornerRadius = UDim.new(1, 0)})})
				local PanelObject = {Frame = Panel, Type = "GlassPanel"}
				function PanelObject:SetDescription(Text)
					DescLabel.Text = tostring(Text or "")
				end
				function PanelObject:SetTitle(Text)
					TitleLabel.Text = tostring(Text or "")
				end
				function PanelObject:SetBadge(Text)
					Badge.Text = tostring(Text or "")
					Badge.Visible = Text ~= nil and Text ~= ""
				end
				return PanelObject
			end

			function Group:AddImage(Info)
				Info = Info or {}
				local Height = tonumber(Info.Size and Info.Size.Y.Offset) or tonumber(Info.Height) or 110
				local Holder = CreateElementHolder(Height)
				local ImageObject = New("ImageLabel", {
					Parent = Holder,
					BackgroundTransparency = 1,
					Image = ResolveImage(Info.Image or Info.Url, {FileName = Info.FileName}),
					ScaleType = Info.ScaleType or Enum.ScaleType.Crop,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 5,
				}, {New("UICorner", {CornerRadius = UDim.new(0, Info.CornerRadius or 6)})})
				local Image = {Holder = Holder, ImageLabel = ImageObject, Type = "Image"}
				function Image:SetImage(NewImage)
					ImageObject.Image = ResolveImage(NewImage, {FileName = Info.FileName})
				end
				function Image:SetVisible(Visible)
					Holder.Visible = Visible ~= false
				end
				return Image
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

		function Tab:AddCard(Info)
			Info = Info or {}
			local Height = tonumber(Info.Height) or (IsObsidian and 132 or 120)
			local BarHeight = math.clamp(tonumber(Info.BarHeight) or 56, 28, Height)
			local CardParent = Tab.Page
			if IsObsidian then
				CardParent = Info.Side == 2 and Tab.Right or Tab.Left
			end

			local CardHolder = New("TextButton", {
				Parent = CardParent,
				BackgroundColor3 = ResolveColor(Info.PreviewColor or Info.Color, Theme.Inline),
				BackgroundTransparency = Info.BackgroundTransparency or 0.1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				LayoutOrder = tonumber(Info.LayoutOrder) or 0,
				Size = UDim2.new(1, 0, 0, Height),
				Text = "",
				AutoButtonColor = false,
				ZIndex = 3,
			}, {
				New("UICorner", {CornerRadius = UDim.new(0, math.max(4, M.Corner))}),
				New("UIStroke", {
					Color = ResolveColor(Info.StrokeColor, Theme.Outline),
					Thickness = Info.StrokeThickness or 1,
					Transparency = Info.StrokeTransparency or 0.2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
			})

			if typeof(Info.Gradient) == "table" then
				AddGradientTo(CardHolder, Info.Gradient)
			elseif typeof(Info.GradientColorSequence) == "ColorSequence" then
				AddGradientTo(CardHolder, {
					Color = Info.GradientColorSequence,
					Rotation = Info.GradientRotation,
					Transparency = Info.GradientTransparency,
				})
			end

			local HasThumbnail = Info.Thumbnail ~= nil and tostring(Info.Thumbnail) ~= ""
			if HasThumbnail then
				New("ImageLabel", {
					Parent = CardHolder,
					BackgroundTransparency = 1,
					Image = ResolveImage(Info.Thumbnail, {FileName = Info.FileName}),
					ImageTransparency = Info.ThumbnailTransparency or 0.15,
					ScaleType = Info.ThumbnailScaleType or Enum.ScaleType.Crop,
					Size = UDim2.new(1, 0, 0, math.max(0, Height - BarHeight + 8)),
					ZIndex = 3,
				})
			end

			local Bar = New("Frame", {
				Parent = CardHolder,
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = ResolveColor(Info.BottomBarColor, Theme.Background),
				BackgroundTransparency = Info.BottomBarTransparency or 0.25,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, BarHeight),
				ZIndex = 4,
			})

			local IconImage = CreateIcon(Bar, Info.Icon or "layout-grid", 18, Theme.Accent, 5)
			local TextOffset = IconImage and 34 or 10

			local TitleLabel = New("TextLabel", {
				Parent = Bar,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(TextOffset, 7),
				Size = UDim2.new(1, -TextOffset - 8, 0, 18),
				Font = M.FontBold,
				TextSize = 14,
				Text = tostring(Info.Title or "Card"),
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 5,
			})

			New("TextLabel", {
				Parent = Bar,
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(TextOffset, 23),
				Size = UDim2.new(1, -TextOffset - 8, 0, math.max(16, BarHeight - 28)),
				Font = M.Font,
				TextSize = 12,
				Text = tostring(Info.Desc or Info.Description or ""),
				TextColor3 = Theme.TextDark,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 5,
			})

			local HoverHeight = Info.HoverHeight or Height
			local function SetHover(Hovering)
				Tween(CardHolder, 0.16, {
					BackgroundTransparency = Hovering and math.max(0, (Info.BackgroundTransparency or 0.1) - 0.08) or (Info.BackgroundTransparency or 0.1),
					Size = UDim2.new(1, 0, 0, Hovering and HoverHeight or Height),
				})
				Tween(Bar, 0.16, {
					BackgroundTransparency = Hovering and math.max(0, (Info.BottomBarTransparency or 0.25) - 0.08) or (Info.BottomBarTransparency or 0.25),
				})
				Tween(TitleLabel, 0.16, {TextColor3 = Hovering and Library.Theme.Accent or Library.Theme.Text})
			end

			CardHolder.MouseEnter:Connect(function()
				SetHover(true)
			end)
			CardHolder.MouseLeave:Connect(function()
				SetHover(false)
			end)

			local Card = {Holder = CardHolder, TargetTab = Info.TargetTab}

			function Card:SetTargetTab(NewTarget)
				self.TargetTab = NewTarget
			end

			CardHolder.MouseButton1Click:Connect(function()
				local Target = Card.TargetTab
				if type(Target) == "string" then
					for _, Other in ipairs(Window.Tabs) do
						if Other.Name == Target then
							Target = Other
							break
						end
					end
				end
				if Target and type(Target) == "table" and Target.Show then
					Target:Show()
				elseif type(Info.Callback) == "function" then
					Info.Callback(Card)
				end
			end)

			table.insert(Tab.Cards, Card)
			return Card
		end

		if not ActiveTab and not Hidden then
			Activate()
		end

		function Tab:Show()
			Activate()
		end

		table.insert(OpenTabs, Tab)
		return Tab
	end

	function Window:AddTab(Name, Icon)
		return Window:CreateTab(Name, Icon)
	end
	function Window:AddHiddenTab(Info, Icon, Description)
		if type(Info) == "table" then
			return Window:CreateTab(Info.Name or "Hidden Tab", Info.Icon, {
				Hidden = true,
				Description = Info.Description,
			})
		end
		return Window:CreateTab(tostring(Info or "Hidden Tab"), Icon, {
			Hidden = true,
			Description = Description,
		})
	end

	self._Window = Window
	Library._Window = Window

	Track(UserInputService.InputBegan:Connect(function(Input, GameProcessed)
		if Library._Window ~= Window or Window._Destroyed then
			return
		end
		local Pickers = Library._KeybindPickers
		local PickingPicker = nil
		if Pickers then
			for _, Picker in ipairs(Pickers) do
				if Picker.Picking then
					PickingPicker = Picker
					break
				end
			end
		end

		if PickingPicker and Input.UserInputType == Enum.UserInputType.Keyboard then
			if Input.KeyCode ~= Enum.KeyCode.Unknown then
				PickingPicker.Picking = false
				if Input.KeyCode == Enum.KeyCode.Backspace or Input.KeyCode == Enum.KeyCode.Escape then
					PickingPicker.Value = "None"
				else
					PickingPicker.Value = Input.KeyCode.Name
				end
				SafeCallChanged(PickingPicker)
				RefreshKeybindPicker(PickingPicker)
			end
			return
		end

		if Input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if Input.KeyCode == Enum.KeyCode.Unknown then
			return
		end
		if GameProcessed and not UserInputService:GetFocusedTextBox() then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end

		if Input.KeyCode == Library.ToggleKeybind then
			Library:Toggle()
			return
		end

		if Pickers then
			for _, Picker in ipairs(Pickers) do
				if Picker.Value == Input.KeyCode.Name and not Picker.Picking then
					if Picker.Mode == "Toggle" then
						Picker.Toggled = not Picker.Toggled
						FireKeybind(Picker)
					elseif Picker.Mode == "Press" then
						Picker.Toggled = true
						FireKeybind(Picker)
						Picker.Toggled = false
					elseif Picker.Mode == "Hold" then
						Picker.Holding = true
						FireKeybind(Picker)
					elseif Picker.Mode == "Always" then
						FireKeybind(Picker)
					end
				end
			end
		end
	end))

	Track(UserInputService.InputEnded:Connect(function(Input)
		if Input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		local Pickers = Library._KeybindPickers
		if not Pickers then
			return
		end
		for _, Picker in ipairs(Pickers) do
			if Picker.Mode == "Hold" and Picker.Value == Input.KeyCode.Name then
				Picker.Holding = false
				FireKeybind(Picker)
			end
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
		Tween(Main, 0.3, {BackgroundTransparency = Library.Theme.GlassTransparency})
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
