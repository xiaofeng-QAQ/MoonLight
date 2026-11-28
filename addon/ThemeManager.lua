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
	Obsidian = Merge({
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
		BackgroundImage = "",
	}),
}

function ThemeManager:SetLibrary(Library)
	self.Library = Library
	local Saved = self:Load()
	if Saved and self.BuiltInThemes[Saved] then
		self:ApplyTheme(Saved)
	elseif self.Library and self.Library.Style == "Obsidian" then
		self:ApplyTheme("Obsidian")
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
	self.Library.ActiveTheme = Name
	self.Library:UpdateTheme()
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

function ThemeManager:BuildThemeSection(Tab)
	if not self.Library then return end
	local Group = Tab:CreateGroup("Theme Manager")
	Group:AddLabel("Current theme applies instantly to every element.")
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
