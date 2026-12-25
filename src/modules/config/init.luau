local Creator -- = require(script.Parent.creator)
local Types = require(script.Parent.Parent.types)

local ConfigManager = {
	Folder = nil,
	Path = nil,

	Configs = {},

	Parser = {
		Colorpicker = {
			Save = function(obj)
				return {
					__type = obj.__type,
					value = obj.Default:ToHex(),
					transparency = obj.Transparency or nil,
				}
			end,
			Load = function(element, data)
				if element and element.Update then
					element:Set(Color3.fromHex(data.value), data.transparency or nil)
				end
			end,
		},
		Dropdown = {
			Save = function(obj)
				return {
					__type = obj.__type,
					value = obj.Value,
				}
			end,
			Load = function(element, data)
				if element and element.Select then
					element:Select(data.value)
				end
			end,
		},
		Input = {
			Save = function(obj)
				return {
					__type = obj.__type,
					value = obj.Value,
				}
			end,
			Load = function(element, data)
				if element and element.Set then
					element:Set(data.value)
				end
			end,
		},
		Keybind = {
			Save = function(obj)
				return {
					__type = obj.__type,
					value = obj.Value,
				}
			end,
			Load = function(element, data)
				if element and element.Set then
					element:Set(data.value)
				end
			end,
		},
		Slider = {
			Save = function(obj)
				return {
					__type = obj.__type,
					value = obj.Value.Default,
				}
			end,
			Load = function(element, data)
				if element and element.Set then
					element:Set(tonumber(data.value))
				end
			end,
		},
		Toggle = {
			Save = function(obj)
				return {
					__type = obj.__type,
					value = obj.Value,
				}
			end,
			Load = function(element, data)
				if element and element.Set then
					element:Set(data.value)
				end
			end,
		},
	},
}

function ConfigManager:Init(Window: Types.WindowType, CreatorObj: Types.CreatorType)
	if not Window.Config.Path then
		return
	end

	Creator = CreatorObj

	local Config: Types.ConfigType = {
		AutoSave = Window.Config.AutoSave or false,
		AutoLoad = Window.Config.AutoLoad or false,
		Path = string.sub(Window.Config.Path, -5) == ".json" and Window.Config.Path or Window.Config.Path .. ".json",

		Save = nil,
		Load = nil,
		SaveChanges = nil,
		SetPath = nil,
	}

	local Flags = {}

	local function ResetFlags()
		Flags = {}
		for Flag, Element in next, Window.AllElementsWithFlag do
			--print(Flag, Element.Value)
			Flags[Flag] = Element.Value
		end
	end

	function Config:SetPath(Path)
		--print("Set path: ", Path)
		self.Path = string.sub(Window.Config.Path, -5) == ".json" and Window.Config.Path
			or Window.Config.Path .. ".json"
		return self
	end

	function Config:Save(Path)
		Path = Path or Config.Path

		ResetFlags()
		Creator.FileSystemModule:WriteFile(Path, Creator.Services.HttpService:JSONEncode(Flags))

		return self
	end

	function Config:Load(Path)
		Path = Path or Config.Path

		local Success, Result = pcall(function()
			return Creator.FileSystemModule:ReadFile(Path)
		end)

		if Success then
			for Flag, Value in next, Creator.Services.HttpService:JSONDecode(Result) do
				--print(Flag, Value)
				Window.Flags[Flag] = Value
			end
		else
			self:Save(Path)

			return self:Load(Path)
		end

		return self
	end

	function Config:SaveChanges(Element)
		if not Config.AutoSave then
			return
		end

		if Element.Flag and Window.AllElementsWithFlag[Element.Flag] ~= nil then
			--print(Element.Flag .. " www", self.Path)
			self:Save()
		end

		return self
	end

	if not Creator.FileSystemModule:IsFile(Config.Path) then
		ResetFlags()
		Creator.FileSystemModule:WriteFile(Config.Path, Creator.Services.HttpService:JSONEncode(Window.Flags))
	end

	if Config.AutoLoad then
		Config:Load()
	end

	return Config
end

return ConfigManager
