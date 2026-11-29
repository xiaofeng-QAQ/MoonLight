local ThemeManager = {}
ThemeManager.Library = nil
ThemeManager.CurrentTheme = "MoonLight"
ThemeManager.ThemeFile = "MoonLight/theme.txt"

ThemeManager.BuiltInThemes = {
	MoonLight = {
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
		BackgroundImage = "https://raw.githubusercontent.com/xiaofeng-QAQ/MoonLight/main/asset/furina-bg.jpg",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0.55,
	},
	Dark = {
		Background = Color3.fromRGB(24, 26, 34),
		PageBackground = Color3.fromRGB(18, 20, 27),
		Outline = Color3.fromRGB(58, 62, 78),
		Inline = Color3.fromRGB(38, 41, 52),
		ElementBackground = Color3.fromRGB(44, 48, 60),
		ElementStroke = Color3.fromRGB(70, 75, 92),
		Text = Color3.fromRGB(235, 237, 245),
		TextDark = Color3.fromRGB(150, 155, 172),
		Accent = Color3.fromRGB(96, 165, 250),
		AccentDark = Color3.fromRGB(59, 130, 246),
		BackgroundImage = "https://raw.githubusercontent.com/xiaofeng-QAQ/MoonLight/main/asset/ganyu-bg-4k.jpg",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0.3,
	},
	Light = {
		Background = Color3.fromRGB(255, 255, 255),
		PageBackground = Color3.fromRGB(248, 249, 252),
		Outline = Color3.fromRGB(215, 218, 228),
		Inline = Color3.fromRGB(255, 255, 255),
		ElementBackground = Color3.fromRGB(244, 245, 250),
		ElementStroke = Color3.fromRGB(222, 225, 235),
		Text = Color3.fromRGB(24, 24, 32),
		TextDark = Color3.fromRGB(120, 124, 140),
		Accent = Color3.fromRGB(37, 99, 235),
		AccentDark = Color3.fromRGB(29, 78, 216),
		BackgroundImage = "",
		GradientColorSequence = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		GradientRotation = 90,
		GlassTransparency = 0,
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
	Group:AddLabel("Pick a theme from the dropdown. Changes apply instantly.")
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
