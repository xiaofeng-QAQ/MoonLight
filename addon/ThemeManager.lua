local ThemeManager = {}
ThemeManager.Library = nil
ThemeManager.CurrentTheme = "MoonLight"
ThemeManager.ThemeFile = "MoonLight/theme.txt"

ThemeManager.BuiltInThemes = {
	Dark = {
		Background = Color3.fromRGB(12, 12, 14),
		PageBackground = Color3.fromRGB(10, 10, 12),
		Outline = Color3.fromRGB(25, 25, 28),
		Inline = Color3.fromRGB(16, 16, 18),
		ElementBackground = Color3.fromRGB(20, 20, 22),
		ElementStroke = Color3.fromRGB(30, 30, 33),
		Text = Color3.fromRGB(235, 235, 235),
		TextDark = Color3.fromRGB(140, 140, 145),
		Accent = Color3.fromRGB(0, 116, 224),
		AccentDark = Color3.fromRGB(0, 195, 255),
		BackgroundImage = "",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0,
		PanelTransparency = 0,
		ControlTransparency = 0,
		HoverTransparency = 0,
		TabActiveTransparency = 0,
		StrokeTransparency = 0,
		MainGradientSequence = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 1), NumberSequenceKeypoint.new(0.45, 1), NumberSequenceKeypoint.new(0.72, 1), NumberSequenceKeypoint.new(1, 1)}),
	},
	Light = {
		Background = Color3.fromRGB(255, 255, 255),
		PageBackground = Color3.fromRGB(245, 245, 250),
		Outline = Color3.fromRGB(225, 225, 235),
		Inline = Color3.fromRGB(250, 250, 253),
		ElementBackground = Color3.fromRGB(255, 255, 255),
		ElementStroke = Color3.fromRGB(228, 228, 238),
		Text = Color3.fromRGB(24, 24, 32),
		TextDark = Color3.fromRGB(120, 124, 140),
		Accent = Color3.fromRGB(124, 92, 255),
		AccentDark = Color3.fromRGB(99, 70, 230),
		BackgroundImage = "",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0.4,
		PanelTransparency = 0.4,
		ControlTransparency = 0.35,
		HoverTransparency = 0.3,
		TabActiveTransparency = 0.88,
		StrokeTransparency = 0.45,
		MainGradientSequence = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.92), NumberSequenceKeypoint.new(0.2, 0.95), NumberSequenceKeypoint.new(0.45, 0.97), NumberSequenceKeypoint.new(0.72, 0.95), NumberSequenceKeypoint.new(1, 0.93)}),
	},
	MoonLight = {
		Background = Color3.fromRGB(255, 255, 255),
		PageBackground = Color3.fromRGB(248, 248, 252),
		Outline = Color3.fromRGB(228, 228, 235),
		Inline = Color3.fromRGB(244, 244, 248),
		ElementBackground = Color3.fromRGB(255, 255, 255),
		ElementStroke = Color3.fromRGB(232, 232, 240),
		Text = Color3.fromRGB(24, 24, 32),
		TextDark = Color3.fromRGB(130, 130, 145),
		Accent = Color3.fromRGB(124, 92, 255),
		AccentDark = Color3.fromRGB(99, 70, 230),
		BackgroundImage = "",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0,
		PanelTransparency = 0,
		ControlTransparency = 0,
		HoverTransparency = 0,
		TabActiveTransparency = 0,
		StrokeTransparency = 0,
		MainGradientSequence = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 1), NumberSequenceKeypoint.new(0.45, 1), NumberSequenceKeypoint.new(0.72, 1), NumberSequenceKeypoint.new(1, 1)}),
	},
}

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
	Group:AddLabel("Dark is fully opaque near-black. Light is a glass theme with transparency.")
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
