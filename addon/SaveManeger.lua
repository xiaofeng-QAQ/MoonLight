local HttpService = game:GetService("HttpService")

local SaveManager = {}
SaveManager.Library = nil
SaveManager.Folder = "MoonLight/Configs"
SaveManager.Ignore = {}
SaveManager.Autoload = true

local function GetPath(Name)
	return SaveManager.Folder .. "/" .. Name .. ".json"
end

local function EnsureFolder()
	if not isfolder(SaveManager.Folder) then
		makefolder(SaveManager.Folder)
	end
end

local function EncodeValue(Value)
	if typeof(Value) == "Color3" then
		return {
			Color = true,
			R = math.floor(Value.R * 255 + 0.5),
			G = math.floor(Value.G * 255 + 0.5),
			B = math.floor(Value.B * 255 + 0.5),
		}
	end
	return Value
end

local function DecodeValue(Value)
	if type(Value) == "table" and Value.Color then
		return Color3.fromRGB(Value.R or 255, Value.G or 255, Value.B or 255)
	end
	return Value
end

function SaveManager:SetLibrary(Library)
	self.Library = Library
end

function SaveManager:SetFolder(Folder)
	self.Folder = Folder
end

function SaveManager:SetIgnoreIndexes(Indexes)
	self.Ignore = Indexes or {}
end

function SaveManager:GetIgnoreIndexes()
	return self.Ignore
end

function SaveManager:SetAutoload(State)
	self.Autoload = State and true or false
end

function SaveManager:GetConfigList()
	local List = {}
	local Success = pcall(function()
		if isfolder(self.Folder) then
			for _, File in ipairs(listfiles(self.Folder)) do
				local Name = File:match("([^/\\]+)%.json$")
				if Name and Name ~= "autoload" then
					table.insert(List, Name)
				end
			end
		end
	end)
	if not Success then return {} end
	table.sort(List)
	return List
end

function SaveManager:RefreshConfigList()
	if self.ConfigDropdown then
		self.ConfigDropdown:Refresh(self:GetConfigList())
	end
end

function SaveManager:Save(Name)
	if not Name or Name == "" or not self.Library then return false end
	local OkFolder = pcall(EnsureFolder)
	if not OkFolder then return false end
	local Data = {}
	for Flag, Element in pairs(self.Library.Flags) do
		if not table.find(self.Ignore, Flag) and Element.GetValue then
			local Ok, Value = pcall(function()
				return Element:GetValue()
			end)
			if Ok then
				Data[Flag] = EncodeValue(Value)
			end
		end
	end
	local Ok, Encoded = pcall(HttpService.JSONEncode, HttpService, Data)
	if Ok then
		pcall(writefile, GetPath(Name), Encoded)
		self:RefreshConfigList()
		return true
	end
	return false
end

function SaveManager:Load(Name)
	if not Name or Name == "" or not self.Library then return false end
	local File = GetPath(Name)
	if not isfile(File) then return false end
	local Ok, Data = pcall(function()
		return HttpService:JSONDecode(readfile(File))
	end)
	if not Ok or type(Data) ~= "table" then return false end
	for Flag, Value in pairs(Data) do
		local Element = self.Library.Flags[Flag]
		if Element and Element.SetValue then
			pcall(function()
				Element:SetValue(DecodeValue(Value), true)
			end)
		end
	end
	return true
end

function SaveManager:Delete(Name)
	if not Name or Name == "" then return end
	pcall(delfile, GetPath(Name))
	self:RefreshConfigList()
end

function SaveManager:SaveAutoload(Name)
	if not Name or Name == "" then return end
	pcall(function()
		EnsureFolder()
		writefile(self.Folder .. "/autoload.txt", Name)
	end)
end

function SaveManager:GetAutoload()
	local Success, Result = pcall(function()
		if isfile(self.Folder .. "/autoload.txt") then
			return readfile(self.Folder .. "/autoload.txt")
		end
		return nil
	end)
	if Success and type(Result) == "string" and Result ~= "" then
		return Result
	end
	return nil
end

function SaveManager:LoadAutoloadConfig()
	if not self.Autoload then return end
	local Name = self:GetAutoload()
	if Name and Name ~= "" then
		self:Load(Name)
	end
end

function SaveManager:BuildConfigSection(Tab, Options)
	if not self.Library then return end
	Options = Options or {}
	local Group = Tab:CreateGroup(Options.Title or "Save Manager", {Side = Options.Side or 2})
	local Selected = ""

	Group:AddTextbox({
		Text = "Config Name",
		Placeholder = "myconfig",
		Flag = "MoonLight_ConfigName",
		Callback = function(Text)
			Selected = Text
		end,
	})

	Group:AddButton({
		Text = "Create Config",
		Callback = function()
			if Selected ~= "" then
				self:Save(Selected)
			end
		end,
	})

	Group:AddButton({
		Text = "Save Config",
		Callback = function()
			local Name = Selected ~= "" and Selected or (self.ConfigDropdown and self.ConfigDropdown:GetValue() or "")
			if Name ~= "" then
				self:Save(Name)
			end
		end,
	})

	Group:AddButton({
		Text = "Load Config",
		Callback = function()
			local Name = self.ConfigDropdown and self.ConfigDropdown:GetValue() or ""
			if Name ~= "" then
				self:Load(Name)
			end
		end,
	})

	Group:AddButton({
		Text = "Delete Config",
		DoubleClick = true,
		Callback = function()
			local Name = self.ConfigDropdown and self.ConfigDropdown:GetValue() or ""
			if Name ~= "" then
				self:Delete(Name)
			end
		end,
	})

	Group:AddButton({
		Text = "Refresh List",
		Callback = function()
			self:RefreshConfigList()
		end,
	})

	self.ConfigDropdown = Group:AddDropdown({
		Text = "Configs",
		Values = self:GetConfigList(),
		Default = "",
		Flag = "MoonLight_ConfigList",
		Callback = function(Value)
			Selected = Value
		end,
	})

	Group:AddToggle({
		Text = "Auto Load Config",
		Default = self.Autoload,
		Flag = "MoonLight_Autoload",
		Callback = function(State)
			self:SetAutoload(State)
		end,
	})

	Group:AddButton({
		Text = "Set As Autoload",
		Callback = function()
			local Name = Selected ~= "" and Selected or (self.ConfigDropdown and self.ConfigDropdown:GetValue() or "")
			if Name ~= "" then
				self:SaveAutoload(Name)
			end
		end,
	})

	return Group
end

return SaveManager
