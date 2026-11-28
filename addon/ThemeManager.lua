local ThemeManager = {}
ThemeManager.Library = nil
ThemeManager.CurrentTheme = "MoonLight"
ThemeManager.ThemeFile = "MoonLight/theme.txt"

local Base = {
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
	GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
	GradientRotation = 90,
}

local function Merge(Overrides)
	local Result = {}
	for Key, Value in pairs(Base) do
		Result[Key] = Value
	end
	for Key, Value in pairs(Overrides) do
		Result[Key] = Value
	end
	return Result
end

ThemeManager.BuiltInThemes = {
	MoonLight = Base,
	Midnight = Merge({
		Background = Color3.fromRGB(8, 10, 20),
		PageBackground = Color3.fromRGB(5, 6, 14),
		Outline = Color3.fromRGB(45, 55, 90),
		Inline = Color3.fromRGB(20, 24, 40),
		ElementBackground = Color3.fromRGB(14, 17, 30),
		ElementStroke = Color3.fromRGB(45, 50, 80),
		Accent = Color3.fromRGB(96, 120, 255),
		AccentDark = Color3.fromRGB(70, 90, 220),
		BackgroundImage = "",
	}),
	Emerald = Merge({
		Outline = Color3.fromRGB(45, 90, 75),
		Inline = Color3.fromRGB(22, 42, 36),
		ElementBackground = Color3.fromRGB(16, 32, 27),
		ElementStroke = Color3.fromRGB(50, 95, 80),
		Accent = Color3.fromRGB(52, 211, 153),
		AccentDark = Color3.fromRGB(30, 160, 115),
		BackgroundImage = "",
	}),
	Rose = Merge({
		Outline = Color3.fromRGB(95, 50, 75),
		Inline = Color3.fromRGB(45, 24, 37),
		ElementBackground = Color3.fromRGB(34, 18, 29),
		ElementStroke = Color3.fromRGB(95, 55, 80),
		Accent = Color3.fromRGB(244, 114, 182),
		AccentDark = Color3.fromRGB(210, 75, 145),
		BackgroundImage = "",
	}),
	Sunset = Merge({
		Background = Color3.fromRGB(18, 12, 12),
		PageBackground = Color3.fromRGB(14, 9, 9),
		Outline = Color3.fromRGB(95, 65, 50),
		Inline = Color3.fromRGB(45, 32, 24),
		ElementBackground = Color3.fromRGB(34, 24, 18),
		ElementStroke = Color3.fromRGB(100, 70, 55),
		Accent = Color3.fromRGB(251, 146, 60),
		AccentDark = Color3.fromRGB(220, 110, 35),
		BackgroundImage = "",
	}),
}

local GradientPresets = {
	{Name = "Aurora", A = Color3.fromRGB(0, 255, 200), B = Color3.fromRGB(120, 80, 255), Rotation = 25},
	{Name = "NeonPulse", A = Color3.fromRGB(255, 0, 180), B = Color3.fromRGB(0, 220, 255), Rotation = 45},
	{Name = "Cyber", A = Color3.fromRGB(0, 255, 255), B = Color3.fromRGB(255, 0, 120), Rotation = 70},
	{Name = "Ocean", A = Color3.fromRGB(0, 160, 255), B = Color3.fromRGB(0, 255, 200), Rotation = 15},
	{Name = "Candy", A = Color3.fromRGB(255, 120, 200), B = Color3.fromRGB(120, 180, 255), Rotation = 30},
	{Name = "Amethyst", A = Color3.fromRGB(160, 90, 255), B = Color3.fromRGB(255, 90, 220), Rotation = 60},
	{Name = "Inferno", A = Color3.fromRGB(255, 80, 40), B = Color3.fromRGB(255, 180, 0), Rotation = 20},
	{Name = "Glacier", A = Color3.fromRGB(140, 220, 255), B = Color3.fromRGB(80, 120, 255), Rotation = 50},
	{Name = "Matrix", A = Color3.fromRGB(0, 255, 90), B = Color3.fromRGB(0, 120, 60), Rotation = 90},
	{Name = "Sakura", A = Color3.fromRGB(255, 160, 200), B = Color3.fromRGB(255, 220, 240), Rotation = 35},
	{Name = "Galaxy", A = Color3.fromRGB(80, 60, 255), B = Color3.fromRGB(255, 80, 200), Rotation = 65},
	{Name = "Lava", A = Color3.fromRGB(255, 60, 0), B = Color3.fromRGB(120, 20, 0), Rotation = 10},
	{Name = "Mint", A = Color3.fromRGB(120, 255, 200), B = Color3.fromRGB(60, 200, 160), Rotation = 40},
	{Name = "Royal", A = Color3.fromRGB(90, 120, 255), B = Color3.fromRGB(180, 90, 255), Rotation = 55},
	{Name = "Twilight", A = Color3.fromRGB(255, 120, 80), B = Color3.fromRGB(80, 80, 200), Rotation = 25},
	{Name = "Plasma", A = Color3.fromRGB(255, 0, 120), B = Color3.fromRGB(80, 0, 255), Rotation = 75},
	{Name = "Horizon", A = Color3.fromRGB(255, 200, 80), B = Color3.fromRGB(255, 80, 120), Rotation = 5},
}

local function TintBase(Color, Accent, Amount)
	return Color3.new(
		math.clamp(Color.R * (1 - Amount) + Accent.R * Amount, 0, 1),
		math.clamp(Color.G * (1 - Amount) + Accent.G * Amount, 0, 1),
		math.clamp(Color.B * (1 - Amount) + Accent.B * Amount, 0, 1)
	)
end

for _, Preset in ipairs(GradientPresets) do
	ThemeManager.BuiltInThemes[Preset.Name] = Merge({
		Background = TintBase(Base.Background, Preset.A, 0.12),
		PageBackground = TintBase(Base.PageBackground, Preset.A, 0.08),
		Outline = TintBase(Base.Outline, Preset.A, 0.25),
		Inline = TintBase(Base.Inline, Preset.A, 0.16),
		ElementBackground = TintBase(Base.ElementBackground, Preset.A, 0.12),
		ElementStroke = TintBase(Base.ElementStroke, Preset.A, 0.25),
		Accent = Preset.A,
		AccentDark = Preset.B,
		GradientColorSequence = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Preset.A),
			ColorSequenceKeypoint.new(1, Preset.B),
		}),
		GradientRotation = Preset.Rotation,
	})
end

function ThemeManager:SetLibrary(Library)
	self.Library = Library
	local Saved = self:Load()
	if Saved and self.BuiltInThemes[Saved] then
		self:ApplyTheme(Saved)
	else
		self:ApplyTheme(self.CurrentTheme)
	end
end

function ThemeManager:RegisterTheme(Name, Theme)
	self.BuiltInThemes[Name] = Theme
end

function ThemeManager:GetThemeList()
	local List = {}
	for Name in pairs(self.BuiltInThemes) do
		table.insert(List, Name)
	end
	table.sort(List)
	return List
end

function ThemeManager:ApplyTheme(Name)
	local Theme = self.BuiltInThemes[Name]
	if not Theme or not self.Library then return end
	for Key, Value in pairs(Theme) do
		self.Library.Theme[Key] = Value
	end
	self.CurrentTheme = Name
	self.Library:UpdateTheme()
	if self._RefreshThemePicker then
		pcall(self._RefreshThemePicker)
	end
	if self.Library.Signals and self.Library.Signals.ThemeChanged then
		self.Library.Signals.ThemeChanged:Fire(Name)
	end
	if self.ThemeDropdown then
		pcall(function() self.ThemeDropdown:SetValue(Name, true) end)
	end
	self:Save()
end

function ThemeManager:Save()
	pcall(function()
		if not isfolder("MoonLight") then
			makefolder("MoonLight")
		end
		writefile(self.ThemeFile, self.CurrentTheme)
	end)
end

function ThemeManager:Load()
	local Success, Result = pcall(function()
		if isfile(self.ThemeFile) then
			return readfile(self.ThemeFile)
		end
		return nil
	end)
	if Success and type(Result) == "string" and Result ~= "" then
		return Result
	end
	return nil
end

function ThemeManager:BuildThemeSection(Tab, Options)
	if not self.Library then return end
	Options = Options or {}
	local Group = Tab:CreateGroup(Options.Title or "Theme", {Side = Options.Side or 2})
	Group:AddLabel("Pick a theme from the dropdown. Gradient presets apply instantly.")
	self.ThemeDropdown = Group:AddDropdown({
		Text = "Theme",
		Values = self:GetThemeList(),
		Default = self.CurrentTheme,
		Flag = "MoonLight_Theme",
		Callback = function(Value)
			self:ApplyTheme(Value)
		end,
	})
	Group:AddButton({
		Text = "Refresh Themes",
		Callback = function()
			if self.ThemeDropdown then
				self.ThemeDropdown:Refresh(self:GetThemeList())
			end
		end,
	})
	Group:AddButton({
		Text = "Reset To Default",
		Callback = function()
			self:ApplyTheme("MoonLight")
			if self.ThemeDropdown then
				self.ThemeDropdown:SetValue("MoonLight", true)
			end
		end,
	})
	Group:AddTextbox({
		Text = "Background Image",
		Placeholder = "rbxassetid://",
		Flag = "MoonLight_BackgroundImage",
		Callback = function(Text)
			self.Library.Theme.BackgroundImage = Text or ""
			self.Library:UpdateTheme()
		end,
	})
	return Group
end

return ThemeManager
