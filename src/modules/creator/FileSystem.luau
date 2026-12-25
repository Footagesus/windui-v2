--[[
     07.05.26



 ---
]]

local Types = require(script.Parent.Parent.Parent.types)

local Library: Types.LibraryType

--local Players: Players
--local HttpService: HttpService

local FileSystemModule: Types.FileSystemType = {
	Path = nil,
	CurrentFilename = nil,

	Init = nil,
	--SetConfig = nil, -- ew
	--SetAlways = nil,
	--GetAllConfigs = nil,
	--GetAlwaysConfig = nil,
	--MergeConfig = nil,
	--ReadConfig = nil,
	--RefreshUsers = nil,
	--Write = nil,

	IsFolder = nil,
	MakeFolder = nil,
	IsFile = nil,
	ReadFile = nil,
	WriteFile = nil,
	DeleteFile = nil,
	DeleteFolder = nil,
	ListFiles = nil,

	FixFilename = nil,

	MaxLength = 100,
	ReservedNames = {
		CON = true,
		PRN = true,
		AUX = true,
		NUL = true,
		COM1 = true,
		COM2 = true,
		COM3 = true,
		COM4 = true,
		COM5 = true,
		COM6 = true,
		COM7 = true,
		COM8 = true,
		COM9 = true,
		LPT1 = true,
		LPT2 = true,
		LPT3 = true,
		LPT4 = true,
		LPT5 = true,
		LPT6 = true,
		LPT7 = true,
		LPT8 = true,
		LPT9 = true,
	},
}

function FileSystemModule:FixFilename(Text, Separator)
	local Glue = Separator or "_"
	local Result = Text

	Result = string.gsub(Result, '[\\/:*?"<>|%c]', " ")

	Result = string.gsub(Result, "^%s+", "")
	Result = string.gsub(Result, "%s+$", "")
	Result = string.gsub(Result, "%s+", Glue)

	Result = string.gsub(Result, "^[%." .. Glue .. "]+", "")
	Result = string.gsub(Result, "[%." .. Glue .. "]+$", "")

	local Length = utf8.len(Result)
	if Length and Length > FileSystemModule.MaxLength then
		local CutOffset = utf8.offset(Result, FileSystemModule.MaxLength + 1)
		if CutOffset then
			Result = string.sub(Result, 1, CutOffset - 1)
		end
	end

	if FileSystemModule.ReservedNames[string.upper(Result)] then
		Result = Glue .. Result
	end

	if Result == "" then
		return "Untitled"
	end

	return Result
end

local function ParsePath(Path)
	Path = Path:gsub("/+$", "")

	local Parts = {}

	for Part in Path:gmatch("[^/]+") do
		table.insert(Parts, Part)
	end

	return Parts
end

local function Resolve(Parts)
	local Current = Library.Creator.Services.ReplicatedStorage:FindFirstChild("Workspace")

	for _, Name in next, Parts do
		Current = Current:FindFirstChild(Name)
		if not Current then
			return nil
		end
	end

	return Current
end

local function ResolveParent(Path)
	local Parts = ParsePath(Path)
	local Name = table.remove(Parts)

	if not Name then
		return nil, nil
	end

	return Resolve(Parts), Name
end

function FileSystemModule:IsFolder(Path)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return isfolder(Path)
	else
		local Object = Resolve(ParsePath(Path))
		return Object and Object:IsA("Folder")
	end
end

function FileSystemModule:IsFile(Path)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return isfile(Path)
	else
		local Object = Resolve(ParsePath(Path))
		return Object and Object:IsA("StringValue")
	end
end

function FileSystemModule:MakeFolder(Path)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return makefolder(Path)
	else
		local Parts = ParsePath(Path)

		local Current = Library.Creator.Services.ReplicatedStorage:FindFirstChild("Workspace")

		for _, Name in next, Parts do
			local Folder = Current:FindFirstChild(Name)

			if Folder then
				if not Folder:IsA("Folder") then
					error(("'%s' already exists and is not a folder"):format(Name))
				end
			else
				Folder = Instance.new("Folder")
				Folder.Name = Name
				Folder.Parent = Current
			end
			--print("Creating Folder:", Current:GetFullName(), "->", Name)
			Current = Folder
		end

		return Current
	end
end

function FileSystemModule:WriteFile(Path, Data)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return writefile(Path, Data)
	else
		local Parent, Name = ResolveParent(Path)

		if not Parent then
			local Parts = ParsePath(Path)
			Name = table.remove(Parts)
			Parent = self:MakeFolder(table.concat(Parts, "/"))
		end

		local File = Parent:FindFirstChild(Name)

		if File then
			if not File:IsA("StringValue") then
				error(("'%s' already exists and is not a file"):format(Path))
			end
		else
			File = Instance.new("StringValue")
			File.Name = Name
			File.Parent = Parent
		end

		File.Value = tostring(Data)

		return File
	end
end

function FileSystemModule:ReadFile(Path)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return readfile(Path)
	else
		local File = Resolve(ParsePath(Path))

		if File and File:IsA("StringValue") then
			return File.Value
		end

		return nil
	end
end

function FileSystemModule:DeleteFile(Path)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return delfile(Path)
	else
		local File = Resolve(ParsePath(Path))

		if File and File:IsA("StringValue") then
			File:Destroy()
			return true
		end

		return false
	end
end

function FileSystemModule:DeleteFolder(Path)
	if not Library then
		return
	end

	if Library.Creator:IsExploit() then
		return delfolder(Path)
	else
		local Folder = Resolve(ParsePath(Path))

		if Folder and Folder:IsA("Folder") then
			Folder:Destroy()
			return true
		end

		return false
	end
end

function FileSystemModule:ListFiles(Path)
	if not Library then
		return {}
	end

	if Library.Creator:IsExploit() then
		return listfiles(Path)
	else
		local Folder = Resolve(ParsePath(Path))
		if not Folder or not Folder:IsA("Folder") then
			return {}
		end

		local Files = {}

		for _, Child in ipairs(Folder:GetChildren()) do
			table.insert(Files, Child.Name)
		end

		return Files
	end
end

function FileSystemModule:Init(LibraryObj, Creator, SelectedFilename)
	Library = LibraryObj
	--Players = Library.Creator.Services.Players
	--HttpService = Library.Creator.Services.HttpService

	--local Config = {}

	--self.Path = Config.Path
	--self.CurrentFilename = Config.CurrentFilename

	--print(self.CurrentFilename)

	if not Creator:IsExploit() then
		Creator:New("Folder", {
			Name = "Workspace",
			Parent = Creator.Services.ReplicatedStorage,
		})
	end

	--[[if not self:IsFolder(Library.Package.name) then
		self:MakeFolder(Library.Package.name)
	end

	if not self:IsFolder(Config.Path) then
		self:MakeFolder(Config.Path)
	end

	if not self:IsFolder(Config.Path .. Config.CurrentFilename) then
		self:WriteFile(Config.Path .. Config.CurrentFilename, HttpService:JSONEncode(CurrentConfig))

		self:Write({
			Radius = Library.Creator.ScreenRadius,
			Language = Library.Creator.LanguageModule.CurrentLanguage,
			Scale = Library.Creator.UIScale,
		})
	else
		CurrentConfig = HttpService:JSONDecode(self:ReadFile(Config.Path .. Config.CurrentFilename))
	end
    
	if self:IsFile(Config.Path .. "users.json") then
		local Success, LoadedUsers = pcall(function()
        return HttpService:JSONDecode(self:ReadFile(Config.Path .. "users.json"))
    end)
    
    if Success and type(LoadedUsers) == "table" then
        Users = NormalizeUsersData(LoadedUsers)
    else
        Users = {}
    end
else
    Users = {}
end

self:RefreshUsers()
]]

	return self
end

return FileSystemModule
